/** Shared open-app logic for payment return pages (Android deeplink + Play fallback). */

export const PLAY_STORE_URL =
  "https://play.google.com/store/apps/details?id=com.petrixon.fch";
export const PACKAGE_ID = "com.petrixon.fch";
export const CUSTOM_SCHEME_CONTINUE_URL = "petrikfch://continue";
export const ANDROID_OPEN_FALLBACK_MS = 500;

export function detectAppPlatform(userAgent) {
  const ua = userAgent || "";
  if (/Android/i.test(ua)) return "android";
  if (/iPad|iPhone|iPod/i.test(ua)) return "ios";
  return "other";
}

/** Launcher intent with Play Store fallback — only used after custom scheme fails. */
export function buildLauncherIntent(
  pkg = PACKAGE_ID,
  playUrl = PLAY_STORE_URL,
) {
  return (
    "intent://open/#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;package=" +
    pkg +
    ";S.browser_fallback_url=" +
    encodeURIComponent(playUrl) +
    ";end"
  );
}

/**
 * Android: try custom scheme first; if the page stays visible, use launcher + Play fallback.
 * Injectable deps make the sequence unit-testable without a browser.
 */
export function runAndroidOpenApp({
  navigate,
  getVisibilityState,
  scheduleTimeout,
  fallbackMs = ANDROID_OPEN_FALLBACK_MS,
  customSchemeUrl = CUSTOM_SCHEME_CONTINUE_URL,
  launcherIntent = buildLauncherIntent(),
}) {
  navigate(customSchemeUrl);
  scheduleTimeout(fallbackMs, () => {
    if (getVisibilityState() !== "visible") return;
    navigate(launcherIntent);
  });
}

export function shouldWireAndroidOpenButton(platform) {
  return platform === "android";
}

export function iosStoreNoteText() {
  return "Aplikácia pre iPhone zatiaľ nie je v App Store. Tréningový plán a premium účet v appke sa odomknú po prihlásení tým istým e-mailom, keď bude verzia pre iOS dostupná.";
}

export function androidStoreNoteText() {
  return "Ak je aplikácia nainštalovaná, tlačidlo ju otvorí. Ak nie, otvorí sa Google Play. Potom sa prihlás e-mailom z pokladne.";
}

export function desktopStoreNoteText() {
  return "Na tomto zariadení pokračuj cez Google Play a nainštaluj aplikáciu do telefónu s Androidom. iPhone zatiaľ nie je dostupný.";
}