// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get tabTraining => 'Tréning';

  @override
  String get tabHistory => 'História';

  @override
  String get tabSettings => 'Nastavenia';

  @override
  String get appBarTraining => 'Tréning';

  @override
  String get appBarHistory => 'História';

  @override
  String get appBarSettings => 'Nastavenia';

  @override
  String get appBarHeartRate => 'Tep';

  @override
  String get appBarBleScan => 'Hrudné pásy';

  @override
  String get appBarDetail => 'Detail';

  @override
  String get appBarActiveTraining => 'Aktívny tréning';

  @override
  String get back => 'Späť';

  @override
  String get appearance => 'Vzhľad';

  @override
  String get light => 'Svetlý';

  @override
  String get dark => 'Tmavý';

  @override
  String get language => 'Jazyk';

  @override
  String get languageSystem => 'Jazyk telefónu';

  @override
  String get change => 'Zmeniť';

  @override
  String get timerSection => 'Časovač';

  @override
  String get sound => 'Zvuk';

  @override
  String get vibration => 'Vibrácie';

  @override
  String startCountdown(int seconds) {
    return 'Odpočet pred štartom $seconds s';
  }

  @override
  String get deviceSection => 'Zariadenie';

  @override
  String get environment => 'Prostredie';

  @override
  String get api => 'API';

  @override
  String get deviceId => 'ID zariadenia';

  @override
  String get appVersion => 'Verzia aplikácie';

  @override
  String get reading => 'Načítavam…';

  @override
  String get unavailable => 'Nedostupné';

  @override
  String get chooseProtocol => 'Vyber tréningový protokol';

  @override
  String get tournamentMode => 'Turnajový režim';

  @override
  String get intervals => 'Intervaly';

  @override
  String get standardDetail =>
      'Práca a pauza v presných kolách. Šesť cvikov na tejto úrovni.';

  @override
  String get standardSpec => '6 cvikov · 6 kôl · 2:00 / 2:00';

  @override
  String emomDetail(String standard) {
    return 'Každú minútu jeden cvik, šesť cvikov úrovne $standard.';
  }

  @override
  String get emomSpec => '6 cvikov · 1:00 každý';

  @override
  String get sprintProtocol => 'Šprintový protokol';

  @override
  String get forTime => 'Na čas';

  @override
  String get speedFitDetail =>
      'Angličáky, zhyby a výpady. Desať opakovaní z každého.';

  @override
  String get speedFitSpec => '3 cviky · 10 opakovaní';

  @override
  String get intervalTraining => 'Intervalový tréning';

  @override
  String get conditioning => 'Kondícia';

  @override
  String get cardioDetail =>
      'Krátke tvrdé úseky a krátky oddych na kondíciu a VO2Max.';

  @override
  String get cardioSpec => '8 kôl · 0:45 / 0:15';

  @override
  String get standardGold => 'Zlato';

  @override
  String get standardSilver => 'Striebro';

  @override
  String get standardBronze => 'Bronz';

  @override
  String get historyLoadFailed => 'Históriu sa nepodarilo načítať.';

  @override
  String get historyEmpty => 'Zatiaľ žiadne uložené tréningy.';

  @override
  String historyStats(String time, String average, String maximum) {
    return '$time · priem. $average · max $maximum';
  }

  @override
  String timeValue(String time) {
    return 'Čas $time';
  }

  @override
  String averageMax(String average, String maximum) {
    return 'Priemer $average · max $maximum';
  }

  @override
  String exerciseRepsLine(int index, int reps) {
    return 'Cvik $index: $reps opakovaní';
  }

  @override
  String get trainingOpenFailed => 'Tento tréning sa nepodarilo otvoriť.';

  @override
  String get trainingMissing => 'Tento tréning nie je v histórii.';

  @override
  String get delete => 'Zmazať';

  @override
  String get deleteTraining => 'Zmazať tréning';

  @override
  String get deleteTrainingBody =>
      'Odstrániť tento tréning z telefónu? Na serveri ostane, na zariadení bude označený ako zmazaný.';

  @override
  String get cancel => 'Zrušiť';

  @override
  String get export => 'Export';

  @override
  String get exportFailed => 'Export zlyhal.';

  @override
  String get exportAfterRecording =>
      'Export bude dostupný po zaznamenaní tréningu';

  @override
  String get bluetoothOffLong =>
      'Bluetooth je vypnutý. Zapni ho, aby sa dal čítať hrudný pás.';

  @override
  String get bluetoothPermissionBody =>
      'Na nájdenie hrudného pásu treba povolenie Bluetooth.';

  @override
  String get allowBluetooth => 'Povoliť Bluetooth';

  @override
  String get noStrapConnected => 'Žiadny pás nie je pripojený.';

  @override
  String get findStrap => 'Nájdi pás';

  @override
  String get connected => 'Pripojené';

  @override
  String sensorLocation(String location) {
    return 'Snímač $location';
  }

  @override
  String averageBpm(String bpm) {
    return 'Priemer $bpm';
  }

  @override
  String maximumBpm(String bpm) {
    return 'Maximum $bpm';
  }

  @override
  String minimumBpm(String bpm) {
    return 'Minimum $bpm';
  }

  @override
  String get disconnect => 'Odpojiť';

  @override
  String get strapContact => 'Kontakt pásu zistený';

  @override
  String get noStrapContact => 'Bez kontaktu pásu';

  @override
  String energyKj(int energy) {
    return 'Energia $energy kJ';
  }

  @override
  String rrIntervals(String intervals) {
    return 'RR $intervals ms';
  }

  @override
  String get locationOther => 'iné';

  @override
  String get locationChest => 'hrudník';

  @override
  String get locationWrist => 'zápästie';

  @override
  String get locationFinger => 'prst';

  @override
  String get locationHand => 'ruka';

  @override
  String get locationEar => 'ušný lalok';

  @override
  String get locationFoot => 'chodidlo';

  @override
  String get age => 'Vek';

  @override
  String restBpm(String bpm) {
    return 'Kľud $bpm';
  }

  @override
  String maxHr(String bpm) {
    return 'Max $bpm';
  }

  @override
  String get scan => 'Hľadať';

  @override
  String get stop => 'Stop';

  @override
  String get noStrapsFound => 'Nenašli sa žiadne hrudné pásy.';

  @override
  String get checkingBluetooth => 'Kontrolujem Bluetooth…';

  @override
  String get bluetoothOff => 'Bluetooth je vypnutý.';

  @override
  String get bluetoothPermissionRequired => 'Vyžaduje sa povolenie Bluetooth.';

  @override
  String get scanning => 'Hľadám…';

  @override
  String get connecting => 'Pripájam…';

  @override
  String get strapConnected => 'Pás je pripojený.';

  @override
  String get readyToScan => 'Pripravené na hľadanie.';

  @override
  String get connect => 'Pripojiť';

  @override
  String duration(String time) {
    return 'Trvanie $time';
  }

  @override
  String get failureBluetoothDisabled => 'Bluetooth je vypnutý.';

  @override
  String get failurePermissionDenied => 'Povolenie Bluetooth bolo zamietnuté.';

  @override
  String get failureScan => 'Hľadanie hrudného pásu zlyhalo.';

  @override
  String get failureNotFound => 'Tento hrudný pás už nie je dostupný.';

  @override
  String get failureTimeout => 'Hrudný pás sa nestihlo pripojiť.';

  @override
  String get failureConnect => 'Hrudný pás sa nepodarilo pripojiť.';

  @override
  String get failureNoService => 'Toto zariadenie neposkytuje tep.';

  @override
  String get failureNotify => 'Hrudný pás nezačal posielať tep.';

  @override
  String get failureDisconnected => 'Hrudný pás sa odpojil.';

  @override
  String get failureUnsupported =>
      'Tento telefón nepodporuje Bluetooth Low Energy.';

  @override
  String get modeInterval => 'Interval';

  @override
  String get modeCountdown => 'Odpočet';

  @override
  String get modeStopwatch => 'Stopky';

  @override
  String get pause => 'Pauza';

  @override
  String get start => 'Štart';

  @override
  String get reset => 'Reset';

  @override
  String get work => 'Práca';

  @override
  String get rest => 'Oddych';

  @override
  String totalDuration(String time) {
    return 'Spolu $time';
  }

  @override
  String get difficultyHint => 'Náročnosť. Dlhší interval je ťažší.';

  @override
  String get exercises => 'Cviky';

  @override
  String get emomsEach => 'EMOM na cvik';

  @override
  String get breakBetweenExercises => 'Pauza medzi cvikmi';

  @override
  String get breakLabel => 'Pauza';

  @override
  String get endTimerTitle => 'Ukončiť časovač?';

  @override
  String get endTimerBody => 'Aktuálny časovač sa zastaví a vynuluje.';

  @override
  String get endTimerRecordingBody =>
      'Aktuálny časovač sa zastaví a vynuluje. Prebiehajúci záznam sa uloží.';

  @override
  String get endSessionTitle => 'Ukončiť session?';

  @override
  String get endSessionDiscardBody =>
      'Session sa ukončí a zmeny budú zahodené.';

  @override
  String get endSession => 'Ukončiť';

  @override
  String get speedFitInstructions =>
      'Angličáky, zhyby a výpady. Desať opakovaní z každého. Dokonči čo najrýchlejšie.';

  @override
  String get trainingFinished => 'Tréning skončil.';

  @override
  String get phaseReady => 'Pripravené';

  @override
  String get phaseGetReady => 'Priprav sa';

  @override
  String get phaseRunning => 'Beží';

  @override
  String get phaseFinished => 'Koniec';

  @override
  String phaseWorkRound(int round, int total) {
    return 'Práca, kolo $round z $total';
  }

  @override
  String phaseRestRound(int round, int total) {
    return 'Oddych, kolo $round z $total';
  }

  @override
  String phaseEmomWork(int exercise, int exerciseCount, int round, int emoms) {
    return 'Cvik $exercise z $exerciseCount, EMOM $round z $emoms';
  }

  @override
  String phaseEmomRest(int exercise) {
    return 'Pauza po cviku $exercise';
  }

  @override
  String roundsHint(int rounds) {
    return 'Kolá $rounds, zvyčajne 2–6';
  }

  @override
  String get updateAvailable => 'Dostupná aktualizácia';

  @override
  String get updateAvailableBody =>
      'Je dostupná novšia verzia Fitness Challenge.';

  @override
  String get later => 'Neskôr';

  @override
  String get update => 'Aktualizovať';

  @override
  String get updateRequired => 'Vyžaduje sa aktualizácia';

  @override
  String get updateRequiredBody =>
      'Aktualizuj Fitness Challenge, aby si mohol aplikáciu ďalej používať.';

  @override
  String get updateApp => 'Aktualizovať Fitness Challenge';

  @override
  String get updateLinkMissing => 'Chýba odkaz na aktualizáciu';

  @override
  String couldNotOpen(String url) {
    return 'Nepodarilo sa otvoriť $url';
  }

  @override
  String get repetitions => 'Opakovania';

  @override
  String get repetitionsHint =>
      'Napíš, koľko opakovaní si spravil v každom cviku.';

  @override
  String exerciseNumber(int index) {
    return 'Cvik $index';
  }

  @override
  String get saved => 'Uložené';

  @override
  String get saveRepetitions => 'Uložiť opakovania';

  @override
  String emomExerciseOf(int current, int total) {
    return 'Cvik $current z $total';
  }

  @override
  String emomRoundOf(int current, int total) {
    return 'EMOM $current z $total';
  }

  @override
  String get workIntervalEffort => 'Pracovný interval · maximálne úsilie';

  @override
  String get seriesWork => 'Séria · work';

  @override
  String get preparation => 'Príprava';

  @override
  String get restPhase => 'Oddych (rest)';

  @override
  String get continueLabel => 'Pokračovať';

  @override
  String pauseAfterExercise(int exercise) {
    return 'Pauza po cviku $exercise';
  }

  @override
  String prepareExercise(int exercise) {
    return 'Priprav sa na cvik $exercise';
  }

  @override
  String get restPhaseTitle => 'Fáza odpočinok';

  @override
  String get roundLabel => 'Kolo';

  @override
  String liveTelemetry(String name) {
    return '$name · live telemetria';
  }

  @override
  String get connectChestStrap => 'Pripoj hrudný pás';

  @override
  String get currentHeartRate => 'Aktuálny tep';

  @override
  String get bpm => 'BPM';

  @override
  String get connectStrapHint => 'Pripoj hrudný pás, aby si videl tep.';

  @override
  String startTarget(int exercise) {
    return 'Cieľ na štart cviku $exercise';
  }

  @override
  String startTargetZone(int bpm) {
    return '< $bpm BPM (základný kyslík)';
  }

  @override
  String get noStrap => 'Bez pásu';

  @override
  String bpmDelta(String delta) {
    return '$delta bpm';
  }

  @override
  String get zoneAerobic => 'Z3 aerob';

  @override
  String get coachCue => 'Pokyn trénera';

  @override
  String get coachBreath => 'Hlboký nádych nosom';

  @override
  String get emomsPerExercise => 'EMOM na cvik';

  @override
  String get durationLabel => 'Trvanie';

  @override
  String get noHeartRateYet => 'Zatiaľ žiadny tep';

  @override
  String beatsPerMinute(int bpm) {
    return '$bpm úderov za minútu';
  }

  @override
  String get unknownStrap => 'Neznámy pás';

  @override
  String get historyYesterday => 'Včera';

  @override
  String get historyTime => 'Čas';

  @override
  String get historyAvgHeart => 'Priem. tep';

  @override
  String get historyMax => 'Max';

  @override
  String get historyLoad => 'Distribúcia záťaže';

  @override
  String historyHighZones(int percent) {
    return '$percent% v Z4 / Z5';
  }
}
