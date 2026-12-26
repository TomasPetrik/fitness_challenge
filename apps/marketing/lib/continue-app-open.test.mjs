import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { describe, it } from "node:test";
import {
  ANDROID_OPEN_FALLBACK_MS,
  CUSTOM_SCHEME_CONTINUE_URL,
  PACKAGE_ID,
  PLAY_STORE_URL,
  buildLauncherIntent,
  detectAppPlatform,
  runAndroidOpenApp,
  shouldWireAndroidOpenButton,
} from "./continue-app-open.mjs";
import {
  openAppButtonDisplay,
  shouldShowAppCallToAction,
  viewOf,
} from "./payment-return-ui.mjs";

const repoRoot = join(dirname(fileURLToPath(import.meta.url)), "../../..");

describe("detectAppPlatform", () => {
  it("detects Android", () => {
    assert.equal(detectAppPlatform("foo Android bar"), "android");
  });
  it("detects iOS", () => {
    assert.equal(detectAppPlatform("iPhone"), "ios");
    assert.equal(detectAppPlatform("iPad"), "ios");
  });
  it("defaults to other", () => {
    assert.equal(detectAppPlatform("Windows NT"), "other");
  });
});

describe("buildLauncherIntent", () => {
  it("includes package and encoded Play fallback, not custom scheme", () => {
    const intent = buildLauncherIntent();
    assert.match(intent, /package=com\.petrixon\.fch/);
    assert.match(intent, /S\.browser_fallback_url=/);
    assert.doesNotMatch(intent, /petrikfch/);
    const encoded = encodeURIComponent(PLAY_STORE_URL);
    assert.ok(intent.includes(encoded));
  });
});

describe("runAndroidOpenApp", () => {
  it("opens custom scheme first, then launcher only while page stays visible", () => {
    const navigations = [];
    let visible = true;
    const timeouts = [];
    runAndroidOpenApp({
      navigate: (url) => navigations.push(url),
      getVisibilityState: () => (visible ? "visible" : "hidden"),
      scheduleTimeout: (ms, fn) => {
        assert.equal(ms, ANDROID_OPEN_FALLBACK_MS);
        timeouts.push(fn);
      },
    });
    assert.deepEqual(navigations, [CUSTOM_SCHEME_CONTINUE_URL]);
    assert.equal(timeouts.length, 1);
    timeouts[0]();
    assert.deepEqual(navigations, [
      CUSTOM_SCHEME_CONTINUE_URL,
      buildLauncherIntent(),
    ]);
  });

  it("skips launcher when app opened and page is hidden", () => {
    const navigations = [];
    let visible = true;
    runAndroidOpenApp({
      navigate: (url) => {
        navigations.push(url);
        if (url === CUSTOM_SCHEME_CONTINUE_URL) visible = false;
      },
      getVisibilityState: () => (visible ? "visible" : "hidden"),
      scheduleTimeout: (_ms, fn) => fn(),
    });
    assert.deepEqual(navigations, [CUSTOM_SCHEME_CONTINUE_URL]);
  });
});

describe("shouldWireAndroidOpenButton", () => {
  it("is true only on android", () => {
    assert.equal(shouldWireAndroidOpenButton("android"), true);
    assert.equal(shouldWireAndroidOpenButton("ios"), false);
    assert.equal(shouldWireAndroidOpenButton("other"), false);
  });
});

describe("payment return app CTA", () => {
  it("shows app UI for paid on android/desktop, not iOS", () => {
    const paidPage = { action: "app" };
    assert.equal(shouldShowAppCallToAction(paidPage, "android"), true);
    assert.equal(shouldShowAppCallToAction(paidPage, "other"), true);
    assert.equal(shouldShowAppCallToAction(paidPage, "ios"), false);
    assert.equal(shouldShowAppCallToAction({ action: "repeat" }, "android"), false);
  });

  it("uses inline-flex when showing open-app button", () => {
    assert.equal(openAppButtonDisplay(true), "inline-flex");
    assert.equal(openAppButtonDisplay(false), "none");
  });

  it("maps PAID + mismatch to mismatch view", () => {
    assert.equal(viewOf({ state: "PAID", mismatch: true }), "mismatch");
    assert.equal(viewOf({ state: "PAID" }), "paid");
  });
});

describe("deployed continue.js contract", () => {
  const js = readFileSync(join(repoRoot, "apps/marketing/continue.js"), "utf8");

  it("wires click handler; Play href only on #play-link", () => {
    assert.match(js, /addEventListener\("click", openInstalledApp\)/);
    assert.match(js, /playLink\) playLink\.href = play/);
    assert.doesNotMatch(js, /btn\.href/);
    assert.match(js, /openInstalledApp[\s\S]*href = continueUrl\(\)/);
  });

  it("sets dataset.appPlatform before success page show() runs in same document", () => {
    assert.match(js, /dataset\.appPlatform/);
  });

  it("uses custom scheme before launcher intent with fallback delay", () => {
    assert.match(js, /petrikfch:\/\/continue/);
    assert.match(js, /visibilityState !== "visible"/);
    assert.match(js, /launcherIntent\(\)/);
    assert.match(js, new RegExp(String(ANDROID_OPEN_FALLBACK_MS)));
  });

  for (const file of ["continue.js", "ru/continue.js"]) {
    it(`${file} forwards only a six-digit code from the hash`, () => {
      const src = readFileSync(join(repoRoot, "apps/marketing", file), "utf8");
      const open = (hash) => {
        let click;
        const btn = { style: {}, addEventListener: (_, fn) => (click = fn) };
        const window = { location: { hash, href: "" }, setTimeout() {} };
        const document = {
          documentElement: { dataset: {} },
          getElementById: (id) => (id === "open-app" ? btn : null),
        };
        new Function("window", "document", "navigator", src)(window, document, {
          userAgent: "Android",
        });
        click();
        return window.location.href;
      };
      assert.equal(open("#code=482913"), "petrikfch://continue#code=482913");
      assert.equal(open(""), "petrikfch://continue");
      assert.equal(open("#code=1;evil"), "petrikfch://continue");
    });
  }

  it("references production package and Play URL", () => {
    assert.ok(js.includes(PACKAGE_ID));
    assert.ok(js.includes(PLAY_STORE_URL));
  });
});

describe("success.html contract", () => {
  const html = readFileSync(
    join(repoRoot, "apps/marketing/payment/success.html"),
    "utf8",
  );

  it("loads continue.js after inline state script", () => {
    const inlineEnd = html.lastIndexOf("})();");
    const continueScript = html.indexOf('<script src="/continue.js');
    assert.ok(inlineEnd > 0 && continueScript > inlineEnd);
  });

  it("shows open-app with inline-flex when app action and not iOS", () => {
    assert.match(html, /page\.action === "app" && platform !== "ios"/);
    assert.match(html, /openApp\.style\.display = app \? "inline-flex" : "none"/);
  });

  it("open-app is a button without href", () => {
    assert.match(html, /<button[^>]+id="open-app"/);
    assert.doesNotMatch(html, /id="open-app"[^>]*href=/);
  });
});