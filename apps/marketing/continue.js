(function () {
  var play = "https://play.google.com/store/apps/details?id=com.petrixon.fch";
  var pkg = "com.petrixon.fch";
  var ua = navigator.userAgent || "";
  var android = /Android/i.test(ua);
  var ios = /iPad|iPhone|iPod/i.test(ua);
  var btn = document.getElementById("open-app");
  var note = document.getElementById("store-note");
  var playLink = document.getElementById("play-link");
  document.documentElement.dataset.appPlatform = android ? "android" : ios ? "ios" : "other";

  function openInstalledApp(event) {
    if (event) {
      event.preventDefault();
      event.stopPropagation();
    }
    // A link with package= lets Chrome open Google Play when the intent does
    // not match an activity. Launch from script instead: custom scheme first,
    // then the launcher activity, and never a Play fallback.
    window.location.href = "petrikfch://continue";
    window.setTimeout(function () {
      if (document.visibilityState !== "visible") return;
      window.location.href = "intent://open/#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;package=" + pkg + ";end";
    }, 700);
  }

  if (ios) {
    if (btn) btn.style.display = "none";
    if (playLink) playLink.style.display = "none";
    if (note) {
      note.textContent =
        "Aplikácia pre iPhone zatiaľ nie je v App Store. Tréningový plán a premium účet v appke sa odomknú po prihlásení tým istým e-mailom, keď bude verzia pre iOS dostupná.";
    }
    return;
  }

  if (playLink) playLink.href = play;

  if (android && btn) {
    btn.addEventListener("click", openInstalledApp);
    if (note) {
      note.textContent =
        "Tlačidlo otvorí nainštalovanú aplikáciu. Potom sa prihlás e-mailom z pokladne. Google Play použij len na inštaláciu alebo aktualizáciu.";
    }
    return;
  }

  if (note) {
    note.textContent =
      "Na tomto zariadení pokračuj cez Google Play a nainštaluj aplikáciu do telefónu s Androidom. iPhone zatiaľ nie je dostupný.";
  }
})();
