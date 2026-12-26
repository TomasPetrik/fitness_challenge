/* Russian copy of continue.js for /ru pages. */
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

  function launcherIntent() {
    return (
      "intent://open/#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;package=" +
      pkg +
      ";S.browser_fallback_url=" +
      encodeURIComponent(play) +
      ";end"
    );
  }

  // The verification email passes its code in the hash; hand it to the app.
  function continueUrl() {
    var hash = window.location.hash;
    return "petrikfch://continue" + (/^#code=\d{6}$/.test(hash) ? hash : "");
  }

  function openInstalledApp(event) {
    if (event) {
      event.preventDefault();
      event.stopPropagation();
    }
    if (!android) return;
    window.location.href = continueUrl();
    window.setTimeout(function () {
      if (document.visibilityState !== "visible") return;
      window.location.href = launcherIntent();
    }, 500);
  }

  if (ios) {
    if (btn) btn.style.display = "none";
    if (playLink) playLink.style.display = "none";
    if (note) {
      note.textContent = "Приложения для iPhone пока нет в App Store. Тренировочный план и премиум-аккаунт в приложении откроются после входа тем же e-mail, когда версия для iOS будет доступна.";
    }
    return;
  }

  if (playLink) playLink.href = play;

  if (android && btn) {
    btn.addEventListener("click", openInstalledApp);
    if (note) {
      note.textContent = "Если приложение установлено, кнопка его откроет. Если нет, откроется Google Play. Потом войди e-mail из кассы.";
    }
    return;
  }

  if (note) {
    note.textContent = "На этом устройстве продолжи через Google Play и установи приложение на телефон с Android. iPhone пока недоступен.";
  }
})();
