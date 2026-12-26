// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabHome => 'Home';

  @override
  String get tabHistory => 'History';

  @override
  String get tabSettings => 'Settings';

  @override
  String get appBarHome => 'Home';

  @override
  String get appBarHistory => 'History';

  @override
  String get appBarSettings => 'Settings';

  @override
  String get appBarBleScan => 'Chest straps';

  @override
  String get appBarDetail => 'Detail';

  @override
  String get appBarTrainingEnd => 'End of training';

  @override
  String get back => 'Back';

  @override
  String get appearance => 'Appearance';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get change => 'Change';

  @override
  String get timerSection => 'Timer';

  @override
  String get sound => 'Sound';

  @override
  String startCountdown(int seconds) {
    return 'Start countdown $seconds s';
  }

  @override
  String get deviceSection => 'Device';

  @override
  String get environment => 'Environment';

  @override
  String get api => 'API';

  @override
  String get debugApiLogTitle => 'API calls';

  @override
  String get debugApiLogEmpty => 'No REST calls yet.';

  @override
  String get debugApiLogClear => 'Clear history';

  @override
  String get debugApiLogTooltip => 'REST API log';

  @override
  String get debugApiLogUpload => 'Upload to server';

  @override
  String get debugApiLogActionFailed =>
      'Could not reach the server. Try again.';

  @override
  String get debugApiLogRequest => 'Request';

  @override
  String get debugApiLogResponse => 'Response';

  @override
  String get debugApiLogNoBody => '—';

  @override
  String get deviceId => 'Device ID';

  @override
  String get appVersion => 'App version';

  @override
  String get reading => 'Reading…';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get chooseProtocol => 'Choose a training protocol';

  @override
  String get tournamentMode => 'Tournament mode';

  @override
  String get intervals => 'High intensity';

  @override
  String get standardDetail =>
      'A load test of strength, endurance, explosiveness, and aerobic capacity.';

  @override
  String get standardSpec => '6 exercises · 6 rounds · 2:00 / 2:00';

  @override
  String get emomDetail =>
      'One exercise every minute, from one up to six exercises. Builds muscular endurance.';

  @override
  String get emomVolume => 'Volume';

  @override
  String get emomSpec => '1-6 exercises · 1:00 each';

  @override
  String get emomBadge => 'Endurance';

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
  String get sprintProtocol => 'Sprint protocol';

  @override
  String get explosiveness => 'Explosiveness';

  @override
  String get speedFitDetail =>
      'A speed test of three exercises performed back to back.';

  @override
  String get speedFitSpec => '3 exercises · 10 reps';

  @override
  String get intervalTraining => 'Interval training';

  @override
  String get conditioning => 'Conditioning';

  @override
  String get cardioDetail =>
      'Builds sprint speed, threshold stamina, and an aerobic base for recovery in zone 2.';

  @override
  String get cardioSpec => 'SPRINT · 70–80% · zone 2';

  @override
  String get cardioModes => 'Sprint / Tempo / Light';

  @override
  String get lightCardioMode => 'Zone 2';

  @override
  String get lightCardioDetail =>
      'Recovery in heart-rate zone 2. No progress target.';

  @override
  String get lightCardioSpec => '30–60 min · zone 2';

  @override
  String get durationLightCardio => '30-60 min';

  @override
  String get lightCardioIntro =>
      'Go for 30–60 minutes in heart-rate zone 2. This is recovery, with no progress target. Start runs a timer and the heart-rate graph. Stop the training when you finish.';

  @override
  String get lightCardioSessionTitle => 'Light cardio';

  @override
  String get standardGold => 'Gold';

  @override
  String get standardSilver => 'Silver';

  @override
  String get standardBronze => 'Bronze';

  @override
  String get historyLoadFailed => 'History could not be loaded.';

  @override
  String get historyEmpty => 'No saved trainings yet.';

  @override
  String historyStats(String time, String average, String maximum) {
    return '$time · avg $average · max $maximum';
  }

  @override
  String timeValue(String time) {
    return 'Time $time';
  }

  @override
  String averageMax(String average, String maximum) {
    return 'Average $average · max $maximum';
  }

  @override
  String exerciseRepsLine(int index, int reps) {
    return 'Exercise $index: $reps reps';
  }

  @override
  String get trainingOpenFailed => 'This training could not be opened.';

  @override
  String get trainingMissing => 'This training is not in history.';

  @override
  String get delete => 'Delete';

  @override
  String get deleteTraining => 'Delete training';

  @override
  String get deleteTrainingBody =>
      'Remove this training from the phone? It stays on the server, marked as deleted on the device.';

  @override
  String get cancel => 'Cancel';

  @override
  String get export => 'Export';

  @override
  String get exportFailed => 'Export failed.';

  @override
  String get exportAfterRecording => 'Export after the training is recorded';

  @override
  String get bluetoothOffLong =>
      'Bluetooth is off. Turn it on to read a chest strap.';

  @override
  String get bluetoothPermissionBody =>
      'Bluetooth permission is required to find a chest strap.';

  @override
  String get findStrap => 'Find a strap';

  @override
  String get connected => 'Connected';

  @override
  String get age => 'Age';

  @override
  String get scan => 'Scan';

  @override
  String get stop => 'Stop';

  @override
  String get noStrapsFound => 'No heart rate straps found.';

  @override
  String get checkingBluetooth => 'Checking Bluetooth…';

  @override
  String get bluetoothOff => 'Bluetooth is off.';

  @override
  String get bluetoothRequiredTitle => 'Bluetooth is off';

  @override
  String get bluetoothRequiredBody => 'Turn it on to find chest straps.';

  @override
  String get turnOnBluetooth => 'Turn on Bluetooth';

  @override
  String get bluetoothPermissionRequired => 'Bluetooth permission is required.';

  @override
  String get scanning => 'Scanning…';

  @override
  String get connecting => 'Connecting…';

  @override
  String get strapConnected => 'A strap is connected.';

  @override
  String get readyToScan => 'Ready to scan.';

  @override
  String get connect => 'Connect';

  @override
  String get failureBluetoothDisabled => 'Bluetooth is off.';

  @override
  String get failurePermissionDenied => 'Bluetooth permission was denied.';

  @override
  String get failureScan => 'Scanning for a chest strap failed.';

  @override
  String get failureNotFound => 'That chest strap is no longer available.';

  @override
  String get failureTimeout => 'The chest strap did not connect in time.';

  @override
  String get failureConnect => 'The chest strap could not be connected.';

  @override
  String get failureNoService => 'This device does not provide a heart rate.';

  @override
  String get failureNotify =>
      'The chest strap did not start sending heart rate.';

  @override
  String get failureDisconnected => 'The chest strap disconnected.';

  @override
  String get failureUnsupported =>
      'This phone cannot use Bluetooth Low Energy.';

  @override
  String get modeInterval => 'Interval';

  @override
  String get modeCountdown => 'Countdown';

  @override
  String get modeStopwatch => 'Stopwatch';

  @override
  String get pause => 'Pause';

  @override
  String get start => 'Start';

  @override
  String get tapToStart => 'Tap to start';

  @override
  String get reset => 'Reset';

  @override
  String get work => 'Work';

  @override
  String get rest => 'Rest';

  @override
  String get emomSetupTitle => 'Set up EMOM';

  @override
  String get intervalSetupTitle => 'Set up training';

  @override
  String get rounds => 'Rounds';

  @override
  String get emomSetupStandard => 'Standard';

  @override
  String get emomSet => 'Set';

  @override
  String get exercises => 'Exercises';

  @override
  String get emomsEach => 'EMOMs each';

  @override
  String get breakBetweenExercises => 'Break between exercises';

  @override
  String get breakLabel => 'Break';

  @override
  String get endTimerTitle => 'End the timer?';

  @override
  String get endTimerRecordingBody =>
      'The current timer will stop and reset. A recording in progress is saved.';

  @override
  String get endSessionTitle => 'End the session?';

  @override
  String get endSessionDiscardBody =>
      'The session will end and the changes will be discarded.';

  @override
  String get endSession => 'End session';

  @override
  String get speedFitInstructions =>
      'Burpee press, pull-ups, and lunges. Ten repetitions each. Finish as fast as you can.';

  @override
  String get speedFitAbout => 'About SpeedFIT';

  @override
  String get speedFitCourseLead => 'Do these 3 exercises as fast as possible.';

  @override
  String get speedFitCoursePullUps => 'Pull-ups';

  @override
  String get speedFitCourseLunges => 'Lunges';

  @override
  String get speedFitCourseStep1 =>
      'Start with burpee press. Do 10 reps with dumbbells and press overhead to standing each time.';

  @override
  String get speedFitCourseStep2 =>
      'Run 2 m to the pull-up bar. Do 10 pull-ups with your whole body, arms and legs.';

  @override
  String get speedFitCourseStep3 =>
      'Run 15 m to the lunges. Do 10 lunges with the barbell on your back.';

  @override
  String get speedFitCourseStep4 =>
      'Run 2 m back to the phone and press stop. Your time is recorded.';

  @override
  String get speedFitCourseClose => 'Got it';

  @override
  String get shortTrainingSaveTitle => 'Save this training?';

  @override
  String get shortTrainingSaveBody =>
      'This training lasted less than 2 minutes.';

  @override
  String shortTrainingSaveBodySpeedFit(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return 'This training lasted less than $_temp0.';
  }

  @override
  String get shortTrainingSave => 'Save';

  @override
  String get interruptedTrainingTitle => 'Interrupted training';

  @override
  String get interruptedTrainingBody =>
      'The training was saved to history automatically.';

  @override
  String get interruptedTrainingClose => 'Got it';

  @override
  String get trainingFinished => 'Training finished.';

  @override
  String get phaseReady => 'Ready';

  @override
  String get phaseGetReady => 'Get ready';

  @override
  String get phaseRunning => 'Running';

  @override
  String get phaseFinished => 'Finished';

  @override
  String phaseWorkRound(int round, int total) {
    return 'Work, round $round of $total';
  }

  @override
  String phaseRestRound(int round, int total) {
    return 'Rest, round $round of $total';
  }

  @override
  String phaseEmomWork(int exercise, int exerciseCount, int round, int emoms) {
    return 'Exercise $exercise of $exerciseCount, EMOM $round of $emoms';
  }

  @override
  String phaseEmomRest(int exercise) {
    return 'Break after exercise $exercise';
  }

  @override
  String get updateAvailable => 'Update available';

  @override
  String get updateAvailableBody =>
      'A newer version of Petrik Fitness is available.';

  @override
  String get later => 'Later';

  @override
  String get update => 'Update';

  @override
  String get updateRequired => 'Required app update';

  @override
  String get updateRequiredBody =>
      'Please update Petrik Fitness to keep using the app.';

  @override
  String updateVersionStep(String from, String to) {
    return '$from → $to';
  }

  @override
  String get updateApp => 'Update the app';

  @override
  String get updateLinkMissing => 'Update link is missing';

  @override
  String couldNotOpen(String url) {
    return 'Could not open $url';
  }

  @override
  String get repetitions => 'Repetitions';

  @override
  String get repetitionsHint =>
      'Write the repetitions of each minute. The first minute fills the rest until you change one.';

  @override
  String exerciseNumber(int index) {
    return 'Exercise $index';
  }

  @override
  String get saved => 'Saved';

  @override
  String get saveRepetitions => 'Save repetitions';

  @override
  String emomExerciseOf(int current, int total) {
    return 'Exercise $current of $total';
  }

  @override
  String emomRoundOf(int current, int total) {
    return '$current / $total';
  }

  @override
  String roundOf(int current, int total) {
    return 'Round $current of $total';
  }

  @override
  String pauseAfterRound(int round) {
    return 'Pause after round $round';
  }

  @override
  String prepareRound(int round) {
    return 'Get ready for round $round';
  }

  @override
  String get cardioSessionTitle => 'Cardio intervals';

  @override
  String get workIntervalEffort => 'Work interval · maximum effort';

  @override
  String get seriesWork => 'Set · work';

  @override
  String get preparation => 'Preparation';

  @override
  String get restPhase => 'Rest (recovery)';

  @override
  String get continueLabel => 'Continue';

  @override
  String pauseAfterExercise(int exercise) {
    return 'Pause after exercise $exercise';
  }

  @override
  String prepareExercise(int exercise) {
    return 'Get ready for exercise $exercise';
  }

  @override
  String get restPhaseTitle => 'Rest phase';

  @override
  String get roundLabel => 'Round';

  @override
  String liveTelemetry(String name) {
    return '$name · live telemetry';
  }

  @override
  String get connectChestStrap => 'Connect a chest strap';

  @override
  String get currentHeartRate => 'Current heart rate';

  @override
  String get bpm => 'BPM';

  @override
  String get connectStrapHint =>
      'Connect a chest strap to see your heart rate.';

  @override
  String startTarget(int exercise) {
    return 'Target to start exercise $exercise';
  }

  @override
  String startTargetZone(int bpm) {
    return '< $bpm BPM (aerobic base)';
  }

  @override
  String get noStrap => 'No strap';

  @override
  String bpmDelta(String delta) {
    return '$delta bpm';
  }

  @override
  String get zoneAerobic => 'Z3 aerobic';

  @override
  String get coachCue => 'Coach cue';

  @override
  String get coachBreath => 'Deep breath through the nose';

  @override
  String get emomsPerExercise => 'EMOM per exercise';

  @override
  String get durationLabel => 'Duration';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String get historyTime => 'Time';

  @override
  String get historyAvgHeart => 'Avg HR';

  @override
  String get historyMax => 'Max';

  @override
  String get historyLoad => 'Load distribution';

  @override
  String get tabStandards => 'Exercises';

  @override
  String get tabProgram => 'Program';

  @override
  String get appBarStandards => 'Exercises';

  @override
  String get appBarProgram => 'Program';

  @override
  String get stdGoldChinTitle => 'Chin-ups';

  @override
  String get stdGoldChinBody =>
      'Elbows start fully extended in a pronated grip, with no swing. Pull until the chin clears the bar, then return to full extension.';

  @override
  String get stdGoldSquatPullTitle => 'Squat and pull';

  @override
  String get stdGoldSquatPullBody =>
      'Squat and pull the kettlebell to the chest, then return to the start.';

  @override
  String get stdGoldDipsTitle => 'Dips';

  @override
  String get stdGoldDipsBody =>
      'On parallel bars, lower from full elbow extension to a 90° bend with the legs kept forward. Hold for a second, then return to full extension.';

  @override
  String get stdGoldLungeTitle => 'Walking lunges';

  @override
  String get stdGoldLungeBody =>
      'With a barbell on the shoulders, step into lunges until the knee bends to about 90°.';

  @override
  String get stdGoldToesTitle => 'Toes to bar';

  @override
  String get stdGoldToesBody =>
      'From a dead hang with straight arms, lift the legs until the toes touch the bar, then return to full extension.';

  @override
  String get stdGoldBurpeeTitle => 'Burpee press';

  @override
  String get stdGoldBurpeeBody =>
      'Perform a burpee with dumbbells and press them overhead to standing.';

  @override
  String get stdSilverRowTitle => 'Lying pull-ups';

  @override
  String get stdSilverRowBody =>
      'The body stays suspended. Arms are straight at the bottom and the chest touches the bar at the top.';

  @override
  String get stdSilverHexTitle => 'Hex-bar squats';

  @override
  String get stdSilverHexBody =>
      'Squat with a hex bar loaded with two 20 kg plates on each side.';

  @override
  String get stdSilverBenchTitle => 'Bench dips';

  @override
  String get stdSilverBenchBody =>
      'Hands on a bench, elbows straight. Lower until the elbows reach 90°, then press back up.';

  @override
  String get stdSilverLungeTitle => 'Lunges';

  @override
  String get stdSilverLungeBody =>
      'Hold the dumbbells without putting them down and lunge to a 90° knee bend.';

  @override
  String get stdSilverSitTitle => 'Weighted sit-ups';

  @override
  String get stdSilverSitBody =>
      'Hold a 10 kg plate on the chest and sit up until the trunk is upright.';

  @override
  String get stdSilverSnatchTitle => 'Kettlebell snatch';

  @override
  String get stdSilverSnatchBody =>
      'Lift one kettlebell from the ground to full extension overhead.';

  @override
  String get stdBronzeChinTitle => 'Chin-ups';

  @override
  String get stdBronzeChinBody =>
      'Supine grip. Pull until the chest touches the bar. Heels stay on the ground and the body does not swing.';

  @override
  String get stdBronzeSquatTitle => 'Kettlebell squat';

  @override
  String get stdBronzeSquatBody =>
      'Squat until the kettlebell touches the ground, then return to standing.';

  @override
  String get stdBronzePushTitle => 'Push-ups';

  @override
  String get stdBronzePushBody =>
      'Lower with the elbows flared until they reach 90°, keeping a straight body line.';

  @override
  String get stdBronzeLungeTitle => 'Reverse lunges';

  @override
  String get stdBronzeLungeBody =>
      'Hold a dumbbell at the chest. Step back until the rear knee touches the ground at 90°.';

  @override
  String get stdBronzeSitTitle => 'Sit-ups';

  @override
  String get stdBronzeSitBody =>
      'Knees and hips stay at 90°. Sit up and touch the feet with both hands.';

  @override
  String get stdBronzeSwingTitle => 'Kettlebell swing';

  @override
  String get stdBronzeSwingBody =>
      'Swing the kettlebell from between the legs to a full raise overhead.';

  @override
  String get stdStrengthChinDial => 'Weighted\npull-ups';

  @override
  String get stdStrengthDipDial => 'Weighted\ndips';

  @override
  String get stdStrengthDeadliftDial => 'Deadlift';

  @override
  String get stdStrengthSquatDial => 'Barbell\nsquat';

  @override
  String get stdStrengthChinTitle => 'Weighted pull-ups';

  @override
  String get stdStrengthChinBody =>
      'A pronated pull-up with added weight. Start from a full hang and pull until the chin clears the bar.';

  @override
  String get stdStrengthDipTitle => 'Weighted dips';

  @override
  String get stdStrengthDipBody =>
      'A dip with added weight. Lower until the shoulders pass the elbows, then press back to locked arms.';

  @override
  String get stdStrengthDeadliftTitle => 'Deadlift';

  @override
  String get stdStrengthDeadliftBody =>
      'Lift the bar from the floor to a standing lockout with a flat back, then lower it under control.';

  @override
  String get stdStrengthSquatTitle => 'Barbell squat';

  @override
  String get stdStrengthSquatBody =>
      'Squat until the hips pass the knees, then stand back up with the bar on the shoulders.';

  @override
  String get stdSpeedFitPullUpBody =>
      'Do 10 pull-ups with your whole body, arms and legs.';

  @override
  String get stdSpeedFitLungeBody =>
      'Do 10 lunges with the barbell on your back.';

  @override
  String get categoryCompetition => 'Competition simulation';

  @override
  String get categoryStrength => 'Strength preparation';

  @override
  String get categoryEndurance => 'Endurance preparation';

  @override
  String get categorySprint => 'Short sprint (power)';

  @override
  String get categoryConditioning => 'Cardio conditioning';

  @override
  String get strengthTitle => 'Strength';

  @override
  String get strengthBadge => 'Max strength';

  @override
  String get strengthMode => 'Heavy';

  @override
  String get strengthDetail =>
      'Three lifts to build and keep maximum strength: a pull-up, a dip, and a deadlift or squat.';

  @override
  String get strengthSpec => '3 exercises · pull-up, dip, DL / squat';

  @override
  String get strengthInstructions =>
      'Build and keep maximum strength. Pull-up, dip, and a deadlift or squat. Rest as long as the next heavy set needs.';

  @override
  String historyHighZones(int percent) {
    return '$percent% in Z4 / Z5';
  }

  @override
  String get myAccountTitle => 'My account';

  @override
  String get membershipSection => 'Membership & training programs';

  @override
  String get trainingPreferencesSection => 'Training preferences';

  @override
  String get preferencesSection => 'Preferences';

  @override
  String get aboutTheAppSection => 'About the app';

  @override
  String get membershipNoProgramBody =>
      'You do not own a training program yet. Browse the catalog to get started.';

  @override
  String get membershipGuestBody =>
      'Training programs and purchases are tied to your account when you sign in.';

  @override
  String get exploreTrainingPrograms => 'Explore training programs';

  @override
  String get activeProgramAccess => 'Active access';

  @override
  String get deviceIdCopied => 'Device ID copied';

  @override
  String get profileSection => 'Profile';

  @override
  String get onboardingAppBarTitle => 'Profile setup';

  @override
  String get onboardingInfo =>
      'These details are required so the app can show the right values, such as your trainings and your maximum heart rate.';

  @override
  String get onboardingSex => 'Sex';

  @override
  String get onboardingMale => 'Male';

  @override
  String get onboardingFemale => 'Female';

  @override
  String get onboardingLevel => 'Training level';

  @override
  String get onboardingLevelHint =>
      'Choose one or more. Ordered from easier to harder.';

  @override
  String get onboardingEasier => 'Easier';

  @override
  String get onboardingMedium => 'Medium';

  @override
  String get onboardingHarder => 'Harder';

  @override
  String get onboardingMaxHrLabel => 'Maximum heart rate (bpm)';

  @override
  String onboardingAgeRange(int min, int max) {
    return 'Enter an age from $min to $max.';
  }

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSave => 'Save';

  @override
  String get onboardingSaveFailed => 'The profile could not be saved.';

  @override
  String get bleModuleActive => 'BLE module active';

  @override
  String get rescan => 'Scan again';

  @override
  String get removePairing => 'Remove pairing';

  @override
  String get scanRadarTitle => 'Searching for BLE sensors';

  @override
  String get scanRadarBody => 'Scanning for heart-rate straps nearby…';

  @override
  String get scanProtocol => 'Protocol: GATT HR';

  @override
  String get scanLive => 'Live scan';

  @override
  String get lastStrapSection => 'Last used strap (saved device)';

  @override
  String get autoSync => 'Auto-sync';

  @override
  String get strapReady => 'Ready to connect';

  @override
  String get connectSensor => 'Connect sensor';

  @override
  String foundStraps(int count) {
    return 'Found BLE devices ($count)';
  }

  @override
  String get liveSignal => 'Live signal';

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
  String get autoConnectTitle => 'Automatic connection';

  @override
  String get autoConnectBody =>
      'Connect a known strap automatically when the app starts';

  @override
  String get strapInstructionsTitle => 'Strap instructions';

  @override
  String get strapInstructionsBody =>
      'For an accurate reading, wet the strap electrodes and fasten the sensor just below the chest.';

  @override
  String get strapInstructionsSupport =>
      'The app supports standard Bluetooth Low Energy (BLE) sensors with the Heart Rate profile.';

  @override
  String get strapFooterProfile => 'Standard Heart Rate profile';

  @override
  String get savedStrapWaiting => 'Waiting for a signal';

  @override
  String get savedStrapName => 'Saved strap';

  @override
  String get connectedDevices => 'Connected devices';

  @override
  String get addDevice => 'Add a device';

  @override
  String get deviceConnected => 'Connected';

  @override
  String get strengthSetupTitle => 'Set up strength';

  @override
  String get strengthSets => 'Sets';

  @override
  String get strengthSetNow => 'Work';

  @override
  String get strengthDoneSets => 'Done sets';

  @override
  String get strengthReps => '3-5 reps';

  @override
  String get restBetweenSets => 'Rest between sets';

  @override
  String strengthSetOf(int current, int total) {
    return 'Set $current / $total';
  }

  @override
  String pauseAfterSet(int set) {
    return 'Pause after set $set';
  }

  @override
  String prepareSet(int set) {
    return 'Get ready for set $set';
  }

  @override
  String get doneSet => 'Done set';

  @override
  String get skipRest => 'Skip rest';

  @override
  String get strengthCooldown => 'Cooldown';

  @override
  String get strengthWarmupTitle => 'Warm up';

  @override
  String get strengthWarmupIntro =>
      'Before your working sets, warm up with these loads.';

  @override
  String get strengthWarmupRestHint => 'Rest 1–2 minutes between warmup sets.';

  @override
  String strengthWarmupPlannedLoad(String unit) {
    return 'Planned working load ($unit)';
  }

  @override
  String get strengthWarmupPlannedHint =>
      'From your last session or training plan. Change it if today’s load is different.';

  @override
  String strengthWarmupSetEmpty(int reps) {
    return '$reps × bodyweight';
  }

  @override
  String strengthWarmupSetWeighted(int reps, String load) {
    return '$reps × $load';
  }

  @override
  String get strengthWarmupStart => 'Start working sets';

  @override
  String get weightsTitle => 'Weights';

  @override
  String get weightsHint => 'Write the weight and the reps in each set.';

  @override
  String get setRepsMark => 'reps';

  @override
  String get weightUnit => 'kg';

  @override
  String get saveWeights => 'Save weights';

  @override
  String get keyboardDone => 'Done';

  @override
  String exerciseWeightLine(int index, String weight) {
    return 'Lift $index: $weight';
  }

  @override
  String strengthSetArrow(int from, int to) {
    return 'Set $from → $to';
  }

  @override
  String get cardioActivity => 'Activity';

  @override
  String get cardioAirBike => 'Air bike';

  @override
  String get cardioSkiErg => 'SkiErg';

  @override
  String get cardioRowing => 'Rowing';

  @override
  String get cardioRunning => 'Running';

  @override
  String get cardioBike => 'Bike';

  @override
  String get cardioJumpRope => 'Jump rope';

  @override
  String get units => 'Units';

  @override
  String get metric => 'Metric';

  @override
  String get imperial => 'Imperial';

  @override
  String onboardingWeight(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String onboardingWeightRange(int min, int max, String unit) {
    return 'Enter a weight from $min to $max $unit.';
  }

  @override
  String caloriesValue(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get historyCalories => 'Calories';

  @override
  String get chartFullScreen => 'Full screen';

  @override
  String get chartClose => 'Close';

  @override
  String get detailHeartCourse => 'Heart rate';

  @override
  String get detailZones => 'Time in zones';

  @override
  String get detailReps => 'Repetitions';

  @override
  String get historyEditRepetitions => 'Edit repetitions';

  @override
  String get historyEditWeights => 'Edit weights';

  @override
  String get detailOutput => 'Volume';

  @override
  String get detailOutputHint => 'Repetitions in one minute × EMOMs';

  @override
  String get detailStrengthVolumeHint => 'Weight × repetitions';

  @override
  String get detailDuration => 'Duration';

  @override
  String get detailMaxHeart => 'Max HR';

  @override
  String detailZoneRange(int zone, int low, int high) {
    return 'Z$zone ($low–$high)';
  }

  @override
  String get pagesSection => 'Pages';

  @override
  String get paywallPage => 'Paywall';

  @override
  String get paywallTitle => 'Unlock Premium';

  @override
  String get paywallBenefitAds => 'No ads';

  @override
  String get paywallBenefitHistory => 'Full training history';

  @override
  String get paywallBenefitStats =>
      'Charts and statistics of performance improvement';

  @override
  String get paywallBenefitTypes => 'All training types unlocked';

  @override
  String get paywallMonthly => 'Monthly';

  @override
  String get paywallYearly => 'Yearly';

  @override
  String get paywallLifetime => 'Lifetime';

  @override
  String get paywallPerMonth => 'per month';

  @override
  String get paywallPerYear => 'per year';

  @override
  String get paywallOnce => 'one-time';

  @override
  String get paywallOrDivider => '— OR —';

  @override
  String get paywallTopChoice => 'Top choice';

  @override
  String get paywallPlanBeginner => 'Beginner';

  @override
  String get paywallPlanBeginnerDescription =>
      'Before your first clean rep. The program builds your first pull-up and dip.';

  @override
  String get paywallPlanAdvanced => 'Advanced';

  @override
  String get paywallPlanAdvancedDescription =>
      'You already have first reps. The program grows your working sets.';

  @override
  String get paywallPlanPro => 'Pro';

  @override
  String get paywallPlanProDescription =>
      'You can hold a set. Volume, fatigue, and peak performance.';

  @override
  String get paywallSubscriptionMonthly => 'Premium monthly';

  @override
  String get paywallSubscriptionYearly => 'Premium yearly';

  @override
  String get paywallPriceUnavailable => 'Unavailable';

  @override
  String paywallYearlyUpsell(String difference) {
    return 'For $difference more, you get the Beginner program and Premium for life.';
  }

  @override
  String get paywallPriceSuffixOnce => '/ one-time';

  @override
  String get paywallPriceSuffixMonth => '/ month';

  @override
  String get paywallPriceSuffixYear => '/ year';

  @override
  String get paywallContinue => 'Continue';

  @override
  String get paywallSkip => 'Skip';

  @override
  String get paywallClose => 'Close';

  @override
  String get paywallBenefitLibrary =>
      'Training library with your own parameters';

  @override
  String get paywallSectionPlans => 'Training programs';

  @override
  String get paywallSectionUpgrades => 'Upgrades';

  @override
  String get paywallSectionSubscription => 'Subscription';

  @override
  String get paywallWebPurchaseTitle => 'Already purchased on the web?';

  @override
  String get paywallRestorePurchases => 'Restore purchases';

  @override
  String get paywallRestorePurchasesHint =>
      'Restores App Store and Google Play purchases once in-app billing is connected.';

  @override
  String get paywallPurchaseSoon => 'In-app purchase is coming soon.';

  @override
  String get paywallSelectProduct => 'Choose a program or subscription first.';

  @override
  String get paywallStoreUnavailable =>
      'In-app billing is not available on this device.';

  @override
  String get paywallPurchaseSuccess =>
      'Purchase verified. Premium is unlocked.';

  @override
  String get paywallPurchaseFailed => 'Purchase could not be completed.';

  @override
  String get paywallPurchaseTimeout =>
      'Purchase timed out. Try again or restore purchases.';

  @override
  String get paywallRestoreSuccess => 'Purchases restored.';

  @override
  String get paywallActivateAccess => 'Activate access';

  @override
  String get paywallActivateAccessSubtitle =>
      'Already paid on fitness.petrixon.com or in Google Play? Sign in with your email, then we load web purchases and restore in-app billing.';

  @override
  String get paywallActivateSuccess => 'Access activated. Premium is unlocked.';

  @override
  String get paywallActivateNothingFound =>
      'No purchase found for this account. Use the email you paid with on the web, or the Google account on this phone for Play purchases.';

  @override
  String get paywallActivateStoreError =>
      'Could not verify in-app purchases. Try again.';

  @override
  String get paywallActivateWebOnlyHint =>
      'Sign in with the email you used on fitness.petrixon.com. In-app restore needs Google Play on Android.';

  @override
  String get paywallPurchaseLinkedElsewhere =>
      'This Google Play purchase is already linked to another Petrik Fitness account. Sign in with that email or contact support.';

  @override
  String get paywallSubscriptionLegal =>
      'Subscriptions renew automatically. Cancel anytime in your App Store or Google Play account settings.';

  @override
  String get paywallCatalogRetry => 'Could not load offers. Tap to retry.';

  @override
  String get accountSection => 'Account';

  @override
  String get continueWithEmail => 'Continue with email';

  @override
  String get continueWithoutAccount => 'Continue without an account';

  @override
  String get welcomeTitle => 'Petrik Fitness';

  @override
  String get welcomeBody => 'LET’S BE FITTER, FASTER, STRONGER';

  @override
  String get guestDataWarning =>
      'Without an account, trainings stay on this phone. Uninstalling the app or losing the phone can erase them. You can sign in later and sync.';

  @override
  String get emailContinueBody =>
      'Enter your email. We will send a six-digit code.';

  @override
  String get guestUsingTitle => 'This phone has no account';

  @override
  String get guestUsingBody =>
      'Trainings and settings on this phone are not backed up. Sign in when you want them on your other phones.';

  @override
  String get signInToSync => 'Sign in and sync';

  @override
  String get syncSection => 'Sync';

  @override
  String get syncSynced => 'Synced';

  @override
  String get syncPending => 'Waiting to sync';

  @override
  String get syncFailed =>
      'Sync did not finish. This phone still has its copy.';

  @override
  String get syncLocal => 'Only on this phone';

  @override
  String get foundProfileTitle => 'We found an existing profile';

  @override
  String get foundProfileBody =>
      'This account already has personal settings. Which ones do you want to use?';

  @override
  String get profileChoiceNote =>
      'This choice does not change your training history.';

  @override
  String get useAccountSettings => 'Use the account settings';

  @override
  String get usePhoneSettings => 'Use the settings on this phone';

  @override
  String get noProfileYet => 'No profile yet';

  @override
  String get historyChoiceTitle =>
      'What should happen to your training history?';

  @override
  String get useAccountHistory => 'Use the history from my account';

  @override
  String get usePhoneHistory => 'Use the history from this phone';

  @override
  String get mergeHistory => 'Merge both histories';

  @override
  String get mergeRecommended => 'Recommended';

  @override
  String get historyReplaceWarning =>
      'This replaces the history currently used on the account. The account copy stays backed up and can be restored.';

  @override
  String get historyAccountBody =>
      'The account history stays. Trainings that exist only on this phone stay on the phone and are not uploaded.';

  @override
  String get historyPhoneBody =>
      'The phone history becomes the one on the account.';

  @override
  String get historyMergeBody =>
      'Every training is kept, including results, dates and records. A workout that is already on both sides is stored once.';

  @override
  String get confirmHistory => 'Replace account history';

  @override
  String historySessions(int count) {
    return '$count trainings';
  }

  @override
  String historyRange(String summary, String from, String to) {
    return '$summary, $from – $to';
  }

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete this account?';

  @override
  String get deleteAccountBody =>
      'This phone is signed out. You lose the training history, the onboarding (age, sex, weight, resting heart rate and standards) and the training settings saved with the account.';

  @override
  String get deleteAccountPurchase =>
      'The purchased training program stays. You can sign in with the same email at any time and turn the app back to Premium.';

  @override
  String get deleteAccountConfirm => 'Delete account';

  @override
  String get couldNotSyncTitle => 'Could not sync';

  @override
  String get couldNotSyncBody =>
      'This phone still has its trainings and settings. Try again when you are online.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get signIn => 'Sign in';

  @override
  String get signingInProgress => 'Signing in and syncing your data…';

  @override
  String get createAccount => 'Create account';

  @override
  String get alreadyPurchased => 'I already purchased a training program';

  @override
  String get unlockPurchase => 'I already have a training program';

  @override
  String get unlockPurchaseBody =>
      'Already own a purchased training program? Verify the email you paid with and Premium unlocks.';

  @override
  String get email => 'Email';

  @override
  String get verificationCode => 'Verification code';

  @override
  String get pasteCode => 'Paste code';

  @override
  String get resendCode => 'Send a new code';

  @override
  String resendIn(int seconds) {
    return 'New code in $seconds s';
  }

  @override
  String get wrongCode => 'That email, password, or code was not accepted.';

  @override
  String get expiredCode => 'That code has expired.';

  @override
  String get tooManyAttempts => 'Too many attempts. Request a new code.';

  @override
  String get rateLimited => 'Too many requests. Wait a moment.';

  @override
  String get linkConflict => 'This email is already linked to another account.';

  @override
  String get authUnavailable => 'Sign-in is not available right now.';

  @override
  String get invalidAuth =>
      'Check the email and use a password of at least 10 characters.';

  @override
  String get premiumOn => 'Premium is on';

  @override
  String get premiumOff => 'Premium is off';

  @override
  String get premiumUnlockedTitle => 'Premium is unlocked';

  @override
  String get premiumUnlockedBody =>
      'This email includes Premium. The full app is open.';

  @override
  String get premiumMissingTitle => 'No Premium on this email';

  @override
  String get premiumMissingBody =>
      'This email has no purchase that unlocks Premium. The account stays signed in.';

  @override
  String get premiumTryAnotherEmail => 'Use a different email';

  @override
  String get premiumBuy => 'Buy Premium';

  @override
  String get noPrograms => 'No purchased training programs yet';

  @override
  String get myPrograms => 'My training programs';

  @override
  String get purchasedPlans => 'Your programs';

  @override
  String get choosePlan => 'Choose program';

  @override
  String get myPlansActivate => 'Activate';

  @override
  String get myPlansActive => 'Active';

  @override
  String get myPlansGetPlan => 'Get program';

  @override
  String get myPlansOpenPlan => 'Open program';

  @override
  String get myPlansBrowseHint => 'Browse programs you own or can buy';

  @override
  String get myPlansActivated => 'This program is now active.';

  @override
  String get downloadFailed => 'This training program could not be loaded.';

  @override
  String get sessions => 'Sessions';

  @override
  String get thisPhone => 'This phone';

  @override
  String get revokeSession => 'Sign out';

  @override
  String get signOutEverywhere => 'Sign out everywhere';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutUnsavedTitle => 'Changes are not on your account';

  @override
  String get signOutUnsavedBody =>
      'Your training plan or its values could not be sent. Check your internet connection. If you sign out now, these changes will be lost.';

  @override
  String get legalSection => 'Legal';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get tabProgression => 'Progress';

  @override
  String get appBarProgression => 'Progress';

  @override
  String get progressionEmpty =>
      'Start a training. Progress data starts to show after you finish at least two trainings.';

  @override
  String progressionStrengthHint(String unit) {
    return '$unit × repetitions';
  }

  @override
  String get progressionRepetitions => 'Repetitions';

  @override
  String get progressionTime => 'Time';

  @override
  String get performancePrevious => 'Previous training';

  @override
  String get performanceCurrent => 'This training';

  @override
  String get progressionPerformance => 'Performance';

  @override
  String get progressionPerformanceHint =>
      'Peak heart rate and the drop in the next 60 seconds. In EMOM until the next minute.';

  @override
  String get progressionPeak => 'Peak';

  @override
  String get progressionDrop => 'Drop';

  @override
  String get chartExercise => 'Exercise';

  @override
  String get chartDifference => 'Difference';

  @override
  String get chartOfMaximum => 'Of maximum';

  @override
  String get chartZone => 'Zone';

  @override
  String get cardioSetupTitle => 'Set up cardio';

  @override
  String get cardioSetupType => 'Type';

  @override
  String get cardioSprint => 'Sprint';

  @override
  String get cardioSteady => 'Tempo';

  @override
  String get cardioZoneTab => 'Zone 2';

  @override
  String get cardioWindow => 'Window';

  @override
  String get cardioEvery => 'Every';

  @override
  String get cardioZoneDuration => 'Duration';

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String cardioSprintSummary(String rest, int rounds) {
    return '10 s sprint · $rest rest · $rounds rounds';
  }

  @override
  String cardioSteadySummary(String rest, int rounds) {
    return '$rest rest · $rounds rounds';
  }

  @override
  String get cardioEasyPace => 'Easy pace';

  @override
  String cardioEasyMark(String time) {
    return '$time easy';
  }

  @override
  String get cardioSprintMark => '10 s\nsprint';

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
      'Start easy. The 5-10 s sprint comes at the end of the window. The window runs from 3:00 down to 1:00. You choose how many laps.';

  @override
  String get cardioSteadyHint =>
      'Start easy. 15–30 s at 70–80% comes at the end of each window, every 1:30 to 3:00. About 30 min.';

  @override
  String get cardioZoneHint =>
      '30–60 min in heart-rate zone 2. Recovery, with no progress target.';

  @override
  String get cardioSprintSession => 'Sprint intervals';

  @override
  String get cardioSteadySession => 'Tempo 70–80%';

  @override
  String get progressionHeart => 'Heart rate';

  @override
  String get progressionMeanPeak => 'Average peak BPM';

  @override
  String get progressionAfterMinute => 'After 1 min';

  @override
  String get progressionBeforeMinute => 'Before the minute';

  @override
  String get personalizedPlanTitle => 'Personalized Plan';

  @override
  String get personalizedPlanIntro =>
      'Enter your test results and the tables below are recalculated at once. The numbers in the fields are an example.';

  @override
  String get programSetPlan => 'Set the plan';

  @override
  String get programSetConfirm => 'Confirm';

  @override
  String get programSetEndsPrevious =>
      'Your previous plan will be ended. The trainings you have done stay in your history.';

  @override
  String get programSetStrengthOnly =>
      'The plan starts with the strength phase: only strength is set, the other trainings stay as they are.';

  @override
  String get programSetOverwrites =>
      'The plan starts from week 1 and replaces the current setups of the trainings.';

  @override
  String get programLength => 'Preparation (months)';

  @override
  String get programLengthLong => '4+';

  @override
  String get programTotalMonths => 'Months in total';

  @override
  String get programDiscipline => 'Discipline';

  @override
  String get programMaxStrength => 'Maximum strength';

  @override
  String get programMaxMode => 'I enter maximums as';

  @override
  String get programMaxModeOneRepMax => '1RM (estimate)';

  @override
  String get programMaxModeTest => '3–5RM test';

  @override
  String get programLiftPullUp => 'Pull-ups, added (kg)';

  @override
  String get programLiftDip => 'Dips, added (kg)';

  @override
  String get programLiftDeadlift => 'Deadlift (kg)';

  @override
  String get programLiftSquat => 'Squat (kg)';

  @override
  String get programTestRepetitions => 'Repetitions';

  @override
  String programEstimatedOneRepMax(String weight) {
    return '1RM ≈ $weight kg';
  }

  @override
  String get programEnduranceTests => 'Strength endurance tests (repetitions)';

  @override
  String get programEnduranceTestsNote =>
      'The test result gives your EMOM start, repetitions a minute. You can change it with the pencil. If you cannot hold it for 5 minutes in the check EMOM, lower it.';

  @override
  String get programTestOneSet => 'Max in one set';

  @override
  String get programTestOneSetMinute => 'Max in one set, up to 1 min';

  @override
  String get programTestOneMinute => 'Max in 1 minute';

  @override
  String get programEmomStart => 'EMOM start';

  @override
  String get programStartRestore => 'Back to the calculated count';

  @override
  String get programStartEdit => 'Change the calculated count';

  @override
  String programEmomFormulaCapped(int test, int divisor, int maximum) {
    return '$test ÷ $divisor, max. $maximum';
  }

  @override
  String get programByFeelHint => 'Silver and Bronze go by performance.';

  @override
  String programFieldRange(int min, int max) {
    return '$min–$max';
  }

  @override
  String programPhaseNote(int total, int strength) {
    String _temp0 = intl.Intl.pluralLogic(
      strength,
      locale: localeName,
      other: '$strength weeks',
      one: '1 week',
    );
    return 'With $total weeks, the preparation starts with a strength phase and light cardio: $_temp0. Then 12 weeks of the complex plan follow. The strength table covers the whole preparation, the other tables the last 12 weeks.';
  }

  @override
  String get programTablesNote =>
      'The tables are a guide. When you cannot raise the load in a week, keep it from that week on, or go back to the previous level and hold it. While maintaining, keep the intensity even with fewer sets or repetitions.';

  @override
  String get programWeek => 'Week';

  @override
  String get programPhase => 'Phase';

  @override
  String get programPhaseStrength => 'Strength';

  @override
  String get programPhaseComplex => 'Complex';

  @override
  String get programStrengthTitle => 'Strength training';

  @override
  String get programStrengthPullUp => 'Pull-ups (added)';

  @override
  String get programStrengthDip => 'Dips (added)';

  @override
  String get programStrengthDeadlift => 'Deadlift';

  @override
  String get programStrengthSquat => 'Squat';

  @override
  String get programSets => 'Sets × repetitions';

  @override
  String get programSetsRegular => '3–5 × 3–5';

  @override
  String get programSetsDeload => '2 × 3–5 (deload)';

  @override
  String programKg(String weight) {
    return '$weight kg';
  }

  @override
  String get programStrengthNote =>
      'Rest 3 minutes between sets. Add weight only when all sets are technically clean, otherwise stay at the same weight. The goal is about 90% of 1RM and the weight does not go above it.';

  @override
  String get programEmomTitle => 'EMOM';

  @override
  String get programEmomTargets => 'Repetitions a minute';

  @override
  String programEmomTarget(String exercise, int repetitions) {
    return '$exercise: $repetitions';
  }

  @override
  String programEmomTargetByFeel(String exercise) {
    return '$exercise: by performance';
  }

  @override
  String get programEmomBlock => 'Block per exercise';

  @override
  String get programEmomTotal => 'Total';

  @override
  String programMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get programEmomChange => 'What changed';

  @override
  String get programEmomStartWeek => 'Start';

  @override
  String get programEmomLongerBlock => 'Block 1 min longer, same repetitions';

  @override
  String get programEmomMoreRepetitions => 'More repetitions, same block';

  @override
  String programEmomAddedExercise(String change) {
    return '$change; one more exercise';
  }

  @override
  String get programEmomNote =>
      'EMOM uses the same exercises as the simulation every week. Go to your maximum in the last minute of each block. Only one thing grows in a week: the block or the repetitions. When you cannot raise something, keep the numbers of the previous week.';

  @override
  String get programExercise => 'Exercise';

  @override
  String get programLoad => 'Load';

  @override
  String get programLastMinute => 'Last minute of the block';

  @override
  String get programLoadBodyWeight => 'own body weight';

  @override
  String programLoadPlate(int weight) {
    return '$weight kg plate';
  }

  @override
  String programLoadKettlebell(int weight) {
    return '$weight kg kettlebell';
  }

  @override
  String programLoadBarbell(int weight) {
    return '$weight kg barbell';
  }

  @override
  String get programLoadLevelRules => 'by the level rules';

  @override
  String get programLastMinuteMaximum => 'maximum';

  @override
  String get programLastMinuteDip => 'add 5–10 or more';

  @override
  String get programLastMinuteLegRaise => 'add 5–10';

  @override
  String get programLastMinuteSquat => '30 seconds at maximum';

  @override
  String get programLastMinuteLunge => 'add 4–6';

  @override
  String get programSimulationTitle => 'Simulation';

  @override
  String get programExerciseCount => 'Exercises';

  @override
  String get programExercises => 'Order';

  @override
  String get programWorkAndRest => 'Work and rest';

  @override
  String get programSimulationNote =>
      'When you cannot manage the next step in time or exercises, repeat the previous week and keep it.';

  @override
  String get programSimulationLevelNote =>
      'Silver and Bronze use different exercises and weights than Gold. The exact conditions are in the official IFBB rules (appendix B).';

  @override
  String get programSpeedFitTitle => 'SpeedFIT';

  @override
  String programSpeedFitAttempt(int number) {
    return 'Attempt $number';
  }

  @override
  String programSpeedFitAttemptRepetitions(int number, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetitions',
      one: '1 repetition',
    );
    return 'Attempt $number: $_temp0';
  }

  @override
  String get programSpeedFitNote =>
      'Three attempts with 3–5 minutes of rest. The number is the repetitions at each of the three stops (burpees, pull-ups, lunges). When you cannot manage more, keep the number of the previous week.';

  @override
  String get programSprintTitle =>
      'Sprint intervals (15 minutes after strength)';

  @override
  String get programSprintNote =>
      'When you cannot manage a shorter window, stay at the one you can and keep it.';

  @override
  String get programTempoTitle => 'Medium intervals (30 minutes after EMOM)';

  @override
  String get programTempoNote =>
      'When you cannot manage longer work or a shorter window, keep the previous week.';

  @override
  String get programWindow => 'Window';

  @override
  String get programWork => 'Work';

  @override
  String programSprintWork(int seconds) {
    return '$seconds s at maximum';
  }

  @override
  String programTempoWork(int seconds) {
    return '$seconds s at 70–80%';
  }

  @override
  String get programRest => 'Rest';

  @override
  String get programCount => 'Count';

  @override
  String homePlanWeek(int week, int total) {
    return 'Week $week of $total';
  }

  @override
  String homePlanTotal(int done, int total) {
    return '$done of $total trainings';
  }

  @override
  String homePlanWeekDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get homePlanWhole => 'Whole plan';

  @override
  String get homePlanThisWeek => 'this week';

  @override
  String homePlanStarts(String date) {
    return 'Starts $date';
  }

  @override
  String homePlanToday(String date) {
    return 'Today, $date';
  }

  @override
  String get homePlanDone => 'Done';

  @override
  String get homePlanMissed => 'Missed';

  @override
  String get homePlanPartly => 'Partly done';

  @override
  String homePlanPartsDone(int done, int total) {
    return '$done of $total';
  }

  @override
  String homePlanParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String homePlanExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get homePlanStartTraining => 'Start training';

  @override
  String get homePlanMove => 'Move to another day';

  @override
  String get homePlanMoveHint =>
      'The two days change places, in this week only.';

  @override
  String get homePlanMoveNone => 'There is no free day left in this week.';

  @override
  String get homePlanMenu => 'Plan options';

  @override
  String get homePlanCalendar => 'Show training calendar';

  @override
  String get homePlanEditDays => 'Change training days';

  @override
  String get homePlanEnd => 'End the plan';

  @override
  String get homePlanEndBody =>
      'The plan disappears from Home. The trainings you have done stay in your history.';

  @override
  String get homePlanFinished => 'Plan finished';

  @override
  String homePlanFinishedBody(int done, int total) {
    return 'You did $done of $total trainings. Finish with the final test, then set a new plan.';
  }

  @override
  String get homePlanNewPhase => 'New format of the plan';

  @override
  String get homePlanChooseDays => 'Choose training days';

  @override
  String get homePlanCreate => 'Create your personalized plan';

  @override
  String get homePlanCreateBody =>
      'Enter your test results and the app plans your trainings and weights week by week. The training program explains why the plan is built this way.';

  @override
  String get homePlanCreateAction => 'Create plan';

  @override
  String get programContinueReading => 'Continue reading';

  @override
  String get programStartReading => 'Start reading';

  @override
  String get programGroupQuickStart => 'Quick start';

  @override
  String get programGroupMethod => 'Methodology';

  @override
  String get programGroupChapters => 'Chapters';

  @override
  String get programGroupAppendices => 'Appendices';

  @override
  String get programUnderMinute => 'under 1 min';

  @override
  String get programPartRead => 'Read';

  @override
  String programPartsRead(int done, int total) {
    return 'Read $done of $total';
  }

  @override
  String get programBackToContents => 'Back to contents';

  @override
  String get homePlanRead => 'Read the training program';

  @override
  String get homeTutorialReplay => 'How to start';

  @override
  String get homeTutorialRead => 'First read the training program';

  @override
  String get homeTutorialCreate => 'Then create your personalized plan';

  @override
  String homePlanPartDone(String training) {
    return 'Done: $training';
  }

  @override
  String homePlanNextToday(String training) {
    return 'Next in today\'s plan: $training';
  }

  @override
  String get homePlanBackHome => 'Back to Home';

  @override
  String get homePlanAllTrainings => 'All trainings';

  @override
  String get programPhaseTitleStrength => 'Strength phase';

  @override
  String get programPhaseTitleComplex => 'Complex phase';

  @override
  String get programPhaseTitleFinalMonth => 'Final month';

  @override
  String get programPhaseStrengthStart =>
      'Three strength trainings a week with light cardio between them.';

  @override
  String get programPhaseComplexStart =>
      'The plan moves to its next part. Its week joins strength, EMOM, and a competition simulation, so the days are placed differently.';

  @override
  String get programPhaseFinalMonthStart =>
      'The plan moves to its last part. The last four weeks have two simulations a week and no day off, so the days are placed differently.';

  @override
  String get programDaysTitle => 'Training days';

  @override
  String get programTutorialReplay => 'How to edit the days';

  @override
  String get programTutorialTurn => 'Turn the wheel to move the whole week';

  @override
  String get programTutorialSwap => 'Drag a day onto another to swap them';

  @override
  String get programTutorialRest =>
      'Tap light cardio to change it to a day off';

  @override
  String get programTutorialNext => 'Next';

  @override
  String get programTutorialDone => 'Got it';

  @override
  String get programTutorialSkip => 'Skip';

  @override
  String programDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainings a week',
      one: '1 training a week',
    );
    return '$_temp0';
  }

  @override
  String get programDaysRotate => 'Wheel that moves the trainings';

  @override
  String get programDaysReset => 'Reset to default';

  @override
  String get programDaysRecovery =>
      'More hard days follow each other than the plan recommends. Leave a lighter day between them if you can.';

  @override
  String get programDaysOverview => 'What is in the week';

  @override
  String get programDaysStart => 'Start of the plan';

  @override
  String get programDaysEnd => 'End of the plan';

  @override
  String get programDaysChangeEnd => 'Change the end date';

  @override
  String programPeriod(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '1 week',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: ' and $days days',
      one: ' and 1 day',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get programCompetition => 'It is a competition day';

  @override
  String get programCompetitionHint =>
      'The last 4 days before it: light cardio, strength + sprints, a test at 90%, and mobility + light cardio.';

  @override
  String get programCompetitionDay => 'Competition day';

  @override
  String get programPartCompetitionTest => 'Fitness Challenge test';

  @override
  String get programCompetitionTestHint => 'Go at 90%, not all out.';

  @override
  String get programPartMobilityCardio => 'Mobility + Light cardio';

  @override
  String programZoneDetail(int minutes) {
    return '$minutes min in zone 2';
  }

  @override
  String get programPlanPreview => 'View the whole plan';

  @override
  String get programMarkSimulation => 'Sim.';

  @override
  String get programMarkTest => 'Test';

  @override
  String get programMarkCardio => 'Cardio';

  @override
  String get programDaysToday => 'Today';

  @override
  String get programMobilityHint =>
      'Start with light mobility, without fatigue.';

  @override
  String get programDaysRecalculated =>
      'Trainings from this date on are recalculated for the new end, so loads and repetitions can jump. Finished weeks stay.';

  @override
  String get programDaysValidFrom => 'Valid from';

  @override
  String get programDaysChangeStart => 'Change the start date';

  @override
  String get programDaysCreate => 'Create schedule';

  @override
  String get programDaysSave => 'Save schedule';

  @override
  String get programDayRest => 'Day off';

  @override
  String get programPartStrength => 'Strength';

  @override
  String programPartStrengthLetter(String letter) {
    return 'Strength $letter';
  }

  @override
  String get programPartHalfStrength => 'Shorter strength';

  @override
  String get programPartHalfEmom => 'Shorter EMOM';

  @override
  String get programPartSprint => 'Sprints';

  @override
  String get programPartTempo => 'Tempo 70–80%';

  @override
  String get programPartSimulation => 'Simulation';

  @override
  String get programPartEasySimulation => 'Easier simulation';

  @override
  String get programPartLightCardio => 'Light cardio';

  @override
  String get programShortTempo => 'Tempo';

  @override
  String get programShortLight => 'Light';

  @override
  String programSpeedFitDetail(String repetitions) {
    return '3 attempts: $repetitions repetitions';
  }

  @override
  String programIntervalDetail(int count, int work, String window) {
    return '$count × $work s every $window';
  }

  @override
  String programSimulationDetail(String work, String rest) {
    return '$work work / $rest rest';
  }

  @override
  String get programEasySimulationHint => 'Go easier, with a reserve.';

  @override
  String get programLightCardioDetail =>
      '30–60 min in zone 2, plus mobility or rehab';

  @override
  String programSetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String programAccessory(int sets, String exercises) {
    return 'Accessory exercises, $sets × 6–10: $exercises';
  }

  @override
  String get programAccessoryA =>
      'lying pull-ups, military press, weighted sit-ups';

  @override
  String get programAccessoryB => 'biceps curl, ring dips, kettlebell swing';

  @override
  String get programAccessoryC =>
      'push-ups, dumbbell lunges, kettlebell snatch';

  @override
  String get programSetNextStep =>
      'In the next step you place the trainings in your week.';

  @override
  String programActive(String date) {
    return 'Your plan runs from $date. You will find it on Home.';
  }

  @override
  String homePlanGoTo(String training) {
    return 'Go to: $training';
  }

  @override
  String get programPartCardioSprints => 'Cardio sprints';

  @override
  String speedFitAttemptOf(int number, int total) {
    return 'Attempt $number/$total';
  }

  @override
  String get speedFitNoPulse => 'No heart rate was recorded in this attempt.';

  @override
  String speedFitFaster(String amount) {
    return '$amount faster than the previous attempt';
  }

  @override
  String speedFitSlower(String amount) {
    return '$amount slower than the previous attempt';
  }

  @override
  String get speedFitSameTime => 'Same time as the previous attempt';

  @override
  String speedFitDeleteAttempt(int number, int total) {
    return 'Delete attempt $number/$total';
  }

  @override
  String get speedFitDeleteAttemptBody =>
      'Remove only this attempt from the phone? The other attempts stay. It stays on the server, marked as deleted on the device.';

  @override
  String get speedFitRecovery => 'Recovery';

  @override
  String get speedFitRecoveryHint =>
      'Stand or walk slowly. The drop of your heart rate is being measured.';

  @override
  String get speedFitRecoverySkip => 'Skip';

  @override
  String get speedFitStopReps => 'Repetitions at each stop';

  @override
  String get speedFitRepsHint =>
      'Only attempts with the same number of repetitions are compared.';

  @override
  String get stationRepsHint => 'Write the valid repetitions of each station.';

  @override
  String get stationRepsTotal => 'Total';

  @override
  String get progressLayoutList => 'Show as a list';

  @override
  String get progressLayoutGrid => 'Show small charts';

  @override
  String get progressStrengthHint => 'Maximum estimated from every set';

  @override
  String get progressEmomHint => 'Repetitions of the whole block';

  @override
  String get progressGroupSimulation => 'Simulation and SpeedFIT';

  @override
  String progressSimulationOf(String level) {
    return '$level simulation';
  }

  @override
  String get progressGroupRecovery => 'Recovery in 60 seconds';

  @override
  String get progressRecoveryHint =>
      'How far the heart rate falls. More is better.';

  @override
  String progressWeek(int week, int count) {
    return 'Week $week of $count';
  }

  @override
  String progressPlanSummary(int keeping, int compared) {
    return '$keeping of $compared exercises keep up with the plan';
  }

  @override
  String get progressAdviceTitle => 'Program advice';

  @override
  String progressAdviceReduce(String names) {
    return 'Down for the second week: $names. If you also feel tired, go one step easier.';
  }

  @override
  String progressAdviceHold(String names) {
    return 'Keep the same numbers: $names.';
  }

  @override
  String get progressAdviceOthers =>
      'Go on with the plan in the other exercises.';

  @override
  String get progressAdviceGoOn => 'Go on with the plan.';

  @override
  String get progressBelow => 'below plan';

  @override
  String get progressWithin => 'on plan';

  @override
  String get progressAbove => 'above plan';

  @override
  String get progressEstimatedMax => 'Estimated maximum';

  @override
  String get progressEstimatedMaxHint =>
      'Every set becomes a one-rep maximum: 3 repetitions are 93 %, 4 are 90 % and 5 are 87 %.';

  @override
  String get progressStrengthBand =>
      'Minimum is 3 repetitions in every set with the planned weight, excellent is 5.';

  @override
  String get progressVolume => 'Volume';

  @override
  String get progressEmomBand =>
      'Excellent is the plan of the week, minimum is the plan two weeks earlier. The shorter EMOM later in the week is not counted.';

  @override
  String get progressStationPace => 'Reps per minute';

  @override
  String get progressStationPaceHint =>
      'The program makes the simulation longer, so repetitions per minute are compared.';

  @override
  String get progressStationTotal => 'Total repetitions';

  @override
  String get progressSessionLength => 'Length of the training';

  @override
  String progressRepetitionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetitions',
      one: '1 repetition',
    );
    return '$_temp0';
  }

  @override
  String get progressRepetitionsUnknown => 'Without repetitions';

  @override
  String get progressSpeedFitHint =>
      'Best attempt of the day with the same repetitions. Lower is faster.';

  @override
  String get progressDrop => 'Drop in 60 seconds';

  @override
  String get progressDropHint =>
      'Peak of each effort minus the heart rate one minute after it, averaged over the training.';

  @override
  String get progressDropEmom => 'Drop before minute';

  @override
  String get progressDropEmomHint =>
      'Peak of each minute minus the heart rate right before the next one, averaged over the training.';

  @override
  String get progressActual => 'Your result';

  @override
  String get progressPlanHigh => 'Excellent';

  @override
  String get progressPlanLow => 'Minimum';

  @override
  String get progressPlanRange => 'Plan for the week';

  @override
  String get progressTestedMax => 'Maximum from the first test';

  @override
  String get progressTrainings => 'Trainings';
}
