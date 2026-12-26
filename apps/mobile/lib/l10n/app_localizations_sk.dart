// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get tabHome => 'Domov';

  @override
  String get tabHistory => 'História';

  @override
  String get tabSettings => 'Nastavenia';

  @override
  String get appBarHome => 'Domov';

  @override
  String get appBarHistory => 'História';

  @override
  String get appBarSettings => 'Nastavenia';

  @override
  String get appBarBleScan => 'Hrudné pásy';

  @override
  String get appBarDetail => 'Detail';

  @override
  String get appBarTrainingEnd => 'Koniec tréningu';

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
  String get debugApiLogTitle => 'REST API volania';

  @override
  String get debugApiLogEmpty => 'Zatiaľ žiadne volania.';

  @override
  String get debugApiLogClear => 'Vymazať históriu';

  @override
  String get debugApiLogTooltip => 'Log REST API';

  @override
  String get debugApiLogUpload => 'Odoslať na server';

  @override
  String get debugApiLogActionFailed => 'Server nedostupný. Skús znova.';

  @override
  String get debugApiLogRequest => 'Request';

  @override
  String get debugApiLogResponse => 'Response';

  @override
  String get debugApiLogNoBody => '—';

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
  String get intervals => 'Vysoká intenzita';

  @override
  String get standardDetail =>
      'Zaťažovací test sily, vytrvalosti, explozivity a aeróbnej kapacity.';

  @override
  String get standardSpec => '6 cvikov · 6 kôl · 2:00 / 2:00';

  @override
  String get emomDetail =>
      'Každú minútu jeden cvik, od jedného až po šesť cvikov. Buduje svalovú vytrvalosť.';

  @override
  String get emomVolume => 'Objem';

  @override
  String get emomSpec => '1-6 cvikov · 1:00 každý';

  @override
  String get emomBadge => 'Vytrvalosť';

  @override
  String get durationStandard => '11-22 min';

  @override
  String get durationEmom => '30-60 min';

  @override
  String get durationCardio => '15-60 min';

  @override
  String get durationStrength => '90 min';

  @override
  String get durationSpeedFit => '1 min';

  @override
  String get sprintProtocol => 'Šprintový protokol';

  @override
  String get explosiveness => 'Explozívnosť';

  @override
  String get speedFitDetail => 'Test rýchlosti troch cvikov za sebou.';

  @override
  String get speedFitSpec => '3 cviky · 10 opakovaní';

  @override
  String get intervalTraining => 'Intervalový tréning';

  @override
  String get conditioning => 'Kondícia';

  @override
  String get cardioDetail =>
      'Rozvíja rýchlosť, vytrvalosť v tempe a aeróbnu základňu na regeneráciu v 2. zóne.';

  @override
  String get cardioSpec => 'SPRINT · 70–80 % · 2. zóna';

  @override
  String get cardioModes => 'Šprint / Tempo / Ľahké';

  @override
  String get lightCardioMode => '2. zóna';

  @override
  String get lightCardioDetail =>
      'Regenerácia v 2. srdcovej zóne. Bez cieľového progresu.';

  @override
  String get lightCardioSpec => '30–60 min · 2. zóna';

  @override
  String get durationLightCardio => '30-60 min';

  @override
  String get lightCardioIntro =>
      'Ideš 30–60 minút v druhej srdcovej zóne. Je to regenerácia, bez cieľového progresu. Štart spustí časovač a graf tepu. Zastav tréning, keď skončíš.';

  @override
  String get lightCardioSessionTitle => 'Ľahké kardio';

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
  String get findStrap => 'Nájdi pás';

  @override
  String get connected => 'Pripojené';

  @override
  String get age => 'Vek';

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
  String get bluetoothRequiredTitle => 'Bluetooth je vypnutý';

  @override
  String get bluetoothRequiredBody =>
      'Na nájdenie hrudných pásov ho treba zapnúť.';

  @override
  String get turnOnBluetooth => 'Zapnúť Bluetooth';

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
  String get tapToStart => 'Ťukni pre štart';

  @override
  String get reset => 'Reset';

  @override
  String get work => 'Práca';

  @override
  String get rest => 'Oddych';

  @override
  String get emomSetupTitle => 'Nastav EMOM';

  @override
  String get intervalSetupTitle => 'Nastav tréning';

  @override
  String get rounds => 'Kolá';

  @override
  String get emomSetupStandard => 'Štandard';

  @override
  String get emomSet => 'Nastav';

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
      'Angličák a tlak, zhyby a výpady. Desať opakovaní z každého. Dokonči čo najrýchlejšie.';

  @override
  String get speedFitAbout => 'O disciplíne SpeedFIT';

  @override
  String get speedFitCourseLead => 'Sprav tieto 3 cviky čo najrýchlejšie.';

  @override
  String get speedFitCoursePullUps => 'Zhyby';

  @override
  String get speedFitCourseLunges => 'Výpady';

  @override
  String get speedFitCourseStep1 =>
      'Začni angličákom a tlakom. Sprav 10 opakovaní s jednoručkami a po každom vytlač nad hlavu do stoja.';

  @override
  String get speedFitCourseStep2 =>
      'Bež 2 m k hrazde. Sprav 10 zhybov celým telom, rukami aj nohami.';

  @override
  String get speedFitCourseStep3 =>
      'Bež 15 m k výpadom. Sprav 10 výpadov s činkou na chrbte.';

  @override
  String get speedFitCourseStep4 =>
      'Bež 2 m späť k telefónu a stlač stop. Čas sa zaznamená.';

  @override
  String get speedFitCourseClose => 'Rozumiem';

  @override
  String get shortTrainingSaveTitle => 'Uložiť tento tréning?';

  @override
  String get shortTrainingSaveBody =>
      'Tento tréning trval kratšie ako 2 minúty.';

  @override
  String shortTrainingSaveBodySpeedFit(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekúnd',
      few: '$seconds sekundy',
      one: '1 sekundu',
    );
    return 'Tento tréning trval kratšie ako $_temp0.';
  }

  @override
  String get shortTrainingSave => 'Uložiť';

  @override
  String get interruptedTrainingTitle => 'Prerušený tréning';

  @override
  String get interruptedTrainingBody =>
      'Tréning bol automaticky uložený do histórie.';

  @override
  String get interruptedTrainingClose => 'Rozumiem';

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
  String get updateAvailable => 'Dostupná aktualizácia';

  @override
  String get updateAvailableBody => 'Je dostupná novšia verzia Petrik Fitness.';

  @override
  String get later => 'Neskôr';

  @override
  String get update => 'Aktualizovať';

  @override
  String get updateRequired => 'Povinná aktualizácia aplikácie';

  @override
  String get updateRequiredBody =>
      'Aktualizuj Petrik Fitness, aby si mohol aplikáciu ďalej používať.';

  @override
  String updateVersionStep(String from, String to) {
    return '$from → $to';
  }

  @override
  String get updateApp => 'Aktualizovať aplikáciu';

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
      'Napíš opakovania každej minúty. Prvá minúta sa zapíše do ostatných, kým niektorú nezmeníš.';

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
    return '$current / $total';
  }

  @override
  String roundOf(int current, int total) {
    return 'Kolo $current z $total';
  }

  @override
  String pauseAfterRound(int round) {
    return 'Pauza po kole $round';
  }

  @override
  String prepareRound(int round) {
    return 'Priprav sa na kolo $round';
  }

  @override
  String get cardioSessionTitle => 'Kardio intervaly';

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
  String get tabStandards => 'Cviky';

  @override
  String get tabProgram => 'Program';

  @override
  String get appBarStandards => 'Cviky';

  @override
  String get appBarProgram => 'Tréningový program';

  @override
  String get stdGoldChinTitle => 'Zhyby nadhmatom';

  @override
  String get stdGoldChinBody =>
      'Štart s úplne vystretými lakťami a nadhmatom, bez švihu. Prítah, kým brada neprejde nad hrazdu, a návrat do vystretia.';

  @override
  String get stdGoldSquatPullTitle => 'Drep a príťah';

  @override
  String get stdGoldSquatPullBody =>
      'Drep a príťah kettlebellu k hrudi, potom návrat do štartu.';

  @override
  String get stdGoldDipsTitle => 'Dipy';

  @override
  String get stdGoldDipsBody =>
      'Na bradlách z úplného vystretia lakťov dole do 90° s nohami vpredu. Sekundová výdrž a návrat do vystretia.';

  @override
  String get stdGoldLungeTitle => 'Výpady v chôdzi';

  @override
  String get stdGoldLungeBody =>
      'S činkou na pleciach krok do výpadu, kým koleno nie je asi v 90°.';

  @override
  String get stdGoldToesTitle => 'Špičky na hrazdu';

  @override
  String get stdGoldToesBody =>
      'Z visu s vystretými rukami zdvih nôh, kým sa špičky nedotknú hrazdy, a návrat do vystretia.';

  @override
  String get stdGoldBurpeeTitle => 'Angličák a tlak';

  @override
  String get stdGoldBurpeeBody =>
      'Angličák s jednoručkami a vytlačenie nad hlavu do stoja.';

  @override
  String get stdSilverRowTitle => 'Príťahy v ľahu';

  @override
  String get stdSilverRowBody =>
      'Telo visí. Dole sú ruky vystreté, hore sa hrudník dotkne tyče.';

  @override
  String get stdSilverHexTitle => 'Drepy s hex osou';

  @override
  String get stdSilverHexBody =>
      'Drep s hex osou, na ktorej sú z každej strany dve 20 kg kotúče.';

  @override
  String get stdSilverBenchTitle => 'Dipy na lavičke';

  @override
  String get stdSilverBenchBody =>
      'Ruky na lavičke, lakte vystreté. Dole, kým lakte nie sú v 90°, a vytlačenie späť.';

  @override
  String get stdSilverLungeTitle => 'Výpady';

  @override
  String get stdSilverLungeBody =>
      'Jednoručky sa nekladú na zem. Výpad s kolenom v 90°.';

  @override
  String get stdSilverSitTitle => 'Sed-ľah so záťažou';

  @override
  String get stdSilverSitBody =>
      '10 kg kotúč na hrudi. Sed-ľah, kým trup nie je zvislo.';

  @override
  String get stdSilverSnatchTitle => 'Trh kettlebellom';

  @override
  String get stdSilverSnatchBody =>
      'Jeden kettlebell zo zeme až do úplného vystretia nad hlavu.';

  @override
  String get stdBronzeChinTitle => 'Zhyby podhmatom';

  @override
  String get stdBronzeChinBody =>
      'Podhmat. Prítah, kým sa hrudník nedotkne hrazdy. Päty ostávajú na zemi, bez švihu.';

  @override
  String get stdBronzeSquatTitle => 'Drep s kettlebellom';

  @override
  String get stdBronzeSquatBody =>
      'Drep, kým sa kettlebell nedotkne zeme, a návrat do stoja.';

  @override
  String get stdBronzePushTitle => 'Kliky';

  @override
  String get stdBronzePushBody =>
      'Dole s lakťami od tela, kým nie sú v 90°. Telo ostáva v priamke.';

  @override
  String get stdBronzeLungeTitle => 'Výpady vzad';

  @override
  String get stdBronzeLungeBody =>
      'Jednoručka pri hrudi. Krok vzad, kým sa zadné koleno nedotkne zeme v 90°.';

  @override
  String get stdBronzeSitTitle => 'Sed-ľah';

  @override
  String get stdBronzeSitBody =>
      'Kolená a bedrá v 90°. Sed-ľah a dotyk chodidiel oboma rukami.';

  @override
  String get stdBronzeSwingTitle => 'Švih kettlebellom';

  @override
  String get stdBronzeSwingBody =>
      'Švih kettlebellu spomedzi nôh až do úplného zdvihu nad hlavu.';

  @override
  String get stdStrengthChinDial => 'Zhyby\nso záťažou';

  @override
  String get stdStrengthDipDial => 'Dipy\nso záťažou';

  @override
  String get stdStrengthDeadliftDial => 'Mŕtvy\nťah';

  @override
  String get stdStrengthSquatDial => 'Drep';

  @override
  String get stdStrengthChinTitle => 'Zhyby so záťažou';

  @override
  String get stdStrengthChinBody =>
      'Nadhmat s kotúčom na opasku. Prítah, kým brada neprejde nad hrazdu, a návrat do vystretých lakťov.';

  @override
  String get stdStrengthDipTitle => 'Dipy so záťažou';

  @override
  String get stdStrengthDipBody =>
      'Na bradlách s kotúčom na opasku. Dole, kým lakte nie sú v 90°, a vytlačenie do vystretia.';

  @override
  String get stdStrengthDeadliftTitle => 'Mŕtvy ťah';

  @override
  String get stdStrengthDeadliftBody =>
      'Predklon a zdvih tyče zo zeme do stoja. Chrbát ostáva rovný a tyč ide tesne pri nohách.';

  @override
  String get stdStrengthSquatTitle => 'Drep';

  @override
  String get stdStrengthSquatBody =>
      'Tyč na pleciach. Drep, kým boky neklesnú pod kolená, a návrat do stoja.';

  @override
  String get stdSpeedFitPullUpBody =>
      'Sprav 10 zhybov celým telom, rukami aj nohami.';

  @override
  String get stdSpeedFitLungeBody => 'Sprav 10 výpadov s činkou na chrbte.';

  @override
  String get categoryCompetition => 'Simulácia súťaže';

  @override
  String get categoryStrength => 'Silová príprava';

  @override
  String get categoryEndurance => 'Vytrvalostná príprava';

  @override
  String get categorySprint => 'Krátky sprint (výbušnosť)';

  @override
  String get categoryConditioning => 'Kondičná príprava';

  @override
  String get strengthTitle => 'Silový tréning';

  @override
  String get strengthBadge => 'Maximálna sila';

  @override
  String get strengthMode => 'Ťažko';

  @override
  String get strengthDetail =>
      'Tri cviky na budovanie a udržiavanie maximálnej sily: zhyb, dip a mŕtvy ťah alebo drep.';

  @override
  String get strengthSpec => '3 cviky · zhyb, dip, DL / drep';

  @override
  String get strengthInstructions =>
      'Buduj a udržiavaj maximálnu silu. Zhyb, dip a mŕtvy ťah alebo drep. Oddychuj tak dlho, ako potrebuje ďalšia ťažká séria.';

  @override
  String historyHighZones(int percent) {
    return '$percent% v Z4 / Z5';
  }

  @override
  String get myAccountTitle => 'Môj účet';

  @override
  String get membershipSection => 'Členstvo a tréningové programy';

  @override
  String get trainingPreferencesSection => 'Predvoľby tréningu';

  @override
  String get preferencesSection => 'Predvoľby';

  @override
  String get aboutTheAppSection => 'O aplikácii';

  @override
  String get membershipNoProgramBody =>
      'Zatiaľ nemáš zakúpený tréningový program. Prezri si katalóg a začni.';

  @override
  String get membershipGuestBody =>
      'Tréningové programy a nákupy sú viazané na účet po prihlásení.';

  @override
  String get exploreTrainingPrograms => 'Preskúmať tréningové programy';

  @override
  String get activeProgramAccess => 'Aktívny prístup';

  @override
  String get deviceIdCopied => 'ID zariadenia skopírované';

  @override
  String get profileSection => 'Profil';

  @override
  String get onboardingAppBarTitle => 'Nastavenie profilu';

  @override
  String get onboardingInfo =>
      'Tieto údaje sú potrebné na správne zobrazenie hodnôt v aplikácii, ako sú tréningy a maximálna srdcová frekvencia.';

  @override
  String get onboardingSex => 'Pohlavie';

  @override
  String get onboardingMale => 'Muž';

  @override
  String get onboardingFemale => 'Žena';

  @override
  String get onboardingLevel => 'Úroveň tréningov';

  @override
  String get onboardingLevelHint =>
      'Môžeš vybrať aj viac. Zoradené od ľahšej po ťažšiu.';

  @override
  String get onboardingEasier => 'Ľahšia';

  @override
  String get onboardingMedium => 'Stredná';

  @override
  String get onboardingHarder => 'Ťažšia';

  @override
  String get onboardingMaxHrLabel => 'Maximálna srdcová frekvencia (bpm)';

  @override
  String onboardingAgeRange(int min, int max) {
    return 'Zadaj vek od $min do $max.';
  }

  @override
  String get onboardingContinue => 'Pokračovať';

  @override
  String get onboardingSave => 'Uložiť';

  @override
  String get onboardingSaveFailed => 'Profil sa nepodarilo uložiť.';

  @override
  String get bleModuleActive => 'BLE modul aktívny';

  @override
  String get rescan => 'Znova skenovať';

  @override
  String get removePairing => 'Zrušiť párovanie';

  @override
  String get scanRadarTitle => 'Hľadanie BLE snímačov';

  @override
  String get scanRadarBody => 'Skenujem hrudné pásy v okolí…';

  @override
  String get scanProtocol => 'Protokol: GATT HR';

  @override
  String get scanLive => 'Živé skenovanie';

  @override
  String get lastStrapSection => 'Naposledy použitý pás (uložené zariadenie)';

  @override
  String get autoSync => 'Auto-sync';

  @override
  String get strapReady => 'Pripravené na spojenie';

  @override
  String get connectSensor => 'Pripojiť snímač';

  @override
  String foundStraps(int count) {
    return 'Nájdené BLE zariadenia ($count)';
  }

  @override
  String get liveSignal => 'Živý signál';

  @override
  String get bleHr => 'BLE HR';

  @override
  String signalDbm(int dbm) {
    return '$dbm dBm';
  }

  @override
  String strapId(String id) {
    return 'ID: $id';
  }

  @override
  String get autoConnectTitle => 'Automatické pripojenie';

  @override
  String get autoConnectBody =>
      'Automaticky pripojiť známy pás pri štarte aplikácie';

  @override
  String get strapInstructionsTitle => 'Inštrukcie pre snímač';

  @override
  String get strapInstructionsBody =>
      'Pre presné meranie navlhči elektródy pásu vodou a upevnite snímač priamo pod hrudný kôš.';

  @override
  String get strapInstructionsSupport =>
      'Aplikácia podporuje štandardné Bluetooth Low Energy (BLE) snímače s profilom Heart Rate.';

  @override
  String get strapFooterProfile => 'Štandardný profil Heart Rate';

  @override
  String get savedStrapWaiting => 'Čaká na signál';

  @override
  String get savedStrapName => 'Uložený pás';

  @override
  String get connectedDevices => 'Pripojené zariadenia';

  @override
  String get addDevice => 'Pridať zariadenie';

  @override
  String get deviceConnected => 'Pripojené';

  @override
  String get strengthSetupTitle => 'Nastav silový tréning';

  @override
  String get strengthSets => 'Série';

  @override
  String get strengthSetNow => 'Cvič';

  @override
  String get strengthDoneSets => 'Hotové série';

  @override
  String get strengthReps => '3-5 opakovaní';

  @override
  String get restBetweenSets => 'Prestávka medzi sériami';

  @override
  String strengthSetOf(int current, int total) {
    return 'Séria $current / $total';
  }

  @override
  String pauseAfterSet(int set) {
    return 'Pauza po sérii $set';
  }

  @override
  String prepareSet(int set) {
    return 'Priprav sériu $set';
  }

  @override
  String get doneSet => 'Hotová séria';

  @override
  String get skipRest => 'Preskočiť oddych';

  @override
  String get strengthCooldown => 'Vychladnutie';

  @override
  String get strengthWarmupTitle => 'Rozcvika sa';

  @override
  String get strengthWarmupIntro =>
      'Pred pracovnými sériami sa rozcvič s týmito váhami.';

  @override
  String get strengthWarmupRestHint =>
      'Medzi rozcvikovacími sériami oddychuj 1–2 minúty.';

  @override
  String strengthWarmupPlannedLoad(String unit) {
    return 'Plánovaná pracovná záťaž ($unit)';
  }

  @override
  String get strengthWarmupPlannedHint =>
      'Z minulého tréningu alebo z plánu. Uprav, ak dnes ideš na inú váhu.';

  @override
  String strengthWarmupSetEmpty(int reps) {
    return '$reps × na prázdno';
  }

  @override
  String strengthWarmupSetWeighted(int reps, String load) {
    return '$reps × $load';
  }

  @override
  String get strengthWarmupStart => 'Ísť na ostré série';

  @override
  String get weightsTitle => 'Váhy';

  @override
  String get weightsHint => 'Napíš váhu a opakovania v každej sérii.';

  @override
  String get setRepsMark => 'opak.';

  @override
  String get weightUnit => 'kg';

  @override
  String get saveWeights => 'Uložiť váhy';

  @override
  String get keyboardDone => 'Hotovo';

  @override
  String exerciseWeightLine(int index, String weight) {
    return 'Cvik $index: $weight';
  }

  @override
  String strengthSetArrow(int from, int to) {
    return 'Séria $from → $to';
  }

  @override
  String get cardioActivity => 'Aktivita';

  @override
  String get cardioAirBike => 'Air bike';

  @override
  String get cardioSkiErg => 'SkiErg';

  @override
  String get cardioRowing => 'Veslovanie';

  @override
  String get cardioRunning => 'Beh';

  @override
  String get cardioBike => 'Bicykel';

  @override
  String get cardioJumpRope => 'Švihadlo';

  @override
  String get units => 'Jednotky';

  @override
  String get metric => 'Metrické';

  @override
  String get imperial => 'Imperiálne';

  @override
  String onboardingWeight(String unit) {
    return 'Hmotnosť ($unit)';
  }

  @override
  String onboardingWeightRange(int min, int max, String unit) {
    return 'Zadaj hmotnosť od $min do $max $unit.';
  }

  @override
  String caloriesValue(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get historyCalories => 'Kalórie';

  @override
  String get chartFullScreen => 'Na celú obrazovku';

  @override
  String get chartClose => 'Zavrieť';

  @override
  String get detailHeartCourse => 'Priebeh tepu';

  @override
  String get detailZones => 'Rozdelenie zón';

  @override
  String get detailReps => 'Opakovania';

  @override
  String get historyEditRepetitions => 'Upraviť opakovania';

  @override
  String get historyEditWeights => 'Upraviť váhy';

  @override
  String get detailOutput => 'Objem';

  @override
  String get detailOutputHint => 'Opakovania za minútu × EMOM';

  @override
  String get detailStrengthVolumeHint => 'Váha × opakovania';

  @override
  String get detailDuration => 'Trvanie';

  @override
  String get detailMaxHeart => 'Max. tep';

  @override
  String detailZoneRange(int zone, int low, int high) {
    return 'Z$zone ($low–$high)';
  }

  @override
  String get pagesSection => 'Pages';

  @override
  String get paywallPage => 'Paywall';

  @override
  String get paywallTitle => 'Odomkni prémium';

  @override
  String get paywallBenefitAds => 'Žiadne reklamy';

  @override
  String get paywallBenefitHistory => 'Celá tréningová história';

  @override
  String get paywallBenefitStats => 'Grafy a štatistiky zlepšovania výkonu';

  @override
  String get paywallBenefitTypes => 'Odomknuté všetky typy tréningov';

  @override
  String get paywallMonthly => 'Mesačne';

  @override
  String get paywallYearly => 'Ročne';

  @override
  String get paywallLifetime => 'Lifetime';

  @override
  String get paywallPerMonth => 'za mesiac';

  @override
  String get paywallPerYear => 'za rok';

  @override
  String get paywallOnce => 'jednorazovo';

  @override
  String get paywallOrDivider => '— ALEBO —';

  @override
  String get paywallTopChoice => 'Top voľba';

  @override
  String get paywallPlanBeginner => 'Začiatočník';

  @override
  String get paywallPlanBeginnerDescription =>
      'Ešte bez prvého čistého opakovania. Program ťa dostane k prvému zhybu a dipu.';

  @override
  String get paywallPlanAdvanced => 'Pokročilý';

  @override
  String get paywallPlanAdvancedDescription =>
      'Už dávaš prvé opakovania. Program ťa posunie k dlhšej sérii.';

  @override
  String get paywallPlanPro => 'Pro';

  @override
  String get paywallPlanProDescription =>
      'Sériu už udržíš. Výkon, únava a práca na rekord.';

  @override
  String get paywallSubscriptionMonthly => 'Premium mesačne';

  @override
  String get paywallSubscriptionYearly => 'Premium ročne';

  @override
  String get paywallPriceUnavailable => 'Nedostupné';

  @override
  String paywallYearlyUpsell(String difference) {
    return 'Za $difference navyše máš program Začiatočník a Premium natrvalo.';
  }

  @override
  String get paywallPriceSuffixOnce => '/ jednorazovo';

  @override
  String get paywallPriceSuffixMonth => '/ mesiac';

  @override
  String get paywallPriceSuffixYear => '/ rok';

  @override
  String get paywallContinue => 'Pokračovať';

  @override
  String get paywallSkip => 'Preskočiť';

  @override
  String get paywallClose => 'Zavrieť';

  @override
  String get paywallBenefitLibrary =>
      'Knižnica tréningov s vlastnými parametrami';

  @override
  String get paywallSectionPlans => 'Tréningové programy';

  @override
  String get paywallSectionUpgrades => 'Upgrady';

  @override
  String get paywallSectionSubscription => 'Predplatné';

  @override
  String get paywallWebPurchaseTitle => 'Už máš nákup z webu?';

  @override
  String get paywallRestorePurchases => 'Obnoviť nákupy';

  @override
  String get paywallRestorePurchasesHint =>
      'Obnoví nákupy z App Store a Google Play po pripojení platieb v appke.';

  @override
  String get paywallPurchaseSoon => 'Nákup v appke čoskoro.';

  @override
  String get paywallSelectProduct => 'Najprv vyber program alebo predplatné.';

  @override
  String get paywallStoreUnavailable =>
      'Nákup v appke na tomto zariadení nie je dostupný.';

  @override
  String get paywallPurchaseSuccess => 'Nákup overený. Premium je odomknuté.';

  @override
  String get paywallPurchaseFailed => 'Nákup sa nepodarilo dokončiť.';

  @override
  String get paywallPurchaseTimeout =>
      'Nákup vypršal. Skús znova alebo obnov nákupy.';

  @override
  String get paywallRestoreSuccess => 'Nákupy obnovené.';

  @override
  String get paywallActivateAccess => 'Aktivovať prístup';

  @override
  String get paywallActivateAccessSubtitle =>
      'Už si platil na fitness.petrixon.com alebo v Google Play? Prihlás sa e-mailom – načítame webový nákup a obnovíme platbu v appke.';

  @override
  String get paywallActivateSuccess =>
      'Prístup aktivovaný. Premium je odomknuté.';

  @override
  String get paywallActivateNothingFound =>
      'Pre tento účet sme nenašli nákup. Použi e-mail z webovej platby alebo rovnaký Google účet v Play na tomto telefóne.';

  @override
  String get paywallActivateStoreError =>
      'Nákup v appke sa nepodarilo overiť. Skús znova.';

  @override
  String get paywallActivateWebOnlyHint =>
      'Prihlás sa e-mailom z fitness.petrixon.com. Obnova z Google Play vyžaduje Android a účet v Play.';

  @override
  String get paywallPurchaseLinkedElsewhere =>
      'Tento nákup v Google Play je už prepojený s iným účtom Petrik Fitness. Prihlás sa tým e-mailom alebo kontaktuj podporu.';

  @override
  String get paywallSubscriptionLegal =>
      'Predplatné sa automaticky obnovuje. Zrušiť môžeš v nastaveniach účtu v App Store alebo Google Play.';

  @override
  String get paywallCatalogRetry =>
      'Ponuku sa nepodarilo načítať. Klepni pre opakovanie.';

  @override
  String get accountSection => 'Účet';

  @override
  String get continueWithEmail => 'Pokračovať s e-mailom';

  @override
  String get continueWithoutAccount => 'Pokračovať bez prihlásenia';

  @override
  String get welcomeTitle => 'Petrik Fitness';

  @override
  String get welcomeBody => 'BUĎME ZDRAVŠÍ, RÝCHLEJŠÍ, SILNEJŠÍ';

  @override
  String get guestDataWarning =>
      'Bez účtu ostanú tréningy len v tomto telefóne. Odinštalovanie aplikácie alebo strata telefónu ich môže zmazať. Prihlásiť sa a synchronizovať môžeš aj neskôr.';

  @override
  String get emailContinueBody =>
      'Napíš svoj e-mail. Pošleme ti šesťmiestny kód.';

  @override
  String get guestUsingTitle => 'Tento telefón je bez účtu';

  @override
  String get guestUsingBody =>
      'Tréningy a nastavenia v tomto telefóne nie sú zálohované. Prihlás sa, keď ich chceš mať aj na ďalších telefónoch.';

  @override
  String get signInToSync => 'Prihlásiť sa a synchronizovať';

  @override
  String get syncSection => 'Synchronizácia';

  @override
  String get syncSynced => 'Synchronizované';

  @override
  String get syncPending => 'Čaká na synchronizáciu';

  @override
  String get syncFailed =>
      'Synchronizácia sa nedokončila. Kópia v telefóne ostala.';

  @override
  String get syncLocal => 'Len v tomto telefóne';

  @override
  String get foundProfileTitle => 'Našli sme existujúci profil';

  @override
  String get foundProfileBody =>
      'Tento účet už obsahuje osobné nastavenia. Ktoré chceš používať?';

  @override
  String get profileChoiceNote =>
      'Toto rozhodnutie nemení tréningovú históriu.';

  @override
  String get useAccountSettings => 'Použiť nastavenia z účtu';

  @override
  String get usePhoneSettings => 'Použiť nastavenia z tohto telefónu';

  @override
  String get noProfileYet => 'Zatiaľ bez profilu';

  @override
  String get historyChoiceTitle =>
      'Čo chceš urobiť so svojou tréningovou históriou?';

  @override
  String get useAccountHistory => 'Použiť históriu z môjho účtu';

  @override
  String get usePhoneHistory => 'Použiť históriu z tohto telefónu';

  @override
  String get mergeHistory => 'Zlúčiť obe histórie';

  @override
  String get mergeRecommended => 'Odporúčané';

  @override
  String get historyReplaceWarning =>
      'Tým nahradíš históriu, ktorá sa teraz používa v účte. Kópia z účtu ostane zálohovaná a dá sa obnoviť.';

  @override
  String get historyAccountBody =>
      'História v účte ostane. Tréningy, ktoré sú len v tomto telefóne, ostanú v telefóne a nenahrajú sa.';

  @override
  String get historyPhoneBody =>
      'História z telefónu sa stane históriou v účte.';

  @override
  String get historyMergeBody =>
      'Zachovajú sa všetky tréningy, výsledky, dátumy aj rekordy. Tréning, ktorý je na oboch stranách, sa uloží raz.';

  @override
  String get confirmHistory => 'Nahradiť históriu v účte';

  @override
  String historySessions(int count) {
    return '$count tréningov';
  }

  @override
  String historyRange(String summary, String from, String to) {
    return '$summary, $from – $to';
  }

  @override
  String get deleteAccount => 'Vymazať účet';

  @override
  String get deleteAccountTitle => 'Vymazať tento účet?';

  @override
  String get deleteAccountBody =>
      'Tento telefón sa odhlási. Stratíš históriu tréningov, onboarding (vek, pohlavie, hmotnosť, pokojový tep a štandardy) a nastavenia tréningu uložené k účtu.';

  @override
  String get deleteAccountPurchase =>
      'Zakúpený tréningový program ostáva. Kedykoľvek sa môžeš prihlásiť rovnakým e-mailom a appku znova prepnúť do Premium.';

  @override
  String get deleteAccountConfirm => 'Vymazať účet';

  @override
  String get couldNotSyncTitle => 'Synchronizácia sa nepodarila';

  @override
  String get couldNotSyncBody =>
      'Tréningy a nastavenia v tomto telefóne ostali. Skús to znova, keď budeš online.';

  @override
  String get tryAgain => 'Skúsiť znova';

  @override
  String get signIn => 'Prihlásiť sa';

  @override
  String get signingInProgress => 'Prihlasujem a synchronizujem dáta…';

  @override
  String get createAccount => 'Vytvoriť účet';

  @override
  String get alreadyPurchased => 'Už mám kúpený tréningový program';

  @override
  String get unlockPurchase => 'Už mám tréningový program';

  @override
  String get unlockPurchaseBody =>
      'Už vlastníš zakúpený tréningový program? Over e-mail, ktorým si platil, a odomkne sa Premium.';

  @override
  String get email => 'E-mail';

  @override
  String get verificationCode => 'Overovací kód';

  @override
  String get pasteCode => 'Vložiť kód';

  @override
  String get resendCode => 'Poslať nový kód';

  @override
  String resendIn(int seconds) {
    return 'Nový kód o $seconds s';
  }

  @override
  String get wrongCode => 'E-mail, heslo alebo kód nesedí.';

  @override
  String get expiredCode => 'Kód vypršal.';

  @override
  String get tooManyAttempts => 'Priveľa pokusov. Požiadaj o nový kód.';

  @override
  String get rateLimited => 'Priveľa žiadostí. Chvíľu počkaj.';

  @override
  String get linkConflict => 'Tento e-mail je už prepojený s iným účtom.';

  @override
  String get authUnavailable => 'Prihlásenie teraz nie je dostupné.';

  @override
  String get invalidAuth => 'Skontroluj e-mail a heslo s aspoň 10 znakmi.';

  @override
  String get premiumOn => 'Premium je zapnuté';

  @override
  String get premiumOff => 'Premium je vypnuté';

  @override
  String get premiumUnlockedTitle => 'Premium je odomknuté';

  @override
  String get premiumUnlockedBody =>
      'Tento e-mail má Premium. Celá appka je otvorená.';

  @override
  String get premiumMissingTitle => 'Na tomto e-maile nie je Premium';

  @override
  String get premiumMissingBody =>
      'Tento e-mail nemá nákup, ktorý odomyká Premium. Účet ostáva prihlásený.';

  @override
  String get premiumTryAnotherEmail => 'Použiť iný e-mail';

  @override
  String get premiumBuy => 'Kúpiť Premium';

  @override
  String get noPrograms => 'Zatiaľ žiadny zakúpený tréningový program';

  @override
  String get myPrograms => 'Moje tréningové programy';

  @override
  String get purchasedPlans => 'Tvoje programy';

  @override
  String get choosePlan => 'Vybrať program';

  @override
  String get myPlansActivate => 'Aktivovať';

  @override
  String get myPlansActive => 'Aktívny';

  @override
  String get myPlansGetPlan => 'Získať program';

  @override
  String get myPlansOpenPlan => 'Otvoriť program';

  @override
  String get myPlansBrowseHint =>
      'Prehľad programov, ktoré máš alebo si môžeš kúpiť';

  @override
  String get myPlansActivated => 'Tento program je teraz aktívny.';

  @override
  String get downloadFailed => 'Tréningový program sa nepodarilo načítať.';

  @override
  String get sessions => 'Relácie';

  @override
  String get thisPhone => 'Tento telefón';

  @override
  String get revokeSession => 'Odhlásiť';

  @override
  String get signOutEverywhere => 'Odhlásiť všade';

  @override
  String get signOut => 'Odhlásiť sa';

  @override
  String get signOutUnsavedTitle => 'Zmeny nie sú na účte';

  @override
  String get signOutUnsavedBody =>
      'Tréningový plán alebo jeho hodnoty sa nepodarilo odoslať. Skontroluj pripojenie na internet. Ak sa odhlásiš teraz, tieto zmeny sa stratia.';

  @override
  String get legalSection => 'Právne';

  @override
  String get privacyPolicy => 'Ochrana údajov';

  @override
  String get termsOfUse => 'Obchodné podmienky';

  @override
  String get tabProgression => 'Progres';

  @override
  String get appBarProgression => 'Progres';

  @override
  String get progressionEmpty =>
      'Začni trénovať. Údaje progresu sa začnú ukazovať po ukončení aspoň dvoch tréningov.';

  @override
  String progressionStrengthHint(String unit) {
    return '$unit × opakovania';
  }

  @override
  String get progressionRepetitions => 'Opakovania';

  @override
  String get progressionTime => 'Čas';

  @override
  String get performancePrevious => 'Predchádzajúci tréning';

  @override
  String get performanceCurrent => 'Tento tréning';

  @override
  String get progressionPerformance => 'Výkon';

  @override
  String get progressionPerformanceHint =>
      'Špička tepu a pokles za 60 sekúnd. Pri EMOM do začiatku ďalšej minúty.';

  @override
  String get progressionPeak => 'Špička';

  @override
  String get progressionDrop => 'Pokles';

  @override
  String get chartExercise => 'Cvik';

  @override
  String get chartDifference => 'Rozdiel';

  @override
  String get chartOfMaximum => 'Z maxima';

  @override
  String get chartZone => 'Zóna';

  @override
  String get cardioSetupTitle => 'Nastav kardio';

  @override
  String get cardioSetupType => 'Typ';

  @override
  String get cardioSprint => 'Šprint';

  @override
  String get cardioSteady => 'Tempo';

  @override
  String get cardioZoneTab => '2. zóna';

  @override
  String get cardioWindow => 'Okno';

  @override
  String get cardioEvery => 'Každé';

  @override
  String get cardioZoneDuration => 'Trvanie';

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String cardioSprintSummary(String rest, int rounds) {
    return '10 s šprint · $rest oddych · $rounds kôl';
  }

  @override
  String cardioSteadySummary(String rest, int rounds) {
    return '$rest oddych · $rounds kôl';
  }

  @override
  String get cardioEasyPace => 'Ľahké tempo';

  @override
  String cardioEasyMark(String time) {
    return '$time ľahko';
  }

  @override
  String get cardioSprintMark => '10 s\nšprint';

  @override
  String cardioSprintLap(int seconds) {
    return '${seconds}s sprint';
  }

  @override
  String cardioTempoLap(int seconds) {
    return '${seconds}s hard';
  }

  @override
  String get cardioSprintHint =>
      'Začínaš zľahka. 5-10 s šprint príde na konci okna. Okno ide od 3:00 po 1:00. Počet kôl si nastavíš.';

  @override
  String get cardioSteadyHint =>
      'Začínaš zľahka. 15–30 s na 70–80 % príde na konci každého okna, každé 1:30 až 3:00. Asi 30 min.';

  @override
  String get cardioZoneHint =>
      '30–60 minút v druhej srdcovej zóne. Regenerácia, bez cieľového progresu.';

  @override
  String get cardioSprintSession => 'Šprintové intervaly';

  @override
  String get cardioSteadySession => 'Tempo 70–80 %';

  @override
  String get progressionHeart => 'Tep';

  @override
  String get progressionMeanPeak => 'Priemerná špička BPM';

  @override
  String get progressionAfterMinute => 'Po 1 min';

  @override
  String get progressionBeforeMinute => 'Pred minútou';

  @override
  String get personalizedPlanTitle => 'Plán na mieru';

  @override
  String get personalizedPlanIntro =>
      'Zadaj výsledky testov a tabuľky nižšie sa hneď prepočítajú. Čísla v poliach sú príklad.';

  @override
  String get programSetPlan => 'Nastaviť plán';

  @override
  String get programSetConfirm => 'Potvrdiť';

  @override
  String get programSetEndsPrevious =>
      'Predošlý plán bude ukončený. Odcvičené tréningy ostanú v histórii.';

  @override
  String get programSetStrengthOnly =>
      'Plán začne silovou fázou: nastaví sa len sila, ostatné tréningy ostanú bez zmeny.';

  @override
  String get programSetOverwrites =>
      'Plán začne od 1. týždňa a prepíše súčasné nastavenia tréningov.';

  @override
  String get programLength => 'Dĺžka prípravy (mesiace)';

  @override
  String get programLengthLong => '4+';

  @override
  String get programTotalMonths => 'Mesiacov spolu';

  @override
  String get programDiscipline => 'Disciplína';

  @override
  String get programMaxStrength => 'Maximálna sila';

  @override
  String get programMaxMode => 'Zadávam maximá ako';

  @override
  String get programMaxModeOneRepMax => '1RM (odhad)';

  @override
  String get programMaxModeTest => 'Test 3–5RM';

  @override
  String get programLiftPullUp => 'Zhyby, závažie (kg)';

  @override
  String get programLiftDip => 'Dipy, závažie (kg)';

  @override
  String get programLiftDeadlift => 'Mŕtvy ťah (kg)';

  @override
  String get programLiftSquat => 'Drep (kg)';

  @override
  String get programTestRepetitions => 'Opakovania';

  @override
  String programEstimatedOneRepMax(String weight) {
    return '1RM ≈ $weight kg';
  }

  @override
  String get programEnduranceTests => 'Testy silovej vytrvalosti (opakovania)';

  @override
  String get programEnduranceTestsNote =>
      'Z výsledku testu sa vypočíta štart EMOM, teda opakovania za minútu. Ceruzkou ho môžeš zmeniť. Ak ho v overovacom EMOM neudržíš 5 minút, zníž ho.';

  @override
  String get programTestOneSet => 'Max. v jednej sérii';

  @override
  String get programTestOneSetMinute => 'Max. v sérii, do 1 min';

  @override
  String get programTestOneMinute => 'Max. za 1 minútu';

  @override
  String get programEmomStart => 'Štart EMOM';

  @override
  String get programStartRestore => 'Vrátiť vypočítaný počet';

  @override
  String get programStartEdit => 'Zmeniť vypočítaný počet';

  @override
  String programEmomFormulaCapped(int test, int divisor, int maximum) {
    return '$test ÷ $divisor, max. $maximum';
  }

  @override
  String get programByFeelHint => 'Pri Silver a Bronze podľa výkonu.';

  @override
  String programFieldRange(int min, int max) {
    return '$min–$max';
  }

  @override
  String programPhaseNote(int total, int strength) {
    String _temp0 = intl.Intl.pluralLogic(
      strength,
      locale: localeName,
      other: '$strength týždňov',
      few: '$strength týždne',
      one: '1 týždeň',
    );
    return 'Pri $total týždňoch ide najprv silová fáza a ľahké kardio: $_temp0 (doplnkové cviky sú v nej v poriadku). Potom nasleduje 12 týždňov komplexného plánu. Tabuľka sily platí pre celú prípravu, ostatné tabuľky pre posledných 12 týždňov.';
  }

  @override
  String get programTablesNote =>
      'Tabuľky sú orientačné. Ak v niektorom týždni záťaž už nezvládaš zvýšiť, je v poriadku od toho týždňa ju len udržiavať alebo ju znížiť na predošlú úroveň a tú držať. Pri udržiavaní drž intenzitu, aj keď je menej sérií alebo opakovaní.';

  @override
  String get programWeek => 'Týždeň';

  @override
  String get programPhase => 'Fáza';

  @override
  String get programPhaseStrength => 'Silová';

  @override
  String get programPhaseComplex => 'Komplexná';

  @override
  String get programStrengthTitle => 'Silový tréning';

  @override
  String get programStrengthPullUp => 'Zhyby (prídavné)';

  @override
  String get programStrengthDip => 'Dipy (prídavné)';

  @override
  String get programStrengthDeadlift => 'Mŕtvy ťah';

  @override
  String get programStrengthSquat => 'Drep';

  @override
  String get programSets => 'Série × opakovania';

  @override
  String get programSetsRegular => '3–5 × 3–5';

  @override
  String get programSetsDeload => '2 × 3–5 (odľahčenie)';

  @override
  String programKg(String weight) {
    return '$weight kg';
  }

  @override
  String get programStrengthNote =>
      'Oddych medzi sériami 3 minúty. Váhu pridávaj, len ak zvládneš všetky série technicky čisto, inak ostaň na rovnakej. Cieľ je približne 90 % 1RM, nad to sa váha nezvyšuje. Ak váhu nezvládaš pridať, drž ju alebo zníž na predošlú a udržiavaj.';

  @override
  String get programEmomTitle => 'EMOM';

  @override
  String get programEmomTargets => 'Opakovania za minútu';

  @override
  String programEmomTarget(String exercise, int repetitions) {
    return '$exercise: $repetitions';
  }

  @override
  String programEmomTargetByFeel(String exercise) {
    return '$exercise: podľa výkonu';
  }

  @override
  String get programEmomBlock => 'Dĺžka bloku na cvik';

  @override
  String get programEmomTotal => 'Spolu';

  @override
  String programMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get programEmomChange => 'Čo sa zmenilo';

  @override
  String get programEmomStartWeek => 'Štart';

  @override
  String get programEmomLongerBlock => 'Dlhší blok o 1 min, opakovania držíš';

  @override
  String get programEmomMoreRepetitions => 'Viac opakovaní, blok rovnaký';

  @override
  String programEmomAddedExercise(String change) {
    return '$change; pribudol cvik';
  }

  @override
  String get programEmomNote =>
      'EMOM používa v každom týždni tie isté cviky ako simulácia. Poslednú minútu každého bloku choď na maximum. V jednom týždni rastie len jedna vec: buď dĺžka bloku, alebo počet opakovaní. Ak niečo nezvládaš zvýšiť, drž čísla predošlého týždňa.';

  @override
  String get programExercise => 'Cvik';

  @override
  String get programLoad => 'Záťaž';

  @override
  String get programLastMinute => 'Posledná minúta bloku';

  @override
  String get programLoadBodyWeight => 'vlastná váha';

  @override
  String programLoadPlate(int weight) {
    return 'kotúč $weight kg';
  }

  @override
  String programLoadKettlebell(int weight) {
    return 'kettlebell $weight kg';
  }

  @override
  String programLoadBarbell(int weight) {
    return 'činka $weight kg';
  }

  @override
  String get programLoadLevelRules => 'podľa pravidiel úrovne';

  @override
  String get programLastMinuteMaximum => 'maximum';

  @override
  String get programLastMinuteDip => 'pridaj 5–10 a viac';

  @override
  String get programLastMinuteLegRaise => 'pridaj 5–10';

  @override
  String get programLastMinuteSquat => '30 sekúnd na maximum';

  @override
  String get programLastMinuteLunge => 'pridaj 4–6';

  @override
  String get programSimulationTitle => 'Simulácia';

  @override
  String get programExerciseCount => 'Počet cvikov';

  @override
  String get programExercises => 'Cviky';

  @override
  String get programWorkAndRest => 'Čas práce a oddychu';

  @override
  String get programSimulationNote =>
      'Ak nezvládaš ďalší krok času alebo cviku, opakuj predošlý týždeň a udržiavaj ho.';

  @override
  String get programSimulationLevelNote =>
      'Pri úrovni Silver a Bronze sa cviky a váhy líšia od Gold. Presné podmienky sú v oficiálnych pravidlách IFBB (príloha B).';

  @override
  String get programSpeedFitTitle => 'SpeedFIT';

  @override
  String programSpeedFitAttempt(int number) {
    return 'Pokus $number';
  }

  @override
  String programSpeedFitAttemptRepetitions(int number, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opakovaní',
      few: '$count opakovania',
      one: '1 opakovanie',
    );
    return 'Pokus $number: $_temp0';
  }

  @override
  String get programSpeedFitNote =>
      'Tri pokusy s oddychom 3–5 minút. Číslo je počet opakovaní na každom z troch stanovíšť (angličáky, zhyby, výpady). Ak nezvládaš vyšší počet opakovaní, drž číslo predošlého týždňa a udržiavaj.';

  @override
  String get programSprintTitle => 'Šprintové intervaly (15 minút po sile)';

  @override
  String get programSprintNote =>
      'Ak nezvládaš kratšie okno, ostaň pri tom, ktoré zvládaš, a udržiavaj ho.';

  @override
  String get programTempoTitle => 'Stredne ťažké intervaly (30 minút po EMOM)';

  @override
  String get programTempoNote =>
      'Ak nezvládaš dlhšiu prácu alebo kratšie okno, drž predošlý týždeň a udržiavaj.';

  @override
  String get programWindow => 'Okno';

  @override
  String get programWork => 'Práca';

  @override
  String programSprintWork(int seconds) {
    return '$seconds s na maximum';
  }

  @override
  String programTempoWork(int seconds) {
    return '$seconds s na 70–80 %';
  }

  @override
  String get programRest => 'Oddych';

  @override
  String get programCount => 'Počet';

  @override
  String homePlanWeek(int week, int total) {
    return 'Týždeň $week z $total';
  }

  @override
  String homePlanTotal(int done, int total) {
    return '$done z $total tréningov';
  }

  @override
  String homePlanWeekDone(int done, int total) {
    return '$done/$total hotových';
  }

  @override
  String get homePlanWhole => 'Celý plán';

  @override
  String get homePlanThisWeek => 'tento týždeň';

  @override
  String homePlanStarts(String date) {
    return 'Začína $date';
  }

  @override
  String homePlanToday(String date) {
    return 'Dnes, $date';
  }

  @override
  String get homePlanDone => 'Hotové';

  @override
  String get homePlanMissed => 'Vynechané';

  @override
  String get homePlanPartly => 'Čiastočne';

  @override
  String homePlanPartsDone(int done, int total) {
    return '$done z $total';
  }

  @override
  String homePlanParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count častí',
      few: '$count časti',
      one: '1 časť',
    );
    return '$_temp0';
  }

  @override
  String homePlanExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cvikov',
      few: '$count cviky',
      one: '1 cvik',
    );
    return '$_temp0';
  }

  @override
  String get homePlanStartTraining => 'Začať tréning';

  @override
  String get homePlanMove => 'Presunúť na iný deň';

  @override
  String get homePlanMoveHint =>
      'Dva dni si vymenia miesto, len v tomto týždni.';

  @override
  String get homePlanMoveNone =>
      'V tomto týždni už nie je deň, na ktorý sa dá presunúť.';

  @override
  String get homePlanMenu => 'Možnosti plánu';

  @override
  String get homePlanCalendar => 'Zobraziť tréningový kalendár';

  @override
  String get homePlanEditDays => 'Upraviť tréningové dni';

  @override
  String get homePlanEnd => 'Ukončiť plán';

  @override
  String get homePlanEndBody =>
      'Plán zmizne z domovskej obrazovky. Odcvičené tréningy ostanú v histórii.';

  @override
  String get homePlanFinished => 'Plán je dokončený';

  @override
  String homePlanFinishedBody(int done, int total) {
    return 'Máš za sebou $done z $total tréningov. Na záver urob výstupný test a potom si nastav nový plán.';
  }

  @override
  String get homePlanNewPhase => 'Nový formát plánu';

  @override
  String get homePlanChooseDays => 'Vybrať tréningové dni';

  @override
  String get homePlanCreate => 'Vytvor si plán na mieru';

  @override
  String get homePlanCreateBody =>
      'Zadaj výsledky testov a appka ti naplánuje tréningy aj váhy na každý týždeň. Prečo je plán postavený práve takto, vysvetľuje tréningový program.';

  @override
  String get homePlanCreateAction => 'Vytvoriť plán';

  @override
  String get programContinueReading => 'Pokračovať v čítaní';

  @override
  String get programStartReading => 'Začať čítať';

  @override
  String get programGroupQuickStart => 'Rýchly štart';

  @override
  String get programGroupMethod => 'Metodika';

  @override
  String get programGroupChapters => 'Kapitoly';

  @override
  String get programGroupAppendices => 'Prílohy';

  @override
  String get programUnderMinute => 'do 1 min';

  @override
  String get programPartRead => 'Prečítané';

  @override
  String programPartsRead(int done, int total) {
    return 'Prečítané $done z $total';
  }

  @override
  String get programBackToContents => 'Späť na obsah';

  @override
  String get homePlanRead => 'Prečítať tréningový program';

  @override
  String get homeTutorialReplay => 'Ako začať';

  @override
  String get homeTutorialRead => 'Najprv si prečítaj tréningový program';

  @override
  String get homeTutorialCreate => 'Potom si vytvor plán na mieru';

  @override
  String homePlanPartDone(String training) {
    return 'Hotovo: $training';
  }

  @override
  String homePlanNextToday(String training) {
    return 'Ďalej v dnešnom pláne: $training';
  }

  @override
  String get homePlanBackHome => 'Späť na Domov';

  @override
  String get homePlanAllTrainings => 'Všetky tréningy';

  @override
  String get programPhaseTitleStrength => 'Silová fáza';

  @override
  String get programPhaseTitleComplex => 'Komplexná fáza';

  @override
  String get programPhaseTitleFinalMonth => 'Posledný mesiac';

  @override
  String get programPhaseStrengthStart =>
      'Tri silové tréningy týždenne a medzi nimi ľahké kardio.';

  @override
  String get programPhaseComplexStart =>
      'Plán prechádza do ďalšej časti. Týždeň v nej spája silu, EMOM a simuláciu súťaže, preto má iné rozloženie dní.';

  @override
  String get programPhaseFinalMonthStart =>
      'Plán prechádza do poslednej časti. Posledné štyri týždne majú dve simulácie týždenne a žiadny deň voľna, preto je rozloženie dní iné.';

  @override
  String get programDaysTitle => 'Tréningové dni';

  @override
  String get programTutorialReplay => 'Ako upraviť dni';

  @override
  String get programTutorialTurn => 'Otoč koliesko a posunieš celý týždeň';

  @override
  String get programTutorialSwap => 'Potiahni deň na iný a vymenia sa';

  @override
  String get programTutorialRest =>
      'Ťukni na ľahké kardio a zmeníš ho na voľno';

  @override
  String get programTutorialNext => 'Ďalej';

  @override
  String get programTutorialDone => 'Rozumiem';

  @override
  String get programTutorialSkip => 'Preskočiť';

  @override
  String programDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréningov týždenne',
      few: '$count tréningy týždenne',
      one: '1 tréning týždenne',
    );
    return '$_temp0';
  }

  @override
  String get programDaysRotate => 'Koliesko na posun tréningov';

  @override
  String get programDaysReset => 'Obnoviť predvolené';

  @override
  String get programDaysRecovery =>
      'Ťažké tréningy idú po sebe častejšie, než plán odporúča. Ak sa dá, nechaj medzi nimi ľahší deň.';

  @override
  String get programDaysOverview => 'Čo je v týždni';

  @override
  String get programDaysStart => 'Začiatok plánu';

  @override
  String get programDaysEnd => 'Koniec plánu';

  @override
  String get programDaysChangeEnd => 'Zmeniť koniec plánu';

  @override
  String programPeriod(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks týždňov',
      few: '$weeks týždne',
      one: '1 týždeň',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: ' a $days dní',
      few: ' a $days dni',
      one: ' a 1 deň',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get programCompetition => 'Je to deň súťaže';

  @override
  String get programCompetitionHint =>
      'Posledné 4 dni pred ňou: ľahké kardio, sila + šprinty, test na 90 % a mobilita + ľahké kardio.';

  @override
  String get programCompetitionDay => 'Deň súťaže';

  @override
  String get programPartCompetitionTest => 'Test Fitness Challenge';

  @override
  String get programCompetitionTestHint => 'Choď na 90 %, nie na maximum.';

  @override
  String get programPartMobilityCardio => 'Mobilita + Ľahké kardio';

  @override
  String programZoneDetail(int minutes) {
    return '$minutes min v 2. zóne';
  }

  @override
  String get programPlanPreview => 'Prezrieť celý plán';

  @override
  String get programMarkSimulation => 'Simul.';

  @override
  String get programMarkTest => 'Test';

  @override
  String get programMarkCardio => 'Kardio';

  @override
  String get programDaysToday => 'Dnes';

  @override
  String get programMobilityHint => 'Začni ľahkou mobilitou bez únavy.';

  @override
  String get programDaysRecalculated =>
      'Tréningy od tohto dátumu sa prepočítajú na nový koniec, váhy a opakovania preto môžu skočiť. Hotové týždne ostanú.';

  @override
  String get programDaysValidFrom => 'Platí od';

  @override
  String get programDaysChangeStart => 'Zmeniť začiatok plánu';

  @override
  String get programDaysCreate => 'Vytvoriť rozvrh';

  @override
  String get programDaysSave => 'Uložiť rozvrh';

  @override
  String get programDayRest => 'Voľno';

  @override
  String get programPartStrength => 'Sila';

  @override
  String programPartStrengthLetter(String letter) {
    return 'Sila $letter';
  }

  @override
  String get programPartHalfStrength => 'Kratšia sila';

  @override
  String get programPartHalfEmom => 'Kratší EMOM';

  @override
  String get programPartSprint => 'Šprinty';

  @override
  String get programPartTempo => 'Tempo 70–80 %';

  @override
  String get programPartSimulation => 'Simulácia';

  @override
  String get programPartEasySimulation => 'Ľahšia simulácia';

  @override
  String get programPartLightCardio => 'Ľahké kardio';

  @override
  String get programShortTempo => 'Tempo';

  @override
  String get programShortLight => 'Ľahký';

  @override
  String programSpeedFitDetail(String repetitions) {
    return '3 pokusy: $repetitions opakovaní';
  }

  @override
  String programIntervalDetail(int count, int work, String window) {
    return '$count × $work s každé $window';
  }

  @override
  String programSimulationDetail(String work, String rest) {
    return '$work práca / $rest oddych';
  }

  @override
  String get programEasySimulationHint => 'Choď ľahšie, s rezervou.';

  @override
  String get programLightCardioDetail =>
      '30–60 min v 2. zóne a k tomu mobilita alebo rehab';

  @override
  String programSetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií',
      few: '$count série',
      one: '1 séria',
    );
    return '$_temp0';
  }

  @override
  String programAccessory(int sets, String exercises) {
    return 'Doplnkové cviky, $sets × 6–10: $exercises';
  }

  @override
  String get programAccessoryA =>
      'príťahy v ľahu, military press, sed-ľah so záťažou';

  @override
  String get programAccessoryB =>
      'biceps curl, dipy na kruhoch, švih kettlebellom';

  @override
  String get programAccessoryC =>
      'kliky, výpady s jednoručkami, trh kettlebellom';

  @override
  String get programSetNextStep =>
      'V ďalšom kroku si rozložíš tréningy v týždni.';

  @override
  String programActive(String date) {
    return 'Tvoj plán beží od $date. Nájdeš ho na domovskej obrazovke.';
  }

  @override
  String homePlanGoTo(String training) {
    return 'Prejsť na: $training';
  }

  @override
  String get programPartCardioSprints => 'Kardio šprinty';

  @override
  String speedFitAttemptOf(int number, int total) {
    return 'Pokus $number/$total';
  }

  @override
  String get speedFitNoPulse => 'V tomto pokuse sa nezaznamenal tep.';

  @override
  String speedFitFaster(String amount) {
    return 'O $amount rýchlejšie ako predošlý pokus';
  }

  @override
  String speedFitSlower(String amount) {
    return 'O $amount pomalšie ako predošlý pokus';
  }

  @override
  String get speedFitSameTime => 'Rovnaký čas ako predošlý pokus';

  @override
  String speedFitDeleteAttempt(int number, int total) {
    return 'Zmazať pokus $number/$total';
  }

  @override
  String get speedFitDeleteAttemptBody =>
      'Odstrániť z telefónu len tento pokus? Ostatné pokusy ostanú. Na serveri ostane, na zariadení bude označený ako zmazaný.';

  @override
  String get speedFitRecovery => 'Zotavenie';

  @override
  String get speedFitRecoveryHint =>
      'Stoj alebo pomaly kráčaj. Meria sa pokles tepu.';

  @override
  String get speedFitRecoverySkip => 'Preskočiť';

  @override
  String get speedFitStopReps => 'Opakovania na stanovišti';

  @override
  String get speedFitRepsHint =>
      'Porovnávajú sa len pokusy s rovnakým počtom opakovaní.';

  @override
  String get stationRepsHint => 'Napíš platné opakovania z každého stanovišťa.';

  @override
  String get stationRepsTotal => 'Spolu';

  @override
  String get progressLayoutList => 'Zobraziť ako zoznam';

  @override
  String get progressLayoutGrid => 'Zobraziť malé grafy';

  @override
  String get progressStrengthHint => 'Maximum odhadnuté z každej série';

  @override
  String get progressEmomHint => 'Opakovania za celý blok';

  @override
  String get progressGroupSimulation => 'Simulácia a SpeedFIT';

  @override
  String progressSimulationOf(String level) {
    return 'Simulácia: $level';
  }

  @override
  String get progressGroupRecovery => 'Zotavenie za 60 sekúnd';

  @override
  String get progressRecoveryHint => 'O koľko klesne tep. Viac je lepšie.';

  @override
  String progressWeek(int week, int count) {
    return 'Týždeň $week z $count';
  }

  @override
  String progressPlanSummary(int keeping, int compared) {
    return 'Plán zatiaľ spĺňa $keeping z $compared cvikov';
  }

  @override
  String get progressAdviceTitle => 'Rada programu';

  @override
  String progressAdviceReduce(String names) {
    return 'Klesá druhý týždeň: $names. Ak cítiš aj únavu, uber jeden krok.';
  }

  @override
  String progressAdviceHold(String names) {
    return 'Nechaj rovnaké čísla: $names.';
  }

  @override
  String get progressAdviceOthers => 'Ostatné cviky robíš ďalej podľa plánu.';

  @override
  String get progressAdviceGoOn => 'Pokračuj podľa plánu.';

  @override
  String get progressBelow => 'pod plánom';

  @override
  String get progressWithin => 'v pláne';

  @override
  String get progressAbove => 'nad plánom';

  @override
  String get progressEstimatedMax => 'Odhad maxima';

  @override
  String get progressEstimatedMaxHint =>
      'Každá séria sa prepočíta na 1RM: 3 opakovania sú 93 %, 4 sú 90 % a 5 je 87 %.';

  @override
  String get progressStrengthBand =>
      'Minimum sú 3 opakovania v každej sérii s plánovanou váhou, výborne je 5.';

  @override
  String get progressVolume => 'Objem';

  @override
  String get progressEmomBand =>
      'Výborne je plán daného týždňa, minimum je plán spred dvoch týždňov. Kratší EMOM z konca týždňa sa neráta.';

  @override
  String get progressStationPace => 'Opakovania za minútu';

  @override
  String get progressStationPaceHint =>
      'Simulácia sa v programe predlžuje, preto sa porovnávajú opakovania za minútu.';

  @override
  String get progressStationTotal => 'Opakovania spolu';

  @override
  String get progressSessionLength => 'Dĺžka tréningu';

  @override
  String progressRepetitionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opakovaní',
      few: '$count opakovania',
      one: '1 opakovanie',
    );
    return '$_temp0';
  }

  @override
  String get progressRepetitionsUnknown => 'Bez počtu opakovaní';

  @override
  String get progressSpeedFitHint =>
      'Najlepší pokus dňa s rovnakým počtom opakovaní. Nižšie je rýchlejšie.';

  @override
  String get progressDrop => 'Pokles za 60 sekúnd';

  @override
  String get progressDropHint =>
      'Špička každého úseku mínus tep minútu po ňom, priemer za tréning.';

  @override
  String get progressDropEmom => 'Pokles pred minútou';

  @override
  String get progressDropEmomHint =>
      'Špička každej minúty mínus tep tesne pred ďalšou, priemer za tréning.';

  @override
  String get progressActual => 'Tvoj výsledok';

  @override
  String get progressPlanHigh => 'Výborne';

  @override
  String get progressPlanLow => 'Minimum';

  @override
  String get progressPlanRange => 'Plán na týždeň';

  @override
  String get progressTestedMax => 'Maximum zo vstupného testu';

  @override
  String get progressTrainings => 'Tréningy';
}
