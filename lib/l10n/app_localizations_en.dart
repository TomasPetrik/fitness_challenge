// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabTraining => 'Training';

  @override
  String get tabHistory => 'History';

  @override
  String get tabSettings => 'Settings';

  @override
  String get appBarTraining => 'Training';

  @override
  String get appBarHistory => 'History';

  @override
  String get appBarSettings => 'Settings';

  @override
  String get appBarHeartRate => 'Heart rate';

  @override
  String get appBarBleScan => 'Chest straps';

  @override
  String get appBarDetail => 'Detail';

  @override
  String get appBarActiveTraining => 'Active training';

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
  String get vibration => 'Vibration';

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
  String get intervals => 'Intervals';

  @override
  String get standardDetail =>
      'Work and rest in exact rounds. Six exercises at this standard.';

  @override
  String get standardSpec => '6 exercises · 6 rounds · 2:00 / 2:00';

  @override
  String emomDetail(String standard) {
    return 'One exercise every minute, using the six $standard exercises.';
  }

  @override
  String get emomSpec => '6 exercises · 1:00 each';

  @override
  String get sprintProtocol => 'Sprint protocol';

  @override
  String get forTime => 'For time';

  @override
  String get speedFitDetail =>
      'Burpees, pull-ups, and lunges. Ten repetitions each.';

  @override
  String get speedFitSpec => '3 exercises · 10 reps';

  @override
  String get intervalTraining => 'Interval training';

  @override
  String get conditioning => 'Conditioning';

  @override
  String get cardioDetail =>
      'Short hard efforts and brief recoveries to raise conditioning and VO2Max.';

  @override
  String get cardioSpec => '8 rounds · 0:45 / 0:15';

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
  String get allowBluetooth => 'Allow Bluetooth';

  @override
  String get noStrapConnected => 'No strap connected.';

  @override
  String get findStrap => 'Find a strap';

  @override
  String get connected => 'Connected';

  @override
  String sensorLocation(String location) {
    return 'Sensor $location';
  }

  @override
  String averageBpm(String bpm) {
    return 'Average $bpm';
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
  String get disconnect => 'Disconnect';

  @override
  String get strapContact => 'Strap contact detected';

  @override
  String get noStrapContact => 'No strap contact';

  @override
  String energyKj(int energy) {
    return 'Energy $energy kJ';
  }

  @override
  String rrIntervals(String intervals) {
    return 'RR $intervals ms';
  }

  @override
  String get locationOther => 'other';

  @override
  String get locationChest => 'chest';

  @override
  String get locationWrist => 'wrist';

  @override
  String get locationFinger => 'finger';

  @override
  String get locationHand => 'hand';

  @override
  String get locationEar => 'ear lobe';

  @override
  String get locationFoot => 'foot';

  @override
  String get age => 'Age';

  @override
  String restBpm(String bpm) {
    return 'Rest $bpm';
  }

  @override
  String maxHr(String bpm) {
    return 'Max $bpm';
  }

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
  String duration(String time) {
    return 'Duration $time';
  }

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
  String get reset => 'Reset';

  @override
  String get work => 'Work';

  @override
  String get rest => 'Rest';

  @override
  String totalDuration(String time) {
    return 'Total $time';
  }

  @override
  String get difficultyHint => 'Difficulty. A longer interval is harder.';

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
  String get endTimerBody => 'The current timer will stop and reset.';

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
      'Burpees, pull-ups, and lunges. Ten repetitions each. Finish as fast as you can.';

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
  String roundsHint(int rounds) {
    return 'Rounds $rounds, usually 2–6';
  }

  @override
  String get updateAvailable => 'Update available';

  @override
  String get updateAvailableBody =>
      'A newer version of Fitness Challenge is available.';

  @override
  String get later => 'Later';

  @override
  String get update => 'Update';

  @override
  String get updateRequired => 'Update required';

  @override
  String get updateRequiredBody =>
      'Please update Fitness Challenge to keep using the app.';

  @override
  String get updateApp => 'Update Fitness Challenge';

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
      'Write how many repetitions you did in each exercise.';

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
    return 'EMOM $current of $total';
  }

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
  String get noHeartRateYet => 'No heart rate yet';

  @override
  String beatsPerMinute(int bpm) {
    return '$bpm beats per minute';
  }

  @override
  String get unknownStrap => 'Unknown strap';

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
  String historyHighZones(int percent) {
    return '$percent% in Z4 / Z5';
  }
}
