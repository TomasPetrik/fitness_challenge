(function () {
  var play = "https://play.google.com/store/apps/details?id=com.petrixon.fch";
  var pkg = "com.petrixon.fch";
  var customScheme = "petrikfch://continue";
  var ua = navigator.userAgent || "";
  var android = /Android/i.test(ua);
  var ios = /iPad|iPhone|iPod/i.test(ua);
  var btn = document.getElementById("open-app");
  var note = document.getElementById("store-note");
  var playLink = document.getElementById("play-link");

  function appLauncherIntent() {
    return (
      "intent://open/#Intent;" +
      "action=android.intent.action.MAIN;" +
      "category=android.intent.category.LAUNCHER;" +
      "package=" + pkg + ";" +
      "end"
    );
  }

  function openInstalledApp(e) {
    if (e) {
      e.preventDefault();
      e.stopPropagation();
    }
    // Do not combine package= with https /continue — Chrome opens Play when
    // the installed build has no matching activity for that URL.
    window.location.href = customScheme;
    window.setTimeout(function () {
      if (document.visibilityState !== "visible") return;
      window.location.href = appLauncherIntent();
    }, 700);
    return false;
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
        "Tlačidlo otvorí nainštalovanú aplikáciu. Potom sa prihlás e-mailom z pokladne. Ak sa appka neotvorí, skús ju spustiť ručne z menu telefónu. Google Play použij len na inštaláciu alebo aktualizáciu.";
    }
    return;
  }

  if (btn) {
    btn.addEventListener("click", function (e) {
      e.preventDefault();
      window.location.href = play;
    });
  }
  if (note) {
    note.textContent =
      "Na tomto zariadení pokračuj cez Google Play a nainštaluj aplikáciu do telefónu s Androidom. iPhone zatiaľ nie je dostupný.";
  }
})();