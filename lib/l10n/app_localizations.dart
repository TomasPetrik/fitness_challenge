import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ru'),
    Locale('sk'),
  ];

  /// No description provided for @tabTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get tabTraining;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @appBarTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get appBarTraining;

  /// No description provided for @appBarHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get appBarHistory;

  /// No description provided for @appBarSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get appBarSettings;

  /// No description provided for @appBarHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get appBarHeartRate;

  /// No description provided for @appBarBleScan.
  ///
  /// In en, this message translates to:
  /// **'Chest straps'**
  String get appBarBleScan;

  /// No description provided for @appBarDetail.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get appBarDetail;

  /// No description provided for @appBarActiveTraining.
  ///
  /// In en, this message translates to:
  /// **'Active training'**
  String get appBarActiveTraining;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languageSystem;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @timerSection.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timerSection;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @startCountdown.
  ///
  /// In en, this message translates to:
  /// **'Start countdown {seconds} s'**
  String startCountdown(int seconds);

  /// No description provided for @deviceSection.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deviceSection;

  /// No description provided for @environment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get environment;

  /// No description provided for @api.
  ///
  /// In en, this message translates to:
  /// **'API'**
  String get api;

  /// No description provided for @deviceId.
  ///
  /// In en, this message translates to:
  /// **'Device ID'**
  String get deviceId;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get reading;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @chooseProtocol.
  ///
  /// In en, this message translates to:
  /// **'Choose a training protocol'**
  String get chooseProtocol;

  /// No description provided for @tournamentMode.
  ///
  /// In en, this message translates to:
  /// **'Tournament mode'**
  String get tournamentMode;

  /// No description provided for @intervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get intervals;

  /// No description provided for @standardDetail.
  ///
  /// In en, this message translates to:
  /// **'Work and rest in exact rounds. Six exercises at this standard.'**
  String get standardDetail;

  /// No description provided for @standardSpec.
  ///
  /// In en, this message translates to:
  /// **'6 exercises · 6 rounds · 2:00 / 2:00'**
  String get standardSpec;

  /// No description provided for @emomDetail.
  ///
  /// In en, this message translates to:
  /// **'One exercise every minute, using the six {standard} exercises.'**
  String emomDetail(String standard);

  /// No description provided for @emomSpec.
  ///
  /// In en, this message translates to:
  /// **'6 exercises · 1:00 each'**
  String get emomSpec;

  /// No description provided for @sprintProtocol.
  ///
  /// In en, this message translates to:
  /// **'Sprint protocol'**
  String get sprintProtocol;

  /// No description provided for @forTime.
  ///
  /// In en, this message translates to:
  /// **'For time'**
  String get forTime;

  /// No description provided for @speedFitDetail.
  ///
  /// In en, this message translates to:
  /// **'Burpees, pull-ups, and lunges. Ten repetitions each.'**
  String get speedFitDetail;

  /// No description provided for @speedFitSpec.
  ///
  /// In en, this message translates to:
  /// **'3 exercises · 10 reps'**
  String get speedFitSpec;

  /// No description provided for @intervalTraining.
  ///
  /// In en, this message translates to:
  /// **'Interval training'**
  String get intervalTraining;

  /// No description provided for @conditioning.
  ///
  /// In en, this message translates to:
  /// **'Conditioning'**
  String get conditioning;

  /// No description provided for @cardioDetail.
  ///
  /// In en, this message translates to:
  /// **'Short hard efforts and brief recoveries to raise conditioning and VO2Max.'**
  String get cardioDetail;

  /// No description provided for @cardioSpec.
  ///
  /// In en, this message translates to:
  /// **'8 rounds · 0:45 / 0:15'**
  String get cardioSpec;

  /// No description provided for @standardGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get standardGold;

  /// No description provided for @standardSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get standardSilver;

  /// No description provided for @standardBronze.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get standardBronze;

  /// No description provided for @historyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'History could not be loaded.'**
  String get historyLoadFailed;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved trainings yet.'**
  String get historyEmpty;

  /// No description provided for @historyStats.
  ///
  /// In en, this message translates to:
  /// **'{time} · avg {average} · max {maximum}'**
  String historyStats(String time, String average, String maximum);

  /// No description provided for @timeValue.
  ///
  /// In en, this message translates to:
  /// **'Time {time}'**
  String timeValue(String time);

  /// No description provided for @averageMax.
  ///
  /// In en, this message translates to:
  /// **'Average {average} · max {maximum}'**
  String averageMax(String average, String maximum);

  /// No description provided for @exerciseRepsLine.
  ///
  /// In en, this message translates to:
  /// **'Exercise {index}: {reps} reps'**
  String exerciseRepsLine(int index, int reps);

  /// No description provided for @trainingOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'This training could not be opened.'**
  String get trainingOpenFailed;

  /// No description provided for @trainingMissing.
  ///
  /// In en, this message translates to:
  /// **'This training is not in history.'**
  String get trainingMissing;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteTraining.
  ///
  /// In en, this message translates to:
  /// **'Delete training'**
  String get deleteTraining;

  /// No description provided for @deleteTrainingBody.
  ///
  /// In en, this message translates to:
  /// **'Remove this training from the phone? It stays on the server, marked as deleted on the device.'**
  String get deleteTrainingBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed.'**
  String get exportFailed;

  /// No description provided for @exportAfterRecording.
  ///
  /// In en, this message translates to:
  /// **'Export after the training is recorded'**
  String get exportAfterRecording;

  /// No description provided for @bluetoothOffLong.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off. Turn it on to read a chest strap.'**
  String get bluetoothOffLong;

  /// No description provided for @bluetoothPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission is required to find a chest strap.'**
  String get bluetoothPermissionBody;

  /// No description provided for @allowBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Allow Bluetooth'**
  String get allowBluetooth;

  /// No description provided for @noStrapConnected.
  ///
  /// In en, this message translates to:
  /// **'No strap connected.'**
  String get noStrapConnected;

  /// No description provided for @findStrap.
  ///
  /// In en, this message translates to:
  /// **'Find a strap'**
  String get findStrap;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @sensorLocation.
  ///
  /// In en, this message translates to:
  /// **'Sensor {location}'**
  String sensorLocation(String location);

  /// No description provided for @averageBpm.
  ///
  /// In en, this message translates to:
  /// **'Average {bpm}'**
  String averageBpm(String bpm);

  /// No description provided for @maximumBpm.
  ///
  /// In en, this message translates to:
  /// **'Maximum {bpm}'**
  String maximumBpm(String bpm);

  /// No description provided for @minimumBpm.
  ///
  /// In en, this message translates to:
  /// **'Minimum {bpm}'**
  String minimumBpm(String bpm);

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @strapContact.
  ///
  /// In en, this message translates to:
  /// **'Strap contact detected'**
  String get strapContact;

  /// No description provided for @noStrapContact.
  ///
  /// In en, this message translates to:
  /// **'No strap contact'**
  String get noStrapContact;

  /// No description provided for @energyKj.
  ///
  /// In en, this message translates to:
  /// **'Energy {energy} kJ'**
  String energyKj(int energy);

  /// No description provided for @rrIntervals.
  ///
  /// In en, this message translates to:
  /// **'RR {intervals} ms'**
  String rrIntervals(String intervals);

  /// No description provided for @locationOther.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get locationOther;

  /// No description provided for @locationChest.
  ///
  /// In en, this message translates to:
  /// **'chest'**
  String get locationChest;

  /// No description provided for @locationWrist.
  ///
  /// In en, this message translates to:
  /// **'wrist'**
  String get locationWrist;

  /// No description provided for @locationFinger.
  ///
  /// In en, this message translates to:
  /// **'finger'**
  String get locationFinger;

  /// No description provided for @locationHand.
  ///
  /// In en, this message translates to:
  /// **'hand'**
  String get locationHand;

  /// No description provided for @locationEar.
  ///
  /// In en, this message translates to:
  /// **'ear lobe'**
  String get locationEar;

  /// No description provided for @locationFoot.
  ///
  /// In en, this message translates to:
  /// **'foot'**
  String get locationFoot;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @restBpm.
  ///
  /// In en, this message translates to:
  /// **'Rest {bpm}'**
  String restBpm(String bpm);

  /// No description provided for @maxHr.
  ///
  /// In en, this message translates to:
  /// **'Max {bpm}'**
  String maxHr(String bpm);

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @noStrapsFound.
  ///
  /// In en, this message translates to:
  /// **'No heart rate straps found.'**
  String get noStrapsFound;

  /// No description provided for @checkingBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Checking Bluetooth…'**
  String get checkingBluetooth;

  /// No description provided for @bluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off.'**
  String get bluetoothOff;

  /// No description provided for @bluetoothPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission is required.'**
  String get bluetoothPermissionRequired;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get scanning;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @strapConnected.
  ///
  /// In en, this message translates to:
  /// **'A strap is connected.'**
  String get strapConnected;

  /// No description provided for @readyToScan.
  ///
  /// In en, this message translates to:
  /// **'Ready to scan.'**
  String get readyToScan;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration {time}'**
  String duration(String time);

  /// No description provided for @failureBluetoothDisabled.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off.'**
  String get failureBluetoothDisabled;

  /// No description provided for @failurePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission was denied.'**
  String get failurePermissionDenied;

  /// No description provided for @failureScan.
  ///
  /// In en, this message translates to:
  /// **'Scanning for a chest strap failed.'**
  String get failureScan;

  /// No description provided for @failureNotFound.
  ///
  /// In en, this message translates to:
  /// **'That chest strap is no longer available.'**
  String get failureNotFound;

  /// No description provided for @failureTimeout.
  ///
  /// In en, this message translates to:
  /// **'The chest strap did not connect in time.'**
  String get failureTimeout;

  /// No description provided for @failureConnect.
  ///
  /// In en, this message translates to:
  /// **'The chest strap could not be connected.'**
  String get failureConnect;

  /// No description provided for @failureNoService.
  ///
  /// In en, this message translates to:
  /// **'This device does not provide a heart rate.'**
  String get failureNoService;

  /// No description provided for @failureNotify.
  ///
  /// In en, this message translates to:
  /// **'The chest strap did not start sending heart rate.'**
  String get failureNotify;

  /// No description provided for @failureDisconnected.
  ///
  /// In en, this message translates to:
  /// **'The chest strap disconnected.'**
  String get failureDisconnected;

  /// No description provided for @failureUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone cannot use Bluetooth Low Energy.'**
  String get failureUnsupported;

  /// No description provided for @modeInterval.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get modeInterval;

  /// No description provided for @modeCountdown.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get modeCountdown;

  /// No description provided for @modeStopwatch.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get modeStopwatch;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @totalDuration.
  ///
  /// In en, this message translates to:
  /// **'Total {time}'**
  String totalDuration(String time);

  /// No description provided for @difficultyHint.
  ///
  /// In en, this message translates to:
  /// **'Difficulty. A longer interval is harder.'**
  String get difficultyHint;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @emomsEach.
  ///
  /// In en, this message translates to:
  /// **'EMOMs each'**
  String get emomsEach;

  /// No description provided for @breakBetweenExercises.
  ///
  /// In en, this message translates to:
  /// **'Break between exercises'**
  String get breakBetweenExercises;

  /// No description provided for @breakLabel.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get breakLabel;

  /// No description provided for @endTimerTitle.
  ///
  /// In en, this message translates to:
  /// **'End the timer?'**
  String get endTimerTitle;

  /// No description provided for @endTimerBody.
  ///
  /// In en, this message translates to:
  /// **'The current timer will stop and reset.'**
  String get endTimerBody;

  /// No description provided for @endTimerRecordingBody.
  ///
  /// In en, this message translates to:
  /// **'The current timer will stop and reset. A recording in progress is saved.'**
  String get endTimerRecordingBody;

  /// No description provided for @endSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'End the session?'**
  String get endSessionTitle;

  /// No description provided for @endSessionDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The session will end and the changes will be discarded.'**
  String get endSessionDiscardBody;

  /// No description provided for @endSession.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get endSession;

  /// No description provided for @speedFitInstructions.
  ///
  /// In en, this message translates to:
  /// **'Burpees, pull-ups, and lunges. Ten repetitions each. Finish as fast as you can.'**
  String get speedFitInstructions;

  /// No description provided for @trainingFinished.
  ///
  /// In en, this message translates to:
  /// **'Training finished.'**
  String get trainingFinished;

  /// No description provided for @phaseReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get phaseReady;

  /// No description provided for @phaseGetReady.
  ///
  /// In en, this message translates to:
  /// **'Get ready'**
  String get phaseGetReady;

  /// No description provided for @phaseRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get phaseRunning;

  /// No description provided for @phaseFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get phaseFinished;

  /// No description provided for @phaseWorkRound.
  ///
  /// In en, this message translates to:
  /// **'Work, round {round} of {total}'**
  String phaseWorkRound(int round, int total);

  /// No description provided for @phaseRestRound.
  ///
  /// In en, this message translates to:
  /// **'Rest, round {round} of {total}'**
  String phaseRestRound(int round, int total);

  /// No description provided for @phaseEmomWork.
  ///
  /// In en, this message translates to:
  /// **'Exercise {exercise} of {exerciseCount}, EMOM {round} of {emoms}'**
  String phaseEmomWork(int exercise, int exerciseCount, int round, int emoms);

  /// No description provided for @phaseEmomRest.
  ///
  /// In en, this message translates to:
  /// **'Break after exercise {exercise}'**
  String phaseEmomRest(int exercise);

  /// No description provided for @roundsHint.
  ///
  /// In en, this message translates to:
  /// **'Rounds {rounds}, usually 2–6'**
  String roundsHint(int rounds);

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailable;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version of Fitness Challenge is available.'**
  String get updateAvailableBody;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @updateRequired.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequired;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Please update Fitness Challenge to keep using the app.'**
  String get updateRequiredBody;

  /// No description provided for @updateApp.
  ///
  /// In en, this message translates to:
  /// **'Update Fitness Challenge'**
  String get updateApp;

  /// No description provided for @updateLinkMissing.
  ///
  /// In en, this message translates to:
  /// **'Update link is missing'**
  String get updateLinkMissing;

  /// No description provided for @couldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}'**
  String couldNotOpen(String url);

  /// No description provided for @repetitions.
  ///
  /// In en, this message translates to:
  /// **'Repetitions'**
  String get repetitions;

  /// No description provided for @repetitionsHint.
  ///
  /// In en, this message translates to:
  /// **'Write how many repetitions you did in each exercise.'**
  String get repetitionsHint;

  /// No description provided for @exerciseNumber.
  ///
  /// In en, this message translates to:
  /// **'Exercise {index}'**
  String exerciseNumber(int index);

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @saveRepetitions.
  ///
  /// In en, this message translates to:
  /// **'Save repetitions'**
  String get saveRepetitions;

  /// No description provided for @emomExerciseOf.
  ///
  /// In en, this message translates to:
  /// **'Exercise {current} of {total}'**
  String emomExerciseOf(int current, int total);

  /// No description provided for @emomRoundOf.
  ///
  /// In en, this message translates to:
  /// **'EMOM {current} of {total}'**
  String emomRoundOf(int current, int total);

  /// No description provided for @workIntervalEffort.
  ///
  /// In en, this message translates to:
  /// **'Work interval · maximum effort'**
  String get workIntervalEffort;

  /// No description provided for @seriesWork.
  ///
  /// In en, this message translates to:
  /// **'Set · work'**
  String get seriesWork;

  /// No description provided for @preparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get preparation;

  /// No description provided for @restPhase.
  ///
  /// In en, this message translates to:
  /// **'Rest (recovery)'**
  String get restPhase;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @pauseAfterExercise.
  ///
  /// In en, this message translates to:
  /// **'Pause after exercise {exercise}'**
  String pauseAfterExercise(int exercise);

  /// No description provided for @prepareExercise.
  ///
  /// In en, this message translates to:
  /// **'Get ready for exercise {exercise}'**
  String prepareExercise(int exercise);

  /// No description provided for @restPhaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest phase'**
  String get restPhaseTitle;

  /// No description provided for @roundLabel.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get roundLabel;

  /// No description provided for @liveTelemetry.
  ///
  /// In en, this message translates to:
  /// **'{name} · live telemetry'**
  String liveTelemetry(String name);

  /// No description provided for @connectChestStrap.
  ///
  /// In en, this message translates to:
  /// **'Connect a chest strap'**
  String get connectChestStrap;

  /// No description provided for @currentHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Current heart rate'**
  String get currentHeartRate;

  /// No description provided for @bpm.
  ///
  /// In en, this message translates to:
  /// **'BPM'**
  String get bpm;

  /// No description provided for @connectStrapHint.
  ///
  /// In en, this message translates to:
  /// **'Connect a chest strap to see your heart rate.'**
  String get connectStrapHint;

  /// No description provided for @startTarget.
  ///
  /// In en, this message translates to:
  /// **'Target to start exercise {exercise}'**
  String startTarget(int exercise);

  /// No description provided for @startTargetZone.
  ///
  /// In en, this message translates to:
  /// **'< {bpm} BPM (aerobic base)'**
  String startTargetZone(int bpm);

  /// No description provided for @noStrap.
  ///
  /// In en, this message translates to:
  /// **'No strap'**
  String get noStrap;

  /// No description provided for @bpmDelta.
  ///
  /// In en, this message translates to:
  /// **'{delta} bpm'**
  String bpmDelta(String delta);

  /// No description provided for @zoneAerobic.
  ///
  /// In en, this message translates to:
  /// **'Z3 aerobic'**
  String get zoneAerobic;

  /// No description provided for @coachCue.
  ///
  /// In en, this message translates to:
  /// **'Coach cue'**
  String get coachCue;

  /// No description provided for @coachBreath.
  ///
  /// In en, this message translates to:
  /// **'Deep breath through the nose'**
  String get coachBreath;

  /// No description provided for @emomsPerExercise.
  ///
  /// In en, this message translates to:
  /// **'EMOM per exercise'**
  String get emomsPerExercise;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @noHeartRateYet.
  ///
  /// In en, this message translates to:
  /// **'No heart rate yet'**
  String get noHeartRateYet;

  /// No description provided for @beatsPerMinute.
  ///
  /// In en, this message translates to:
  /// **'{bpm} beats per minute'**
  String beatsPerMinute(int bpm);

  /// No description provided for @unknownStrap.
  ///
  /// In en, this message translates to:
  /// **'Unknown strap'**
  String get unknownStrap;

  /// No description provided for @historyYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get historyYesterday;

  /// No description provided for @historyTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get historyTime;

  /// No description provided for @historyAvgHeart.
  ///
  /// In en, this message translates to:
  /// **'Avg HR'**
  String get historyAvgHeart;

  /// No description provided for @historyMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get historyMax;

  /// No description provided for @historyLoad.
  ///
  /// In en, this message translates to:
  /// **'Load distribution'**
  String get historyLoad;

  /// No description provided for @historyHighZones.
  ///
  /// In en, this message translates to:
  /// **'{percent}% in Z4 / Z5'**
  String historyHighZones(int percent);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ru', 'sk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
