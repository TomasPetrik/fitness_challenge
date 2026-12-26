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

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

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

  /// No description provided for @appBarHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get appBarHome;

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

  /// No description provided for @appBarTrainingEnd.
  ///
  /// In en, this message translates to:
  /// **'End of training'**
  String get appBarTrainingEnd;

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

  /// No description provided for @debugApiLogTitle.
  ///
  /// In en, this message translates to:
  /// **'API calls'**
  String get debugApiLogTitle;

  /// No description provided for @debugApiLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No REST calls yet.'**
  String get debugApiLogEmpty;

  /// No description provided for @debugApiLogClear.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get debugApiLogClear;

  /// No description provided for @debugApiLogTooltip.
  ///
  /// In en, this message translates to:
  /// **'REST API log'**
  String get debugApiLogTooltip;

  /// No description provided for @debugApiLogUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload to server'**
  String get debugApiLogUpload;

  /// No description provided for @debugApiLogActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Try again.'**
  String get debugApiLogActionFailed;

  /// No description provided for @debugApiLogRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get debugApiLogRequest;

  /// No description provided for @debugApiLogResponse.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get debugApiLogResponse;

  /// No description provided for @debugApiLogNoBody.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get debugApiLogNoBody;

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
  /// **'High intensity'**
  String get intervals;

  /// No description provided for @standardDetail.
  ///
  /// In en, this message translates to:
  /// **'A load test of strength, endurance, explosiveness, and aerobic capacity.'**
  String get standardDetail;

  /// No description provided for @standardSpec.
  ///
  /// In en, this message translates to:
  /// **'6 exercises · 6 rounds · 2:00 / 2:00'**
  String get standardSpec;

  /// No description provided for @emomDetail.
  ///
  /// In en, this message translates to:
  /// **'One exercise every minute, from one up to six exercises. Builds muscular endurance.'**
  String get emomDetail;

  /// No description provided for @emomVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get emomVolume;

  /// No description provided for @emomSpec.
  ///
  /// In en, this message translates to:
  /// **'1-6 exercises · 1:00 each'**
  String get emomSpec;

  /// No description provided for @emomBadge.
  ///
  /// In en, this message translates to:
  /// **'Endurance'**
  String get emomBadge;

  /// No description provided for @durationStandard.
  ///
  /// In en, this message translates to:
  /// **'11-22 min'**
  String get durationStandard;

  /// No description provided for @durationEmom.
  ///
  /// In en, this message translates to:
  /// **'30-60 min'**
  String get durationEmom;

  /// No description provided for @durationCardio.
  ///
  /// In en, this message translates to:
  /// **'15-60 min'**
  String get durationCardio;

  /// No description provided for @durationStrength.
  ///
  /// In en, this message translates to:
  /// **'90 min'**
  String get durationStrength;

  /// No description provided for @durationSpeedFit.
  ///
  /// In en, this message translates to:
  /// **'1 min'**
  String get durationSpeedFit;

  /// No description provided for @sprintProtocol.
  ///
  /// In en, this message translates to:
  /// **'Sprint protocol'**
  String get sprintProtocol;

  /// No description provided for @explosiveness.
  ///
  /// In en, this message translates to:
  /// **'Explosiveness'**
  String get explosiveness;

  /// No description provided for @speedFitDetail.
  ///
  /// In en, this message translates to:
  /// **'A speed test of three exercises performed back to back.'**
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
  /// **'Builds sprint speed, threshold stamina, and an aerobic base for recovery in zone 2.'**
  String get cardioDetail;

  /// No description provided for @cardioSpec.
  ///
  /// In en, this message translates to:
  /// **'SPRINT · 70–80% · zone 2'**
  String get cardioSpec;

  /// No description provided for @cardioModes.
  ///
  /// In en, this message translates to:
  /// **'Sprint / Tempo / Light'**
  String get cardioModes;

  /// No description provided for @lightCardioMode.
  ///
  /// In en, this message translates to:
  /// **'Zone 2'**
  String get lightCardioMode;

  /// No description provided for @lightCardioDetail.
  ///
  /// In en, this message translates to:
  /// **'Recovery in heart-rate zone 2. No progress target.'**
  String get lightCardioDetail;

  /// No description provided for @lightCardioSpec.
  ///
  /// In en, this message translates to:
  /// **'30–60 min · zone 2'**
  String get lightCardioSpec;

  /// No description provided for @durationLightCardio.
  ///
  /// In en, this message translates to:
  /// **'30-60 min'**
  String get durationLightCardio;

  /// No description provided for @lightCardioIntro.
  ///
  /// In en, this message translates to:
  /// **'Go for 30–60 minutes in heart-rate zone 2. This is recovery, with no progress target. Start runs a timer and the heart-rate graph. Stop the training when you finish.'**
  String get lightCardioIntro;

  /// No description provided for @lightCardioSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Light cardio'**
  String get lightCardioSessionTitle;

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

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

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

  /// No description provided for @bluetoothRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off'**
  String get bluetoothRequiredTitle;

  /// No description provided for @bluetoothRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Turn it on to find chest straps.'**
  String get bluetoothRequiredBody;

  /// No description provided for @turnOnBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth'**
  String get turnOnBluetooth;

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

  /// No description provided for @tapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap to start'**
  String get tapToStart;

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

  /// No description provided for @emomSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up EMOM'**
  String get emomSetupTitle;

  /// No description provided for @intervalSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up training'**
  String get intervalSetupTitle;

  /// No description provided for @rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get rounds;

  /// No description provided for @emomSetupStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get emomSetupStandard;

  /// No description provided for @emomSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get emomSet;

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
  /// **'Burpee press, pull-ups, and lunges. Ten repetitions each. Finish as fast as you can.'**
  String get speedFitInstructions;

  /// No description provided for @speedFitAbout.
  ///
  /// In en, this message translates to:
  /// **'About SpeedFIT'**
  String get speedFitAbout;

  /// No description provided for @speedFitCourseLead.
  ///
  /// In en, this message translates to:
  /// **'Do these 3 exercises as fast as possible.'**
  String get speedFitCourseLead;

  /// No description provided for @speedFitCoursePullUps.
  ///
  /// In en, this message translates to:
  /// **'Pull-ups'**
  String get speedFitCoursePullUps;

  /// No description provided for @speedFitCourseLunges.
  ///
  /// In en, this message translates to:
  /// **'Lunges'**
  String get speedFitCourseLunges;

  /// No description provided for @speedFitCourseStep1.
  ///
  /// In en, this message translates to:
  /// **'Start with burpee press. Do 10 reps with dumbbells and press overhead to standing each time.'**
  String get speedFitCourseStep1;

  /// No description provided for @speedFitCourseStep2.
  ///
  /// In en, this message translates to:
  /// **'Run 2 m to the pull-up bar. Do 10 pull-ups with your whole body, arms and legs.'**
  String get speedFitCourseStep2;

  /// No description provided for @speedFitCourseStep3.
  ///
  /// In en, this message translates to:
  /// **'Run 15 m to the lunges. Do 10 lunges with the barbell on your back.'**
  String get speedFitCourseStep3;

  /// No description provided for @speedFitCourseStep4.
  ///
  /// In en, this message translates to:
  /// **'Run 2 m back to the phone and press stop. Your time is recorded.'**
  String get speedFitCourseStep4;

  /// No description provided for @speedFitCourseClose.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get speedFitCourseClose;

  /// No description provided for @shortTrainingSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this training?'**
  String get shortTrainingSaveTitle;

  /// No description provided for @shortTrainingSaveBody.
  ///
  /// In en, this message translates to:
  /// **'This training lasted less than 2 minutes.'**
  String get shortTrainingSaveBody;

  /// No description provided for @shortTrainingSaveBodySpeedFit.
  ///
  /// In en, this message translates to:
  /// **'This training lasted less than {seconds, plural, =1{1 second} other{{seconds} seconds}}.'**
  String shortTrainingSaveBodySpeedFit(int seconds);

  /// No description provided for @shortTrainingSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get shortTrainingSave;

  /// No description provided for @interruptedTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Interrupted training'**
  String get interruptedTrainingTitle;

  /// No description provided for @interruptedTrainingBody.
  ///
  /// In en, this message translates to:
  /// **'The training was saved to history automatically.'**
  String get interruptedTrainingBody;

  /// No description provided for @interruptedTrainingClose.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get interruptedTrainingClose;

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

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailable;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version of Petrik Fitness is available.'**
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
  /// **'Required app update'**
  String get updateRequired;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Please update Petrik Fitness to keep using the app.'**
  String get updateRequiredBody;

  /// No description provided for @updateVersionStep.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String updateVersionStep(String from, String to);

  /// No description provided for @updateApp.
  ///
  /// In en, this message translates to:
  /// **'Update the app'**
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
  /// **'Write the repetitions of each minute. The first minute fills the rest until you change one.'**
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
  /// **'{current} / {total}'**
  String emomRoundOf(int current, int total);

  /// No description provided for @roundOf.
  ///
  /// In en, this message translates to:
  /// **'Round {current} of {total}'**
  String roundOf(int current, int total);

  /// No description provided for @pauseAfterRound.
  ///
  /// In en, this message translates to:
  /// **'Pause after round {round}'**
  String pauseAfterRound(int round);

  /// No description provided for @prepareRound.
  ///
  /// In en, this message translates to:
  /// **'Get ready for round {round}'**
  String prepareRound(int round);

  /// No description provided for @cardioSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardio intervals'**
  String get cardioSessionTitle;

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

  /// No description provided for @tabStandards.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get tabStandards;

  /// No description provided for @tabProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get tabProgram;

  /// No description provided for @appBarStandards.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get appBarStandards;

  /// No description provided for @appBarProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get appBarProgram;

  /// No description provided for @stdGoldChinTitle.
  ///
  /// In en, this message translates to:
  /// **'Chin-ups'**
  String get stdGoldChinTitle;

  /// No description provided for @stdGoldChinBody.
  ///
  /// In en, this message translates to:
  /// **'Elbows start fully extended in a pronated grip, with no swing. Pull until the chin clears the bar, then return to full extension.'**
  String get stdGoldChinBody;

  /// No description provided for @stdGoldSquatPullTitle.
  ///
  /// In en, this message translates to:
  /// **'Squat and pull'**
  String get stdGoldSquatPullTitle;

  /// No description provided for @stdGoldSquatPullBody.
  ///
  /// In en, this message translates to:
  /// **'Squat and pull the kettlebell to the chest, then return to the start.'**
  String get stdGoldSquatPullBody;

  /// No description provided for @stdGoldDipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Dips'**
  String get stdGoldDipsTitle;

  /// No description provided for @stdGoldDipsBody.
  ///
  /// In en, this message translates to:
  /// **'On parallel bars, lower from full elbow extension to a 90° bend with the legs kept forward. Hold for a second, then return to full extension.'**
  String get stdGoldDipsBody;

  /// No description provided for @stdGoldLungeTitle.
  ///
  /// In en, this message translates to:
  /// **'Walking lunges'**
  String get stdGoldLungeTitle;

  /// No description provided for @stdGoldLungeBody.
  ///
  /// In en, this message translates to:
  /// **'With a barbell on the shoulders, step into lunges until the knee bends to about 90°.'**
  String get stdGoldLungeBody;

  /// No description provided for @stdGoldToesTitle.
  ///
  /// In en, this message translates to:
  /// **'Toes to bar'**
  String get stdGoldToesTitle;

  /// No description provided for @stdGoldToesBody.
  ///
  /// In en, this message translates to:
  /// **'From a dead hang with straight arms, lift the legs until the toes touch the bar, then return to full extension.'**
  String get stdGoldToesBody;

  /// No description provided for @stdGoldBurpeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Burpee press'**
  String get stdGoldBurpeeTitle;

  /// No description provided for @stdGoldBurpeeBody.
  ///
  /// In en, this message translates to:
  /// **'Perform a burpee with dumbbells and press them overhead to standing.'**
  String get stdGoldBurpeeBody;

  /// No description provided for @stdSilverRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Lying pull-ups'**
  String get stdSilverRowTitle;

  /// No description provided for @stdSilverRowBody.
  ///
  /// In en, this message translates to:
  /// **'The body stays suspended. Arms are straight at the bottom and the chest touches the bar at the top.'**
  String get stdSilverRowBody;

  /// No description provided for @stdSilverHexTitle.
  ///
  /// In en, this message translates to:
  /// **'Hex-bar squats'**
  String get stdSilverHexTitle;

  /// No description provided for @stdSilverHexBody.
  ///
  /// In en, this message translates to:
  /// **'Squat with a hex bar loaded with two 20 kg plates on each side.'**
  String get stdSilverHexBody;

  /// No description provided for @stdSilverBenchTitle.
  ///
  /// In en, this message translates to:
  /// **'Bench dips'**
  String get stdSilverBenchTitle;

  /// No description provided for @stdSilverBenchBody.
  ///
  /// In en, this message translates to:
  /// **'Hands on a bench, elbows straight. Lower until the elbows reach 90°, then press back up.'**
  String get stdSilverBenchBody;

  /// No description provided for @stdSilverLungeTitle.
  ///
  /// In en, this message translates to:
  /// **'Lunges'**
  String get stdSilverLungeTitle;

  /// No description provided for @stdSilverLungeBody.
  ///
  /// In en, this message translates to:
  /// **'Hold the dumbbells without putting them down and lunge to a 90° knee bend.'**
  String get stdSilverLungeBody;

  /// No description provided for @stdSilverSitTitle.
  ///
  /// In en, this message translates to:
  /// **'Weighted sit-ups'**
  String get stdSilverSitTitle;

  /// No description provided for @stdSilverSitBody.
  ///
  /// In en, this message translates to:
  /// **'Hold a 10 kg plate on the chest and sit up until the trunk is upright.'**
  String get stdSilverSitBody;

  /// No description provided for @stdSilverSnatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Kettlebell snatch'**
  String get stdSilverSnatchTitle;

  /// No description provided for @stdSilverSnatchBody.
  ///
  /// In en, this message translates to:
  /// **'Lift one kettlebell from the ground to full extension overhead.'**
  String get stdSilverSnatchBody;

  /// No description provided for @stdBronzeChinTitle.
  ///
  /// In en, this message translates to:
  /// **'Chin-ups'**
  String get stdBronzeChinTitle;

  /// No description provided for @stdBronzeChinBody.
  ///
  /// In en, this message translates to:
  /// **'Supine grip. Pull until the chest touches the bar. Heels stay on the ground and the body does not swing.'**
  String get stdBronzeChinBody;

  /// No description provided for @stdBronzeSquatTitle.
  ///
  /// In en, this message translates to:
  /// **'Kettlebell squat'**
  String get stdBronzeSquatTitle;

  /// No description provided for @stdBronzeSquatBody.
  ///
  /// In en, this message translates to:
  /// **'Squat until the kettlebell touches the ground, then return to standing.'**
  String get stdBronzeSquatBody;

  /// No description provided for @stdBronzePushTitle.
  ///
  /// In en, this message translates to:
  /// **'Push-ups'**
  String get stdBronzePushTitle;

  /// No description provided for @stdBronzePushBody.
  ///
  /// In en, this message translates to:
  /// **'Lower with the elbows flared until they reach 90°, keeping a straight body line.'**
  String get stdBronzePushBody;

  /// No description provided for @stdBronzeLungeTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse lunges'**
  String get stdBronzeLungeTitle;

  /// No description provided for @stdBronzeLungeBody.
  ///
  /// In en, this message translates to:
  /// **'Hold a dumbbell at the chest. Step back until the rear knee touches the ground at 90°.'**
  String get stdBronzeLungeBody;

  /// No description provided for @stdBronzeSitTitle.
  ///
  /// In en, this message translates to:
  /// **'Sit-ups'**
  String get stdBronzeSitTitle;

  /// No description provided for @stdBronzeSitBody.
  ///
  /// In en, this message translates to:
  /// **'Knees and hips stay at 90°. Sit up and touch the feet with both hands.'**
  String get stdBronzeSitBody;

  /// No description provided for @stdBronzeSwingTitle.
  ///
  /// In en, this message translates to:
  /// **'Kettlebell swing'**
  String get stdBronzeSwingTitle;

  /// No description provided for @stdBronzeSwingBody.
  ///
  /// In en, this message translates to:
  /// **'Swing the kettlebell from between the legs to a full raise overhead.'**
  String get stdBronzeSwingBody;

  /// No description provided for @stdStrengthChinDial.
  ///
  /// In en, this message translates to:
  /// **'Weighted\npull-ups'**
  String get stdStrengthChinDial;

  /// No description provided for @stdStrengthDipDial.
  ///
  /// In en, this message translates to:
  /// **'Weighted\ndips'**
  String get stdStrengthDipDial;

  /// No description provided for @stdStrengthDeadliftDial.
  ///
  /// In en, this message translates to:
  /// **'Deadlift'**
  String get stdStrengthDeadliftDial;

  /// No description provided for @stdStrengthSquatDial.
  ///
  /// In en, this message translates to:
  /// **'Barbell\nsquat'**
  String get stdStrengthSquatDial;

  /// No description provided for @stdStrengthChinTitle.
  ///
  /// In en, this message translates to:
  /// **'Weighted pull-ups'**
  String get stdStrengthChinTitle;

  /// No description provided for @stdStrengthChinBody.
  ///
  /// In en, this message translates to:
  /// **'A pronated pull-up with added weight. Start from a full hang and pull until the chin clears the bar.'**
  String get stdStrengthChinBody;

  /// No description provided for @stdStrengthDipTitle.
  ///
  /// In en, this message translates to:
  /// **'Weighted dips'**
  String get stdStrengthDipTitle;

  /// No description provided for @stdStrengthDipBody.
  ///
  /// In en, this message translates to:
  /// **'A dip with added weight. Lower until the shoulders pass the elbows, then press back to locked arms.'**
  String get stdStrengthDipBody;

  /// No description provided for @stdStrengthDeadliftTitle.
  ///
  /// In en, this message translates to:
  /// **'Deadlift'**
  String get stdStrengthDeadliftTitle;

  /// No description provided for @stdStrengthDeadliftBody.
  ///
  /// In en, this message translates to:
  /// **'Lift the bar from the floor to a standing lockout with a flat back, then lower it under control.'**
  String get stdStrengthDeadliftBody;

  /// No description provided for @stdStrengthSquatTitle.
  ///
  /// In en, this message translates to:
  /// **'Barbell squat'**
  String get stdStrengthSquatTitle;

  /// No description provided for @stdStrengthSquatBody.
  ///
  /// In en, this message translates to:
  /// **'Squat until the hips pass the knees, then stand back up with the bar on the shoulders.'**
  String get stdStrengthSquatBody;

  /// No description provided for @stdSpeedFitPullUpBody.
  ///
  /// In en, this message translates to:
  /// **'Do 10 pull-ups with your whole body, arms and legs.'**
  String get stdSpeedFitPullUpBody;

  /// No description provided for @stdSpeedFitLungeBody.
  ///
  /// In en, this message translates to:
  /// **'Do 10 lunges with the barbell on your back.'**
  String get stdSpeedFitLungeBody;

  /// No description provided for @categoryCompetition.
  ///
  /// In en, this message translates to:
  /// **'Competition simulation'**
  String get categoryCompetition;

  /// No description provided for @categoryStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength preparation'**
  String get categoryStrength;

  /// No description provided for @categoryEndurance.
  ///
  /// In en, this message translates to:
  /// **'Endurance preparation'**
  String get categoryEndurance;

  /// No description provided for @categorySprint.
  ///
  /// In en, this message translates to:
  /// **'Short sprint (power)'**
  String get categorySprint;

  /// No description provided for @categoryConditioning.
  ///
  /// In en, this message translates to:
  /// **'Cardio conditioning'**
  String get categoryConditioning;

  /// No description provided for @strengthTitle.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get strengthTitle;

  /// No description provided for @strengthBadge.
  ///
  /// In en, this message translates to:
  /// **'Max strength'**
  String get strengthBadge;

  /// No description provided for @strengthMode.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get strengthMode;

  /// No description provided for @strengthDetail.
  ///
  /// In en, this message translates to:
  /// **'Three lifts to build and keep maximum strength: a pull-up, a dip, and a deadlift or squat.'**
  String get strengthDetail;

  /// No description provided for @strengthSpec.
  ///
  /// In en, this message translates to:
  /// **'3 exercises · pull-up, dip, DL / squat'**
  String get strengthSpec;

  /// No description provided for @strengthInstructions.
  ///
  /// In en, this message translates to:
  /// **'Build and keep maximum strength. Pull-up, dip, and a deadlift or squat. Rest as long as the next heavy set needs.'**
  String get strengthInstructions;

  /// No description provided for @historyHighZones.
  ///
  /// In en, this message translates to:
  /// **'{percent}% in Z4 / Z5'**
  String historyHighZones(int percent);

  /// No description provided for @myAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get myAccountTitle;

  /// No description provided for @membershipSection.
  ///
  /// In en, this message translates to:
  /// **'Membership & training programs'**
  String get membershipSection;

  /// No description provided for @trainingPreferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Training preferences'**
  String get trainingPreferencesSection;

  /// No description provided for @preferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesSection;

  /// No description provided for @aboutTheAppSection.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get aboutTheAppSection;

  /// No description provided for @membershipNoProgramBody.
  ///
  /// In en, this message translates to:
  /// **'You do not own a training program yet. Browse the catalog to get started.'**
  String get membershipNoProgramBody;

  /// No description provided for @membershipGuestBody.
  ///
  /// In en, this message translates to:
  /// **'Training programs and purchases are tied to your account when you sign in.'**
  String get membershipGuestBody;

  /// No description provided for @exploreTrainingPrograms.
  ///
  /// In en, this message translates to:
  /// **'Explore training programs'**
  String get exploreTrainingPrograms;

  /// No description provided for @activeProgramAccess.
  ///
  /// In en, this message translates to:
  /// **'Active access'**
  String get activeProgramAccess;

  /// No description provided for @deviceIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Device ID copied'**
  String get deviceIdCopied;

  /// No description provided for @profileSection.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileSection;

  /// No description provided for @onboardingAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile setup'**
  String get onboardingAppBarTitle;

  /// No description provided for @onboardingInfo.
  ///
  /// In en, this message translates to:
  /// **'These details are required so the app can show the right values, such as your trainings and your maximum heart rate.'**
  String get onboardingInfo;

  /// No description provided for @onboardingSex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get onboardingSex;

  /// No description provided for @onboardingMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get onboardingMale;

  /// No description provided for @onboardingFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get onboardingFemale;

  /// No description provided for @onboardingLevel.
  ///
  /// In en, this message translates to:
  /// **'Training level'**
  String get onboardingLevel;

  /// No description provided for @onboardingLevelHint.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more. Ordered from easier to harder.'**
  String get onboardingLevelHint;

  /// No description provided for @onboardingEasier.
  ///
  /// In en, this message translates to:
  /// **'Easier'**
  String get onboardingEasier;

  /// No description provided for @onboardingMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get onboardingMedium;

  /// No description provided for @onboardingHarder.
  ///
  /// In en, this message translates to:
  /// **'Harder'**
  String get onboardingHarder;

  /// No description provided for @onboardingMaxHrLabel.
  ///
  /// In en, this message translates to:
  /// **'Maximum heart rate (bpm)'**
  String get onboardingMaxHrLabel;

  /// No description provided for @onboardingAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Enter an age from {min} to {max}.'**
  String onboardingAgeRange(int min, int max);

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get onboardingSave;

  /// No description provided for @onboardingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The profile could not be saved.'**
  String get onboardingSaveFailed;

  /// No description provided for @bleModuleActive.
  ///
  /// In en, this message translates to:
  /// **'BLE module active'**
  String get bleModuleActive;

  /// No description provided for @rescan.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get rescan;

  /// No description provided for @removePairing.
  ///
  /// In en, this message translates to:
  /// **'Remove pairing'**
  String get removePairing;

  /// No description provided for @scanRadarTitle.
  ///
  /// In en, this message translates to:
  /// **'Searching for BLE sensors'**
  String get scanRadarTitle;

  /// No description provided for @scanRadarBody.
  ///
  /// In en, this message translates to:
  /// **'Scanning for heart-rate straps nearby…'**
  String get scanRadarBody;

  /// No description provided for @scanProtocol.
  ///
  /// In en, this message translates to:
  /// **'Protocol: GATT HR'**
  String get scanProtocol;

  /// No description provided for @scanLive.
  ///
  /// In en, this message translates to:
  /// **'Live scan'**
  String get scanLive;

  /// No description provided for @lastStrapSection.
  ///
  /// In en, this message translates to:
  /// **'Last used strap (saved device)'**
  String get lastStrapSection;

  /// No description provided for @autoSync.
  ///
  /// In en, this message translates to:
  /// **'Auto-sync'**
  String get autoSync;

  /// No description provided for @strapReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to connect'**
  String get strapReady;

  /// No description provided for @connectSensor.
  ///
  /// In en, this message translates to:
  /// **'Connect sensor'**
  String get connectSensor;

  /// No description provided for @foundStraps.
  ///
  /// In en, this message translates to:
  /// **'Found BLE devices ({count})'**
  String foundStraps(int count);

  /// No description provided for @liveSignal.
  ///
  /// In en, this message translates to:
  /// **'Live signal'**
  String get liveSignal;

  /// No description provided for @bleHr.
  ///
  /// In en, this message translates to:
  /// **'BLE HR'**
  String get bleHr;

  /// No description provided for @signalDbm.
  ///
  /// In en, this message translates to:
  /// **'{dbm} dBm'**
  String signalDbm(int dbm);

  /// No description provided for @strapId.
  ///
  /// In en, this message translates to:
  /// **'ID: {id}'**
  String strapId(String id);

  /// No description provided for @autoConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic connection'**
  String get autoConnectTitle;

  /// No description provided for @autoConnectBody.
  ///
  /// In en, this message translates to:
  /// **'Connect a known strap automatically when the app starts'**
  String get autoConnectBody;

  /// No description provided for @strapInstructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Strap instructions'**
  String get strapInstructionsTitle;

  /// No description provided for @strapInstructionsBody.
  ///
  /// In en, this message translates to:
  /// **'For an accurate reading, wet the strap electrodes and fasten the sensor just below the chest.'**
  String get strapInstructionsBody;

  /// No description provided for @strapInstructionsSupport.
  ///
  /// In en, this message translates to:
  /// **'The app supports standard Bluetooth Low Energy (BLE) sensors with the Heart Rate profile.'**
  String get strapInstructionsSupport;

  /// No description provided for @strapFooterProfile.
  ///
  /// In en, this message translates to:
  /// **'Standard Heart Rate profile'**
  String get strapFooterProfile;

  /// No description provided for @savedStrapWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a signal'**
  String get savedStrapWaiting;

  /// No description provided for @savedStrapName.
  ///
  /// In en, this message translates to:
  /// **'Saved strap'**
  String get savedStrapName;

  /// No description provided for @connectedDevices.
  ///
  /// In en, this message translates to:
  /// **'Connected devices'**
  String get connectedDevices;

  /// No description provided for @addDevice.
  ///
  /// In en, this message translates to:
  /// **'Add a device'**
  String get addDevice;

  /// No description provided for @deviceConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get deviceConnected;

  /// No description provided for @strengthSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up strength'**
  String get strengthSetupTitle;

  /// No description provided for @strengthSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get strengthSets;

  /// No description provided for @strengthSetNow.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get strengthSetNow;

  /// No description provided for @strengthDoneSets.
  ///
  /// In en, this message translates to:
  /// **'Done sets'**
  String get strengthDoneSets;

  /// No description provided for @strengthReps.
  ///
  /// In en, this message translates to:
  /// **'3-5 reps'**
  String get strengthReps;

  /// No description provided for @restBetweenSets.
  ///
  /// In en, this message translates to:
  /// **'Rest between sets'**
  String get restBetweenSets;

  /// No description provided for @strengthSetOf.
  ///
  /// In en, this message translates to:
  /// **'Set {current} / {total}'**
  String strengthSetOf(int current, int total);

  /// No description provided for @pauseAfterSet.
  ///
  /// In en, this message translates to:
  /// **'Pause after set {set}'**
  String pauseAfterSet(int set);

  /// No description provided for @prepareSet.
  ///
  /// In en, this message translates to:
  /// **'Get ready for set {set}'**
  String prepareSet(int set);

  /// No description provided for @doneSet.
  ///
  /// In en, this message translates to:
  /// **'Done set'**
  String get doneSet;

  /// No description provided for @skipRest.
  ///
  /// In en, this message translates to:
  /// **'Skip rest'**
  String get skipRest;

  /// No description provided for @strengthCooldown.
  ///
  /// In en, this message translates to:
  /// **'Cooldown'**
  String get strengthCooldown;

  /// No description provided for @strengthWarmupTitle.
  ///
  /// In en, this message translates to:
  /// **'Warm up'**
  String get strengthWarmupTitle;

  /// No description provided for @strengthWarmupIntro.
  ///
  /// In en, this message translates to:
  /// **'Before your working sets, warm up with these loads.'**
  String get strengthWarmupIntro;

  /// No description provided for @strengthWarmupRestHint.
  ///
  /// In en, this message translates to:
  /// **'Rest 1–2 minutes between warmup sets.'**
  String get strengthWarmupRestHint;

  /// No description provided for @strengthWarmupPlannedLoad.
  ///
  /// In en, this message translates to:
  /// **'Planned working load ({unit})'**
  String strengthWarmupPlannedLoad(String unit);

  /// No description provided for @strengthWarmupPlannedHint.
  ///
  /// In en, this message translates to:
  /// **'From your last session or training plan. Change it if today’s load is different.'**
  String get strengthWarmupPlannedHint;

  /// No description provided for @strengthWarmupSetEmpty.
  ///
  /// In en, this message translates to:
  /// **'{reps} × bodyweight'**
  String strengthWarmupSetEmpty(int reps);

  /// No description provided for @strengthWarmupSetWeighted.
  ///
  /// In en, this message translates to:
  /// **'{reps} × {load}'**
  String strengthWarmupSetWeighted(int reps, String load);

  /// No description provided for @strengthWarmupStart.
  ///
  /// In en, this message translates to:
  /// **'Start working sets'**
  String get strengthWarmupStart;

  /// No description provided for @weightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weights'**
  String get weightsTitle;

  /// No description provided for @weightsHint.
  ///
  /// In en, this message translates to:
  /// **'Write the weight and the reps in each set.'**
  String get weightsHint;

  /// No description provided for @setRepsMark.
  ///
  /// In en, this message translates to:
  /// **'reps'**
  String get setRepsMark;

  /// No description provided for @weightUnit.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get weightUnit;

  /// No description provided for @saveWeights.
  ///
  /// In en, this message translates to:
  /// **'Save weights'**
  String get saveWeights;

  /// Closes the number keyboard, which has no dismiss key.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get keyboardDone;

  /// No description provided for @exerciseWeightLine.
  ///
  /// In en, this message translates to:
  /// **'Lift {index}: {weight}'**
  String exerciseWeightLine(int index, String weight);

  /// No description provided for @strengthSetArrow.
  ///
  /// In en, this message translates to:
  /// **'Set {from} → {to}'**
  String strengthSetArrow(int from, int to);

  /// No description provided for @cardioActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get cardioActivity;

  /// No description provided for @cardioAirBike.
  ///
  /// In en, this message translates to:
  /// **'Air bike'**
  String get cardioAirBike;

  /// No description provided for @cardioSkiErg.
  ///
  /// In en, this message translates to:
  /// **'SkiErg'**
  String get cardioSkiErg;

  /// No description provided for @cardioRowing.
  ///
  /// In en, this message translates to:
  /// **'Rowing'**
  String get cardioRowing;

  /// No description provided for @cardioRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get cardioRunning;

  /// No description provided for @cardioBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get cardioBike;

  /// No description provided for @cardioJumpRope.
  ///
  /// In en, this message translates to:
  /// **'Jump rope'**
  String get cardioJumpRope;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @metric.
  ///
  /// In en, this message translates to:
  /// **'Metric'**
  String get metric;

  /// No description provided for @imperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial'**
  String get imperial;

  /// No description provided for @onboardingWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight ({unit})'**
  String onboardingWeight(String unit);

  /// No description provided for @onboardingWeightRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight from {min} to {max} {unit}.'**
  String onboardingWeightRange(int min, int max, String unit);

  /// No description provided for @caloriesValue.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String caloriesValue(int kcal);

  /// No description provided for @historyCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get historyCalories;

  /// No description provided for @chartFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get chartFullScreen;

  /// No description provided for @chartClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get chartClose;

  /// No description provided for @detailHeartCourse.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get detailHeartCourse;

  /// No description provided for @detailZones.
  ///
  /// In en, this message translates to:
  /// **'Time in zones'**
  String get detailZones;

  /// No description provided for @detailReps.
  ///
  /// In en, this message translates to:
  /// **'Repetitions'**
  String get detailReps;

  /// No description provided for @historyEditRepetitions.
  ///
  /// In en, this message translates to:
  /// **'Edit repetitions'**
  String get historyEditRepetitions;

  /// No description provided for @historyEditWeights.
  ///
  /// In en, this message translates to:
  /// **'Edit weights'**
  String get historyEditWeights;

  /// No description provided for @detailOutput.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get detailOutput;

  /// No description provided for @detailOutputHint.
  ///
  /// In en, this message translates to:
  /// **'Repetitions in one minute × EMOMs'**
  String get detailOutputHint;

  /// No description provided for @detailStrengthVolumeHint.
  ///
  /// In en, this message translates to:
  /// **'Weight × repetitions'**
  String get detailStrengthVolumeHint;

  /// No description provided for @detailDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get detailDuration;

  /// No description provided for @detailMaxHeart.
  ///
  /// In en, this message translates to:
  /// **'Max HR'**
  String get detailMaxHeart;

  /// No description provided for @detailZoneRange.
  ///
  /// In en, this message translates to:
  /// **'Z{zone} ({low}–{high})'**
  String detailZoneRange(int zone, int low, int high);

  /// No description provided for @pagesSection.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get pagesSection;

  /// No description provided for @paywallPage.
  ///
  /// In en, this message translates to:
  /// **'Paywall'**
  String get paywallPage;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Premium'**
  String get paywallTitle;

  /// No description provided for @paywallBenefitAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get paywallBenefitAds;

  /// No description provided for @paywallBenefitHistory.
  ///
  /// In en, this message translates to:
  /// **'Full training history'**
  String get paywallBenefitHistory;

  /// No description provided for @paywallBenefitStats.
  ///
  /// In en, this message translates to:
  /// **'Charts and statistics of performance improvement'**
  String get paywallBenefitStats;

  /// No description provided for @paywallBenefitTypes.
  ///
  /// In en, this message translates to:
  /// **'All training types unlocked'**
  String get paywallBenefitTypes;

  /// No description provided for @paywallMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get paywallMonthly;

  /// No description provided for @paywallYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get paywallYearly;

  /// No description provided for @paywallLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get paywallLifetime;

  /// No description provided for @paywallPerMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get paywallPerMonth;

  /// No description provided for @paywallPerYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get paywallPerYear;

  /// No description provided for @paywallOnce.
  ///
  /// In en, this message translates to:
  /// **'one-time'**
  String get paywallOnce;

  /// No description provided for @paywallOrDivider.
  ///
  /// In en, this message translates to:
  /// **'— OR —'**
  String get paywallOrDivider;

  /// No description provided for @paywallTopChoice.
  ///
  /// In en, this message translates to:
  /// **'Top choice'**
  String get paywallTopChoice;

  /// No description provided for @paywallPlanBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get paywallPlanBeginner;

  /// No description provided for @paywallPlanBeginnerDescription.
  ///
  /// In en, this message translates to:
  /// **'Before your first clean rep. The program builds your first pull-up and dip.'**
  String get paywallPlanBeginnerDescription;

  /// No description provided for @paywallPlanAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get paywallPlanAdvanced;

  /// No description provided for @paywallPlanAdvancedDescription.
  ///
  /// In en, this message translates to:
  /// **'You already have first reps. The program grows your working sets.'**
  String get paywallPlanAdvancedDescription;

  /// No description provided for @paywallPlanPro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get paywallPlanPro;

  /// No description provided for @paywallPlanProDescription.
  ///
  /// In en, this message translates to:
  /// **'You can hold a set. Volume, fatigue, and peak performance.'**
  String get paywallPlanProDescription;

  /// No description provided for @paywallSubscriptionMonthly.
  ///
  /// In en, this message translates to:
  /// **'Premium monthly'**
  String get paywallSubscriptionMonthly;

  /// No description provided for @paywallSubscriptionYearly.
  ///
  /// In en, this message translates to:
  /// **'Premium yearly'**
  String get paywallSubscriptionYearly;

  /// No description provided for @paywallPriceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get paywallPriceUnavailable;

  /// No description provided for @paywallYearlyUpsell.
  ///
  /// In en, this message translates to:
  /// **'For {difference} more, you get the Beginner program and Premium for life.'**
  String paywallYearlyUpsell(String difference);

  /// No description provided for @paywallPriceSuffixOnce.
  ///
  /// In en, this message translates to:
  /// **'/ one-time'**
  String get paywallPriceSuffixOnce;

  /// No description provided for @paywallPriceSuffixMonth.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get paywallPriceSuffixMonth;

  /// No description provided for @paywallPriceSuffixYear.
  ///
  /// In en, this message translates to:
  /// **'/ year'**
  String get paywallPriceSuffixYear;

  /// No description provided for @paywallContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get paywallContinue;

  /// No description provided for @paywallSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get paywallSkip;

  /// No description provided for @paywallClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get paywallClose;

  /// No description provided for @paywallBenefitLibrary.
  ///
  /// In en, this message translates to:
  /// **'Training library with your own parameters'**
  String get paywallBenefitLibrary;

  /// No description provided for @paywallSectionPlans.
  ///
  /// In en, this message translates to:
  /// **'Training programs'**
  String get paywallSectionPlans;

  /// No description provided for @paywallSectionUpgrades.
  ///
  /// In en, this message translates to:
  /// **'Upgrades'**
  String get paywallSectionUpgrades;

  /// No description provided for @paywallSectionSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get paywallSectionSubscription;

  /// No description provided for @paywallWebPurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Already purchased on the web?'**
  String get paywallWebPurchaseTitle;

  /// No description provided for @paywallRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get paywallRestorePurchases;

  /// No description provided for @paywallRestorePurchasesHint.
  ///
  /// In en, this message translates to:
  /// **'Restores App Store and Google Play purchases once in-app billing is connected.'**
  String get paywallRestorePurchasesHint;

  /// No description provided for @paywallPurchaseSoon.
  ///
  /// In en, this message translates to:
  /// **'In-app purchase is coming soon.'**
  String get paywallPurchaseSoon;

  /// No description provided for @paywallSelectProduct.
  ///
  /// In en, this message translates to:
  /// **'Choose a program or subscription first.'**
  String get paywallSelectProduct;

  /// No description provided for @paywallStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'In-app billing is not available on this device.'**
  String get paywallStoreUnavailable;

  /// No description provided for @paywallPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Purchase verified. Premium is unlocked.'**
  String get paywallPurchaseSuccess;

  /// No description provided for @paywallPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase could not be completed.'**
  String get paywallPurchaseFailed;

  /// No description provided for @paywallPurchaseTimeout.
  ///
  /// In en, this message translates to:
  /// **'Purchase timed out. Try again or restore purchases.'**
  String get paywallPurchaseTimeout;

  /// No description provided for @paywallRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored.'**
  String get paywallRestoreSuccess;

  /// No description provided for @paywallActivateAccess.
  ///
  /// In en, this message translates to:
  /// **'Activate access'**
  String get paywallActivateAccess;

  /// No description provided for @paywallActivateAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Already paid on fitness.petrixon.com or in Google Play? Sign in with your email, then we load web purchases and restore in-app billing.'**
  String get paywallActivateAccessSubtitle;

  /// No description provided for @paywallActivateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Access activated. Premium is unlocked.'**
  String get paywallActivateSuccess;

  /// No description provided for @paywallActivateNothingFound.
  ///
  /// In en, this message translates to:
  /// **'No purchase found for this account. Use the email you paid with on the web, or the Google account on this phone for Play purchases.'**
  String get paywallActivateNothingFound;

  /// No description provided for @paywallActivateStoreError.
  ///
  /// In en, this message translates to:
  /// **'Could not verify in-app purchases. Try again.'**
  String get paywallActivateStoreError;

  /// No description provided for @paywallActivateWebOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the email you used on fitness.petrixon.com. In-app restore needs Google Play on Android.'**
  String get paywallActivateWebOnlyHint;

  /// No description provided for @paywallPurchaseLinkedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'This Google Play purchase is already linked to another Petrik Fitness account. Sign in with that email or contact support.'**
  String get paywallPurchaseLinkedElsewhere;

  /// No description provided for @paywallSubscriptionLegal.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically. Cancel anytime in your App Store or Google Play account settings.'**
  String get paywallSubscriptionLegal;

  /// No description provided for @paywallCatalogRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not load offers. Tap to retry.'**
  String get paywallCatalogRetry;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get continueWithEmail;

  /// No description provided for @continueWithoutAccount.
  ///
  /// In en, this message translates to:
  /// **'Continue without an account'**
  String get continueWithoutAccount;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Petrik Fitness'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'LET’S BE FITTER, FASTER, STRONGER'**
  String get welcomeBody;

  /// No description provided for @guestDataWarning.
  ///
  /// In en, this message translates to:
  /// **'Without an account, trainings stay on this phone. Uninstalling the app or losing the phone can erase them. You can sign in later and sync.'**
  String get guestDataWarning;

  /// No description provided for @emailContinueBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email. We will send a six-digit code.'**
  String get emailContinueBody;

  /// No description provided for @guestUsingTitle.
  ///
  /// In en, this message translates to:
  /// **'This phone has no account'**
  String get guestUsingTitle;

  /// No description provided for @guestUsingBody.
  ///
  /// In en, this message translates to:
  /// **'Trainings and settings on this phone are not backed up. Sign in when you want them on your other phones.'**
  String get guestUsingBody;

  /// No description provided for @signInToSync.
  ///
  /// In en, this message translates to:
  /// **'Sign in and sync'**
  String get signInToSync;

  /// No description provided for @syncSection.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncSection;

  /// No description provided for @syncSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncSynced;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get syncPending;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync did not finish. This phone still has its copy.'**
  String get syncFailed;

  /// No description provided for @syncLocal.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone'**
  String get syncLocal;

  /// No description provided for @foundProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'We found an existing profile'**
  String get foundProfileTitle;

  /// No description provided for @foundProfileBody.
  ///
  /// In en, this message translates to:
  /// **'This account already has personal settings. Which ones do you want to use?'**
  String get foundProfileBody;

  /// No description provided for @profileChoiceNote.
  ///
  /// In en, this message translates to:
  /// **'This choice does not change your training history.'**
  String get profileChoiceNote;

  /// No description provided for @useAccountSettings.
  ///
  /// In en, this message translates to:
  /// **'Use the account settings'**
  String get useAccountSettings;

  /// No description provided for @usePhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Use the settings on this phone'**
  String get usePhoneSettings;

  /// No description provided for @noProfileYet.
  ///
  /// In en, this message translates to:
  /// **'No profile yet'**
  String get noProfileYet;

  /// No description provided for @historyChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'What should happen to your training history?'**
  String get historyChoiceTitle;

  /// No description provided for @useAccountHistory.
  ///
  /// In en, this message translates to:
  /// **'Use the history from my account'**
  String get useAccountHistory;

  /// No description provided for @usePhoneHistory.
  ///
  /// In en, this message translates to:
  /// **'Use the history from this phone'**
  String get usePhoneHistory;

  /// No description provided for @mergeHistory.
  ///
  /// In en, this message translates to:
  /// **'Merge both histories'**
  String get mergeHistory;

  /// No description provided for @mergeRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get mergeRecommended;

  /// No description provided for @historyReplaceWarning.
  ///
  /// In en, this message translates to:
  /// **'This replaces the history currently used on the account. The account copy stays backed up and can be restored.'**
  String get historyReplaceWarning;

  /// No description provided for @historyAccountBody.
  ///
  /// In en, this message translates to:
  /// **'The account history stays. Trainings that exist only on this phone stay on the phone and are not uploaded.'**
  String get historyAccountBody;

  /// No description provided for @historyPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'The phone history becomes the one on the account.'**
  String get historyPhoneBody;

  /// No description provided for @historyMergeBody.
  ///
  /// In en, this message translates to:
  /// **'Every training is kept, including results, dates and records. A workout that is already on both sides is stored once.'**
  String get historyMergeBody;

  /// No description provided for @confirmHistory.
  ///
  /// In en, this message translates to:
  /// **'Replace account history'**
  String get confirmHistory;

  /// No description provided for @historySessions.
  ///
  /// In en, this message translates to:
  /// **'{count} trainings'**
  String historySessions(int count);

  /// No description provided for @historyRange.
  ///
  /// In en, this message translates to:
  /// **'{summary}, {from} – {to}'**
  String historyRange(String summary, String from, String to);

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This phone is signed out. You lose the training history, the onboarding (age, sex, weight, resting heart rate and standards) and the training settings saved with the account.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountPurchase.
  ///
  /// In en, this message translates to:
  /// **'The purchased training program stays. You can sign in with the same email at any time and turn the app back to Premium.'**
  String get deleteAccountPurchase;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountConfirm;

  /// No description provided for @couldNotSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not sync'**
  String get couldNotSyncTitle;

  /// No description provided for @couldNotSyncBody.
  ///
  /// In en, this message translates to:
  /// **'This phone still has its trainings and settings. Try again when you are online.'**
  String get couldNotSyncBody;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Signing in and syncing your data…'**
  String get signingInProgress;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @alreadyPurchased.
  ///
  /// In en, this message translates to:
  /// **'I already purchased a training program'**
  String get alreadyPurchased;

  /// No description provided for @unlockPurchase.
  ///
  /// In en, this message translates to:
  /// **'I already have a training program'**
  String get unlockPurchase;

  /// No description provided for @unlockPurchaseBody.
  ///
  /// In en, this message translates to:
  /// **'Already own a purchased training program? Verify the email you paid with and Premium unlocks.'**
  String get unlockPurchaseBody;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get verificationCode;

  /// No description provided for @pasteCode.
  ///
  /// In en, this message translates to:
  /// **'Paste code'**
  String get pasteCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'New code in {seconds} s'**
  String resendIn(int seconds);

  /// No description provided for @wrongCode.
  ///
  /// In en, this message translates to:
  /// **'That email, password, or code was not accepted.'**
  String get wrongCode;

  /// No description provided for @expiredCode.
  ///
  /// In en, this message translates to:
  /// **'That code has expired.'**
  String get expiredCode;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Request a new code.'**
  String get tooManyAttempts;

  /// No description provided for @rateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment.'**
  String get rateLimited;

  /// No description provided for @linkConflict.
  ///
  /// In en, this message translates to:
  /// **'This email is already linked to another account.'**
  String get linkConflict;

  /// No description provided for @authUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is not available right now.'**
  String get authUnavailable;

  /// No description provided for @invalidAuth.
  ///
  /// In en, this message translates to:
  /// **'Check the email and use a password of at least 10 characters.'**
  String get invalidAuth;

  /// No description provided for @premiumOn.
  ///
  /// In en, this message translates to:
  /// **'Premium is on'**
  String get premiumOn;

  /// No description provided for @premiumOff.
  ///
  /// In en, this message translates to:
  /// **'Premium is off'**
  String get premiumOff;

  /// No description provided for @premiumUnlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium is unlocked'**
  String get premiumUnlockedTitle;

  /// No description provided for @premiumUnlockedBody.
  ///
  /// In en, this message translates to:
  /// **'This email includes Premium. The full app is open.'**
  String get premiumUnlockedBody;

  /// No description provided for @premiumMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'No Premium on this email'**
  String get premiumMissingTitle;

  /// No description provided for @premiumMissingBody.
  ///
  /// In en, this message translates to:
  /// **'This email has no purchase that unlocks Premium. The account stays signed in.'**
  String get premiumMissingBody;

  /// No description provided for @premiumTryAnotherEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get premiumTryAnotherEmail;

  /// No description provided for @premiumBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy Premium'**
  String get premiumBuy;

  /// No description provided for @noPrograms.
  ///
  /// In en, this message translates to:
  /// **'No purchased training programs yet'**
  String get noPrograms;

  /// No description provided for @myPrograms.
  ///
  /// In en, this message translates to:
  /// **'My training programs'**
  String get myPrograms;

  /// No description provided for @purchasedPlans.
  ///
  /// In en, this message translates to:
  /// **'Your programs'**
  String get purchasedPlans;

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose program'**
  String get choosePlan;

  /// No description provided for @myPlansActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get myPlansActivate;

  /// No description provided for @myPlansActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get myPlansActive;

  /// No description provided for @myPlansGetPlan.
  ///
  /// In en, this message translates to:
  /// **'Get program'**
  String get myPlansGetPlan;

  /// No description provided for @myPlansOpenPlan.
  ///
  /// In en, this message translates to:
  /// **'Open program'**
  String get myPlansOpenPlan;

  /// No description provided for @myPlansBrowseHint.
  ///
  /// In en, this message translates to:
  /// **'Browse programs you own or can buy'**
  String get myPlansBrowseHint;

  /// No description provided for @myPlansActivated.
  ///
  /// In en, this message translates to:
  /// **'This program is now active.'**
  String get myPlansActivated;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'This training program could not be loaded.'**
  String get downloadFailed;

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessions;

  /// No description provided for @thisPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get thisPhone;

  /// No description provided for @revokeSession.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get revokeSession;

  /// No description provided for @signOutEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere'**
  String get signOutEverywhere;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes are not on your account'**
  String get signOutUnsavedTitle;

  /// No description provided for @signOutUnsavedBody.
  ///
  /// In en, this message translates to:
  /// **'Your training plan or its values could not be sent. Check your internet connection. If you sign out now, these changes will be lost.'**
  String get signOutUnsavedBody;

  /// No description provided for @legalSection.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legalSection;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @tabProgression.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get tabProgression;

  /// No description provided for @appBarProgression.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get appBarProgression;

  /// No description provided for @progressionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start a training. Progress data starts to show after you finish at least two trainings.'**
  String get progressionEmpty;

  /// No description provided for @progressionStrengthHint.
  ///
  /// In en, this message translates to:
  /// **'{unit} × repetitions'**
  String progressionStrengthHint(String unit);

  /// No description provided for @progressionRepetitions.
  ///
  /// In en, this message translates to:
  /// **'Repetitions'**
  String get progressionRepetitions;

  /// No description provided for @progressionTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get progressionTime;

  /// No description provided for @performancePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous training'**
  String get performancePrevious;

  /// No description provided for @performanceCurrent.
  ///
  /// In en, this message translates to:
  /// **'This training'**
  String get performanceCurrent;

  /// No description provided for @progressionPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get progressionPerformance;

  /// No description provided for @progressionPerformanceHint.
  ///
  /// In en, this message translates to:
  /// **'Peak heart rate and the drop in the next 60 seconds. In EMOM until the next minute.'**
  String get progressionPerformanceHint;

  /// No description provided for @progressionPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get progressionPeak;

  /// No description provided for @progressionDrop.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get progressionDrop;

  /// No description provided for @chartExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get chartExercise;

  /// No description provided for @chartDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get chartDifference;

  /// No description provided for @chartOfMaximum.
  ///
  /// In en, this message translates to:
  /// **'Of maximum'**
  String get chartOfMaximum;

  /// No description provided for @chartZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get chartZone;

  /// No description provided for @cardioSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up cardio'**
  String get cardioSetupTitle;

  /// No description provided for @cardioSetupType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get cardioSetupType;

  /// No description provided for @cardioSprint.
  ///
  /// In en, this message translates to:
  /// **'Sprint'**
  String get cardioSprint;

  /// No description provided for @cardioSteady.
  ///
  /// In en, this message translates to:
  /// **'Tempo'**
  String get cardioSteady;

  /// No description provided for @cardioZoneTab.
  ///
  /// In en, this message translates to:
  /// **'Zone 2'**
  String get cardioZoneTab;

  /// No description provided for @cardioWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get cardioWindow;

  /// No description provided for @cardioEvery.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get cardioEvery;

  /// No description provided for @cardioZoneDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get cardioZoneDuration;

  /// No description provided for @cardioMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String cardioMinutes(int minutes);

  /// No description provided for @cardioSprintSummary.
  ///
  /// In en, this message translates to:
  /// **'10 s sprint · {rest} rest · {rounds} rounds'**
  String cardioSprintSummary(String rest, int rounds);

  /// No description provided for @cardioSteadySummary.
  ///
  /// In en, this message translates to:
  /// **'{rest} rest · {rounds} rounds'**
  String cardioSteadySummary(String rest, int rounds);

  /// No description provided for @cardioEasyPace.
  ///
  /// In en, this message translates to:
  /// **'Easy pace'**
  String get cardioEasyPace;

  /// No description provided for @cardioEasyMark.
  ///
  /// In en, this message translates to:
  /// **'{time} easy'**
  String cardioEasyMark(String time);

  /// No description provided for @cardioSprintMark.
  ///
  /// In en, this message translates to:
  /// **'10 s\nsprint'**
  String get cardioSprintMark;

  /// No description provided for @cardioSprintLap.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s sprint'**
  String cardioSprintLap(int seconds);

  /// No description provided for @cardioTempoLap.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s hard'**
  String cardioTempoLap(int seconds);

  /// No description provided for @cardioSprintHint.
  ///
  /// In en, this message translates to:
  /// **'Start easy. The 5-10 s sprint comes at the end of the window. The window runs from 3:00 down to 1:00. You choose how many laps.'**
  String get cardioSprintHint;

  /// No description provided for @cardioSteadyHint.
  ///
  /// In en, this message translates to:
  /// **'Start easy. 15–30 s at 70–80% comes at the end of each window, every 1:30 to 3:00. About 30 min.'**
  String get cardioSteadyHint;

  /// No description provided for @cardioZoneHint.
  ///
  /// In en, this message translates to:
  /// **'30–60 min in heart-rate zone 2. Recovery, with no progress target.'**
  String get cardioZoneHint;

  /// No description provided for @cardioSprintSession.
  ///
  /// In en, this message translates to:
  /// **'Sprint intervals'**
  String get cardioSprintSession;

  /// No description provided for @cardioSteadySession.
  ///
  /// In en, this message translates to:
  /// **'Tempo 70–80%'**
  String get cardioSteadySession;

  /// No description provided for @progressionHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get progressionHeart;

  /// No description provided for @progressionMeanPeak.
  ///
  /// In en, this message translates to:
  /// **'Average peak BPM'**
  String get progressionMeanPeak;

  /// No description provided for @progressionAfterMinute.
  ///
  /// In en, this message translates to:
  /// **'After 1 min'**
  String get progressionAfterMinute;

  /// No description provided for @progressionBeforeMinute.
  ///
  /// In en, this message translates to:
  /// **'Before the minute'**
  String get progressionBeforeMinute;

  /// No description provided for @personalizedPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalized Plan'**
  String get personalizedPlanTitle;

  /// No description provided for @personalizedPlanIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your test results and the tables below are recalculated at once. The numbers in the fields are an example.'**
  String get personalizedPlanIntro;

  /// No description provided for @programSetPlan.
  ///
  /// In en, this message translates to:
  /// **'Set the plan'**
  String get programSetPlan;

  /// No description provided for @programSetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get programSetConfirm;

  /// No description provided for @programSetEndsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Your previous plan will be ended. The trainings you have done stay in your history.'**
  String get programSetEndsPrevious;

  /// No description provided for @programSetStrengthOnly.
  ///
  /// In en, this message translates to:
  /// **'The plan starts with the strength phase: only strength is set, the other trainings stay as they are.'**
  String get programSetStrengthOnly;

  /// No description provided for @programSetOverwrites.
  ///
  /// In en, this message translates to:
  /// **'The plan starts from week 1 and replaces the current setups of the trainings.'**
  String get programSetOverwrites;

  /// No description provided for @programLength.
  ///
  /// In en, this message translates to:
  /// **'Preparation (months)'**
  String get programLength;

  /// No description provided for @programLengthLong.
  ///
  /// In en, this message translates to:
  /// **'4+'**
  String get programLengthLong;

  /// No description provided for @programTotalMonths.
  ///
  /// In en, this message translates to:
  /// **'Months in total'**
  String get programTotalMonths;

  /// No description provided for @programDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get programDiscipline;

  /// No description provided for @programMaxStrength.
  ///
  /// In en, this message translates to:
  /// **'Maximum strength'**
  String get programMaxStrength;

  /// No description provided for @programMaxMode.
  ///
  /// In en, this message translates to:
  /// **'I enter maximums as'**
  String get programMaxMode;

  /// No description provided for @programMaxModeOneRepMax.
  ///
  /// In en, this message translates to:
  /// **'1RM (estimate)'**
  String get programMaxModeOneRepMax;

  /// No description provided for @programMaxModeTest.
  ///
  /// In en, this message translates to:
  /// **'3–5RM test'**
  String get programMaxModeTest;

  /// No description provided for @programLiftPullUp.
  ///
  /// In en, this message translates to:
  /// **'Pull-ups, added (kg)'**
  String get programLiftPullUp;

  /// No description provided for @programLiftDip.
  ///
  /// In en, this message translates to:
  /// **'Dips, added (kg)'**
  String get programLiftDip;

  /// No description provided for @programLiftDeadlift.
  ///
  /// In en, this message translates to:
  /// **'Deadlift (kg)'**
  String get programLiftDeadlift;

  /// No description provided for @programLiftSquat.
  ///
  /// In en, this message translates to:
  /// **'Squat (kg)'**
  String get programLiftSquat;

  /// No description provided for @programTestRepetitions.
  ///
  /// In en, this message translates to:
  /// **'Repetitions'**
  String get programTestRepetitions;

  /// No description provided for @programEstimatedOneRepMax.
  ///
  /// In en, this message translates to:
  /// **'1RM ≈ {weight} kg'**
  String programEstimatedOneRepMax(String weight);

  /// No description provided for @programEnduranceTests.
  ///
  /// In en, this message translates to:
  /// **'Strength endurance tests (repetitions)'**
  String get programEnduranceTests;

  /// No description provided for @programEnduranceTestsNote.
  ///
  /// In en, this message translates to:
  /// **'The test result gives your EMOM start, repetitions a minute. You can change it with the pencil. If you cannot hold it for 5 minutes in the check EMOM, lower it.'**
  String get programEnduranceTestsNote;

  /// No description provided for @programTestOneSet.
  ///
  /// In en, this message translates to:
  /// **'Max in one set'**
  String get programTestOneSet;

  /// No description provided for @programTestOneSetMinute.
  ///
  /// In en, this message translates to:
  /// **'Max in one set, up to 1 min'**
  String get programTestOneSetMinute;

  /// No description provided for @programTestOneMinute.
  ///
  /// In en, this message translates to:
  /// **'Max in 1 minute'**
  String get programTestOneMinute;

  /// No description provided for @programEmomStart.
  ///
  /// In en, this message translates to:
  /// **'EMOM start'**
  String get programEmomStart;

  /// No description provided for @programStartRestore.
  ///
  /// In en, this message translates to:
  /// **'Back to the calculated count'**
  String get programStartRestore;

  /// No description provided for @programStartEdit.
  ///
  /// In en, this message translates to:
  /// **'Change the calculated count'**
  String get programStartEdit;

  /// No description provided for @programEmomFormulaCapped.
  ///
  /// In en, this message translates to:
  /// **'{test} ÷ {divisor}, max. {maximum}'**
  String programEmomFormulaCapped(int test, int divisor, int maximum);

  /// No description provided for @programByFeelHint.
  ///
  /// In en, this message translates to:
  /// **'Silver and Bronze go by performance.'**
  String get programByFeelHint;

  /// No description provided for @programFieldRange.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max}'**
  String programFieldRange(int min, int max);

  /// No description provided for @programPhaseNote.
  ///
  /// In en, this message translates to:
  /// **'With {total} weeks, the preparation starts with a strength phase and light cardio: {strength, plural, =1{1 week} other{{strength} weeks}}. Then 12 weeks of the complex plan follow. The strength table covers the whole preparation, the other tables the last 12 weeks.'**
  String programPhaseNote(int total, int strength);

  /// No description provided for @programTablesNote.
  ///
  /// In en, this message translates to:
  /// **'The tables are a guide. When you cannot raise the load in a week, keep it from that week on, or go back to the previous level and hold it. While maintaining, keep the intensity even with fewer sets or repetitions.'**
  String get programTablesNote;

  /// No description provided for @programWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get programWeek;

  /// No description provided for @programPhase.
  ///
  /// In en, this message translates to:
  /// **'Phase'**
  String get programPhase;

  /// No description provided for @programPhaseStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get programPhaseStrength;

  /// No description provided for @programPhaseComplex.
  ///
  /// In en, this message translates to:
  /// **'Complex'**
  String get programPhaseComplex;

  /// No description provided for @programStrengthTitle.
  ///
  /// In en, this message translates to:
  /// **'Strength training'**
  String get programStrengthTitle;

  /// No description provided for @programStrengthPullUp.
  ///
  /// In en, this message translates to:
  /// **'Pull-ups (added)'**
  String get programStrengthPullUp;

  /// No description provided for @programStrengthDip.
  ///
  /// In en, this message translates to:
  /// **'Dips (added)'**
  String get programStrengthDip;

  /// No description provided for @programStrengthDeadlift.
  ///
  /// In en, this message translates to:
  /// **'Deadlift'**
  String get programStrengthDeadlift;

  /// No description provided for @programStrengthSquat.
  ///
  /// In en, this message translates to:
  /// **'Squat'**
  String get programStrengthSquat;

  /// No description provided for @programSets.
  ///
  /// In en, this message translates to:
  /// **'Sets × repetitions'**
  String get programSets;

  /// No description provided for @programSetsRegular.
  ///
  /// In en, this message translates to:
  /// **'3–5 × 3–5'**
  String get programSetsRegular;

  /// No description provided for @programSetsDeload.
  ///
  /// In en, this message translates to:
  /// **'2 × 3–5 (deload)'**
  String get programSetsDeload;

  /// No description provided for @programKg.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg'**
  String programKg(String weight);

  /// No description provided for @programStrengthNote.
  ///
  /// In en, this message translates to:
  /// **'Rest 3 minutes between sets. Add weight only when all sets are technically clean, otherwise stay at the same weight. The goal is about 90% of 1RM and the weight does not go above it.'**
  String get programStrengthNote;

  /// No description provided for @programEmomTitle.
  ///
  /// In en, this message translates to:
  /// **'EMOM'**
  String get programEmomTitle;

  /// No description provided for @programEmomTargets.
  ///
  /// In en, this message translates to:
  /// **'Repetitions a minute'**
  String get programEmomTargets;

  /// No description provided for @programEmomTarget.
  ///
  /// In en, this message translates to:
  /// **'{exercise}: {repetitions}'**
  String programEmomTarget(String exercise, int repetitions);

  /// No description provided for @programEmomTargetByFeel.
  ///
  /// In en, this message translates to:
  /// **'{exercise}: by performance'**
  String programEmomTargetByFeel(String exercise);

  /// No description provided for @programEmomBlock.
  ///
  /// In en, this message translates to:
  /// **'Block per exercise'**
  String get programEmomBlock;

  /// No description provided for @programEmomTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get programEmomTotal;

  /// No description provided for @programMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String programMinutes(int minutes);

  /// No description provided for @programEmomChange.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get programEmomChange;

  /// No description provided for @programEmomStartWeek.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get programEmomStartWeek;

  /// No description provided for @programEmomLongerBlock.
  ///
  /// In en, this message translates to:
  /// **'Block 1 min longer, same repetitions'**
  String get programEmomLongerBlock;

  /// No description provided for @programEmomMoreRepetitions.
  ///
  /// In en, this message translates to:
  /// **'More repetitions, same block'**
  String get programEmomMoreRepetitions;

  /// No description provided for @programEmomAddedExercise.
  ///
  /// In en, this message translates to:
  /// **'{change}; one more exercise'**
  String programEmomAddedExercise(String change);

  /// No description provided for @programEmomNote.
  ///
  /// In en, this message translates to:
  /// **'EMOM uses the same exercises as the simulation every week. Go to your maximum in the last minute of each block. Only one thing grows in a week: the block or the repetitions. When you cannot raise something, keep the numbers of the previous week.'**
  String get programEmomNote;

  /// No description provided for @programExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get programExercise;

  /// No description provided for @programLoad.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get programLoad;

  /// No description provided for @programLastMinute.
  ///
  /// In en, this message translates to:
  /// **'Last minute of the block'**
  String get programLastMinute;

  /// No description provided for @programLoadBodyWeight.
  ///
  /// In en, this message translates to:
  /// **'own body weight'**
  String get programLoadBodyWeight;

  /// No description provided for @programLoadPlate.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg plate'**
  String programLoadPlate(int weight);

  /// No description provided for @programLoadKettlebell.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg kettlebell'**
  String programLoadKettlebell(int weight);

  /// No description provided for @programLoadBarbell.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg barbell'**
  String programLoadBarbell(int weight);

  /// No description provided for @programLoadLevelRules.
  ///
  /// In en, this message translates to:
  /// **'by the level rules'**
  String get programLoadLevelRules;

  /// No description provided for @programLastMinuteMaximum.
  ///
  /// In en, this message translates to:
  /// **'maximum'**
  String get programLastMinuteMaximum;

  /// No description provided for @programLastMinuteDip.
  ///
  /// In en, this message translates to:
  /// **'add 5–10 or more'**
  String get programLastMinuteDip;

  /// No description provided for @programLastMinuteLegRaise.
  ///
  /// In en, this message translates to:
  /// **'add 5–10'**
  String get programLastMinuteLegRaise;

  /// No description provided for @programLastMinuteSquat.
  ///
  /// In en, this message translates to:
  /// **'30 seconds at maximum'**
  String get programLastMinuteSquat;

  /// No description provided for @programLastMinuteLunge.
  ///
  /// In en, this message translates to:
  /// **'add 4–6'**
  String get programLastMinuteLunge;

  /// No description provided for @programSimulationTitle.
  ///
  /// In en, this message translates to:
  /// **'Simulation'**
  String get programSimulationTitle;

  /// No description provided for @programExerciseCount.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get programExerciseCount;

  /// No description provided for @programExercises.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get programExercises;

  /// No description provided for @programWorkAndRest.
  ///
  /// In en, this message translates to:
  /// **'Work and rest'**
  String get programWorkAndRest;

  /// No description provided for @programSimulationNote.
  ///
  /// In en, this message translates to:
  /// **'When you cannot manage the next step in time or exercises, repeat the previous week and keep it.'**
  String get programSimulationNote;

  /// No description provided for @programSimulationLevelNote.
  ///
  /// In en, this message translates to:
  /// **'Silver and Bronze use different exercises and weights than Gold. The exact conditions are in the official IFBB rules (appendix B).'**
  String get programSimulationLevelNote;

  /// No description provided for @programSpeedFitTitle.
  ///
  /// In en, this message translates to:
  /// **'SpeedFIT'**
  String get programSpeedFitTitle;

  /// No description provided for @programSpeedFitAttempt.
  ///
  /// In en, this message translates to:
  /// **'Attempt {number}'**
  String programSpeedFitAttempt(int number);

  /// No description provided for @programSpeedFitAttemptRepetitions.
  ///
  /// In en, this message translates to:
  /// **'Attempt {number}: {count, plural, =1{1 repetition} other{{count} repetitions}}'**
  String programSpeedFitAttemptRepetitions(int number, int count);

  /// No description provided for @programSpeedFitNote.
  ///
  /// In en, this message translates to:
  /// **'Three attempts with 3–5 minutes of rest. The number is the repetitions at each of the three stops (burpees, pull-ups, lunges). When you cannot manage more, keep the number of the previous week.'**
  String get programSpeedFitNote;

  /// No description provided for @programSprintTitle.
  ///
  /// In en, this message translates to:
  /// **'Sprint intervals (15 minutes after strength)'**
  String get programSprintTitle;

  /// No description provided for @programSprintNote.
  ///
  /// In en, this message translates to:
  /// **'When you cannot manage a shorter window, stay at the one you can and keep it.'**
  String get programSprintNote;

  /// No description provided for @programTempoTitle.
  ///
  /// In en, this message translates to:
  /// **'Medium intervals (30 minutes after EMOM)'**
  String get programTempoTitle;

  /// No description provided for @programTempoNote.
  ///
  /// In en, this message translates to:
  /// **'When you cannot manage longer work or a shorter window, keep the previous week.'**
  String get programTempoNote;

  /// No description provided for @programWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get programWindow;

  /// No description provided for @programWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get programWork;

  /// No description provided for @programSprintWork.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s at maximum'**
  String programSprintWork(int seconds);

  /// No description provided for @programTempoWork.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s at 70–80%'**
  String programTempoWork(int seconds);

  /// No description provided for @programRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get programRest;

  /// No description provided for @programCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get programCount;

  /// No description provided for @homePlanWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week} of {total}'**
  String homePlanWeek(int week, int total);

  /// No description provided for @homePlanTotal.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} trainings'**
  String homePlanTotal(int done, int total);

  /// No description provided for @homePlanWeekDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String homePlanWeekDone(int done, int total);

  /// No description provided for @homePlanWhole.
  ///
  /// In en, this message translates to:
  /// **'Whole plan'**
  String get homePlanWhole;

  /// No description provided for @homePlanThisWeek.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get homePlanThisWeek;

  /// No description provided for @homePlanStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String homePlanStarts(String date);

  /// No description provided for @homePlanToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String homePlanToday(String date);

  /// No description provided for @homePlanDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get homePlanDone;

  /// No description provided for @homePlanMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get homePlanMissed;

  /// No description provided for @homePlanPartly.
  ///
  /// In en, this message translates to:
  /// **'Partly done'**
  String get homePlanPartly;

  /// No description provided for @homePlanPartsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String homePlanPartsDone(int done, int total);

  /// No description provided for @homePlanParts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part} other{{count} parts}}'**
  String homePlanParts(int count);

  /// No description provided for @homePlanExercises.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 exercise} other{{count} exercises}}'**
  String homePlanExercises(int count);

  /// No description provided for @homePlanStartTraining.
  ///
  /// In en, this message translates to:
  /// **'Start training'**
  String get homePlanStartTraining;

  /// No description provided for @homePlanMove.
  ///
  /// In en, this message translates to:
  /// **'Move to another day'**
  String get homePlanMove;

  /// No description provided for @homePlanMoveHint.
  ///
  /// In en, this message translates to:
  /// **'The two days change places, in this week only.'**
  String get homePlanMoveHint;

  /// No description provided for @homePlanMoveNone.
  ///
  /// In en, this message translates to:
  /// **'There is no free day left in this week.'**
  String get homePlanMoveNone;

  /// No description provided for @homePlanMenu.
  ///
  /// In en, this message translates to:
  /// **'Plan options'**
  String get homePlanMenu;

  /// No description provided for @homePlanCalendar.
  ///
  /// In en, this message translates to:
  /// **'Show training calendar'**
  String get homePlanCalendar;

  /// No description provided for @homePlanEditDays.
  ///
  /// In en, this message translates to:
  /// **'Change training days'**
  String get homePlanEditDays;

  /// No description provided for @homePlanEnd.
  ///
  /// In en, this message translates to:
  /// **'End the plan'**
  String get homePlanEnd;

  /// No description provided for @homePlanEndBody.
  ///
  /// In en, this message translates to:
  /// **'The plan disappears from Home. The trainings you have done stay in your history.'**
  String get homePlanEndBody;

  /// No description provided for @homePlanFinished.
  ///
  /// In en, this message translates to:
  /// **'Plan finished'**
  String get homePlanFinished;

  /// No description provided for @homePlanFinishedBody.
  ///
  /// In en, this message translates to:
  /// **'You did {done} of {total} trainings. Finish with the final test, then set a new plan.'**
  String homePlanFinishedBody(int done, int total);

  /// No description provided for @homePlanNewPhase.
  ///
  /// In en, this message translates to:
  /// **'New format of the plan'**
  String get homePlanNewPhase;

  /// No description provided for @homePlanChooseDays.
  ///
  /// In en, this message translates to:
  /// **'Choose training days'**
  String get homePlanChooseDays;

  /// No description provided for @homePlanCreate.
  ///
  /// In en, this message translates to:
  /// **'Create your personalized plan'**
  String get homePlanCreate;

  /// No description provided for @homePlanCreateBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your test results and the app plans your trainings and weights week by week. The training program explains why the plan is built this way.'**
  String get homePlanCreateBody;

  /// No description provided for @homePlanCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create plan'**
  String get homePlanCreateAction;

  /// No description provided for @programContinueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get programContinueReading;

  /// No description provided for @programStartReading.
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get programStartReading;

  /// No description provided for @programGroupQuickStart.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get programGroupQuickStart;

  /// No description provided for @programGroupMethod.
  ///
  /// In en, this message translates to:
  /// **'Methodology'**
  String get programGroupMethod;

  /// No description provided for @programGroupChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get programGroupChapters;

  /// No description provided for @programGroupAppendices.
  ///
  /// In en, this message translates to:
  /// **'Appendices'**
  String get programGroupAppendices;

  /// No description provided for @programUnderMinute.
  ///
  /// In en, this message translates to:
  /// **'under 1 min'**
  String get programUnderMinute;

  /// No description provided for @programPartRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get programPartRead;

  /// No description provided for @programPartsRead.
  ///
  /// In en, this message translates to:
  /// **'Read {done} of {total}'**
  String programPartsRead(int done, int total);

  /// No description provided for @programBackToContents.
  ///
  /// In en, this message translates to:
  /// **'Back to contents'**
  String get programBackToContents;

  /// No description provided for @homePlanRead.
  ///
  /// In en, this message translates to:
  /// **'Read the training program'**
  String get homePlanRead;

  /// No description provided for @homeTutorialReplay.
  ///
  /// In en, this message translates to:
  /// **'How to start'**
  String get homeTutorialReplay;

  /// No description provided for @homeTutorialRead.
  ///
  /// In en, this message translates to:
  /// **'First read the training program'**
  String get homeTutorialRead;

  /// No description provided for @homeTutorialCreate.
  ///
  /// In en, this message translates to:
  /// **'Then create your personalized plan'**
  String get homeTutorialCreate;

  /// No description provided for @homePlanPartDone.
  ///
  /// In en, this message translates to:
  /// **'Done: {training}'**
  String homePlanPartDone(String training);

  /// No description provided for @homePlanNextToday.
  ///
  /// In en, this message translates to:
  /// **'Next in today\'s plan: {training}'**
  String homePlanNextToday(String training);

  /// No description provided for @homePlanBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get homePlanBackHome;

  /// No description provided for @homePlanAllTrainings.
  ///
  /// In en, this message translates to:
  /// **'All trainings'**
  String get homePlanAllTrainings;

  /// No description provided for @programPhaseTitleStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength phase'**
  String get programPhaseTitleStrength;

  /// No description provided for @programPhaseTitleComplex.
  ///
  /// In en, this message translates to:
  /// **'Complex phase'**
  String get programPhaseTitleComplex;

  /// No description provided for @programPhaseTitleFinalMonth.
  ///
  /// In en, this message translates to:
  /// **'Final month'**
  String get programPhaseTitleFinalMonth;

  /// No description provided for @programPhaseStrengthStart.
  ///
  /// In en, this message translates to:
  /// **'Three strength trainings a week with light cardio between them.'**
  String get programPhaseStrengthStart;

  /// No description provided for @programPhaseComplexStart.
  ///
  /// In en, this message translates to:
  /// **'The plan moves to its next part. Its week joins strength, EMOM, and a competition simulation, so the days are placed differently.'**
  String get programPhaseComplexStart;

  /// No description provided for @programPhaseFinalMonthStart.
  ///
  /// In en, this message translates to:
  /// **'The plan moves to its last part. The last four weeks have two simulations a week and no day off, so the days are placed differently.'**
  String get programPhaseFinalMonthStart;

  /// No description provided for @programDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Training days'**
  String get programDaysTitle;

  /// No description provided for @programTutorialReplay.
  ///
  /// In en, this message translates to:
  /// **'How to edit the days'**
  String get programTutorialReplay;

  /// No description provided for @programTutorialTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn the wheel to move the whole week'**
  String get programTutorialTurn;

  /// No description provided for @programTutorialSwap.
  ///
  /// In en, this message translates to:
  /// **'Drag a day onto another to swap them'**
  String get programTutorialSwap;

  /// No description provided for @programTutorialRest.
  ///
  /// In en, this message translates to:
  /// **'Tap light cardio to change it to a day off'**
  String get programTutorialRest;

  /// No description provided for @programTutorialNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get programTutorialNext;

  /// No description provided for @programTutorialDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get programTutorialDone;

  /// No description provided for @programTutorialSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get programTutorialSkip;

  /// No description provided for @programDaysPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 training a week} other{{count} trainings a week}}'**
  String programDaysPerWeek(int count);

  /// No description provided for @programDaysRotate.
  ///
  /// In en, this message translates to:
  /// **'Wheel that moves the trainings'**
  String get programDaysRotate;

  /// No description provided for @programDaysReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get programDaysReset;

  /// No description provided for @programDaysRecovery.
  ///
  /// In en, this message translates to:
  /// **'More hard days follow each other than the plan recommends. Leave a lighter day between them if you can.'**
  String get programDaysRecovery;

  /// No description provided for @programDaysOverview.
  ///
  /// In en, this message translates to:
  /// **'What is in the week'**
  String get programDaysOverview;

  /// No description provided for @programDaysStart.
  ///
  /// In en, this message translates to:
  /// **'Start of the plan'**
  String get programDaysStart;

  /// No description provided for @programDaysEnd.
  ///
  /// In en, this message translates to:
  /// **'End of the plan'**
  String get programDaysEnd;

  /// No description provided for @programDaysChangeEnd.
  ///
  /// In en, this message translates to:
  /// **'Change the end date'**
  String get programDaysChangeEnd;

  /// No description provided for @programPeriod.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{1 week} other{{weeks} weeks}}{days, plural, =0{} =1{ and 1 day} other{ and {days} days}}'**
  String programPeriod(int weeks, int days);

  /// No description provided for @programCompetition.
  ///
  /// In en, this message translates to:
  /// **'It is a competition day'**
  String get programCompetition;

  /// No description provided for @programCompetitionHint.
  ///
  /// In en, this message translates to:
  /// **'The last 4 days before it: light cardio, strength + sprints, a test at 90%, and mobility + light cardio.'**
  String get programCompetitionHint;

  /// No description provided for @programCompetitionDay.
  ///
  /// In en, this message translates to:
  /// **'Competition day'**
  String get programCompetitionDay;

  /// No description provided for @programPartCompetitionTest.
  ///
  /// In en, this message translates to:
  /// **'Fitness Challenge test'**
  String get programPartCompetitionTest;

  /// No description provided for @programCompetitionTestHint.
  ///
  /// In en, this message translates to:
  /// **'Go at 90%, not all out.'**
  String get programCompetitionTestHint;

  /// No description provided for @programPartMobilityCardio.
  ///
  /// In en, this message translates to:
  /// **'Mobility + Light cardio'**
  String get programPartMobilityCardio;

  /// No description provided for @programZoneDetail.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min in zone 2'**
  String programZoneDetail(int minutes);

  /// No description provided for @programPlanPreview.
  ///
  /// In en, this message translates to:
  /// **'View the whole plan'**
  String get programPlanPreview;

  /// No description provided for @programMarkSimulation.
  ///
  /// In en, this message translates to:
  /// **'Sim.'**
  String get programMarkSimulation;

  /// No description provided for @programMarkTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get programMarkTest;

  /// No description provided for @programMarkCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get programMarkCardio;

  /// No description provided for @programDaysToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get programDaysToday;

  /// No description provided for @programMobilityHint.
  ///
  /// In en, this message translates to:
  /// **'Start with light mobility, without fatigue.'**
  String get programMobilityHint;

  /// No description provided for @programDaysRecalculated.
  ///
  /// In en, this message translates to:
  /// **'Trainings from this date on are recalculated for the new end, so loads and repetitions can jump. Finished weeks stay.'**
  String get programDaysRecalculated;

  /// No description provided for @programDaysValidFrom.
  ///
  /// In en, this message translates to:
  /// **'Valid from'**
  String get programDaysValidFrom;

  /// No description provided for @programDaysChangeStart.
  ///
  /// In en, this message translates to:
  /// **'Change the start date'**
  String get programDaysChangeStart;

  /// No description provided for @programDaysCreate.
  ///
  /// In en, this message translates to:
  /// **'Create schedule'**
  String get programDaysCreate;

  /// No description provided for @programDaysSave.
  ///
  /// In en, this message translates to:
  /// **'Save schedule'**
  String get programDaysSave;

  /// No description provided for @programDayRest.
  ///
  /// In en, this message translates to:
  /// **'Day off'**
  String get programDayRest;

  /// No description provided for @programPartStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get programPartStrength;

  /// No description provided for @programPartStrengthLetter.
  ///
  /// In en, this message translates to:
  /// **'Strength {letter}'**
  String programPartStrengthLetter(String letter);

  /// No description provided for @programPartHalfStrength.
  ///
  /// In en, this message translates to:
  /// **'Shorter strength'**
  String get programPartHalfStrength;

  /// No description provided for @programPartHalfEmom.
  ///
  /// In en, this message translates to:
  /// **'Shorter EMOM'**
  String get programPartHalfEmom;

  /// No description provided for @programPartSprint.
  ///
  /// In en, this message translates to:
  /// **'Sprints'**
  String get programPartSprint;

  /// No description provided for @programPartTempo.
  ///
  /// In en, this message translates to:
  /// **'Tempo 70–80%'**
  String get programPartTempo;

  /// No description provided for @programPartSimulation.
  ///
  /// In en, this message translates to:
  /// **'Simulation'**
  String get programPartSimulation;

  /// No description provided for @programPartEasySimulation.
  ///
  /// In en, this message translates to:
  /// **'Easier simulation'**
  String get programPartEasySimulation;

  /// No description provided for @programPartLightCardio.
  ///
  /// In en, this message translates to:
  /// **'Light cardio'**
  String get programPartLightCardio;

  /// No description provided for @programShortTempo.
  ///
  /// In en, this message translates to:
  /// **'Tempo'**
  String get programShortTempo;

  /// No description provided for @programShortLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get programShortLight;

  /// No description provided for @programSpeedFitDetail.
  ///
  /// In en, this message translates to:
  /// **'3 attempts: {repetitions} repetitions'**
  String programSpeedFitDetail(String repetitions);

  /// No description provided for @programIntervalDetail.
  ///
  /// In en, this message translates to:
  /// **'{count} × {work} s every {window}'**
  String programIntervalDetail(int count, int work, String window);

  /// No description provided for @programSimulationDetail.
  ///
  /// In en, this message translates to:
  /// **'{work} work / {rest} rest'**
  String programSimulationDetail(String work, String rest);

  /// No description provided for @programEasySimulationHint.
  ///
  /// In en, this message translates to:
  /// **'Go easier, with a reserve.'**
  String get programEasySimulationHint;

  /// No description provided for @programLightCardioDetail.
  ///
  /// In en, this message translates to:
  /// **'30–60 min in zone 2, plus mobility or rehab'**
  String get programLightCardioDetail;

  /// No description provided for @programSetsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 set} other{{count} sets}}'**
  String programSetsCount(int count);

  /// No description provided for @programAccessory.
  ///
  /// In en, this message translates to:
  /// **'Accessory exercises, {sets} × 6–10: {exercises}'**
  String programAccessory(int sets, String exercises);

  /// No description provided for @programAccessoryA.
  ///
  /// In en, this message translates to:
  /// **'lying pull-ups, military press, weighted sit-ups'**
  String get programAccessoryA;

  /// No description provided for @programAccessoryB.
  ///
  /// In en, this message translates to:
  /// **'biceps curl, ring dips, kettlebell swing'**
  String get programAccessoryB;

  /// No description provided for @programAccessoryC.
  ///
  /// In en, this message translates to:
  /// **'push-ups, dumbbell lunges, kettlebell snatch'**
  String get programAccessoryC;

  /// No description provided for @programSetNextStep.
  ///
  /// In en, this message translates to:
  /// **'In the next step you place the trainings in your week.'**
  String get programSetNextStep;

  /// No description provided for @programActive.
  ///
  /// In en, this message translates to:
  /// **'Your plan runs from {date}. You will find it on Home.'**
  String programActive(String date);

  /// No description provided for @homePlanGoTo.
  ///
  /// In en, this message translates to:
  /// **'Go to: {training}'**
  String homePlanGoTo(String training);

  /// No description provided for @programPartCardioSprints.
  ///
  /// In en, this message translates to:
  /// **'Cardio sprints'**
  String get programPartCardioSprints;

  /// No description provided for @speedFitAttemptOf.
  ///
  /// In en, this message translates to:
  /// **'Attempt {number}/{total}'**
  String speedFitAttemptOf(int number, int total);

  /// No description provided for @speedFitNoPulse.
  ///
  /// In en, this message translates to:
  /// **'No heart rate was recorded in this attempt.'**
  String get speedFitNoPulse;

  /// No description provided for @speedFitFaster.
  ///
  /// In en, this message translates to:
  /// **'{amount} faster than the previous attempt'**
  String speedFitFaster(String amount);

  /// No description provided for @speedFitSlower.
  ///
  /// In en, this message translates to:
  /// **'{amount} slower than the previous attempt'**
  String speedFitSlower(String amount);

  /// No description provided for @speedFitSameTime.
  ///
  /// In en, this message translates to:
  /// **'Same time as the previous attempt'**
  String get speedFitSameTime;

  /// No description provided for @speedFitDeleteAttempt.
  ///
  /// In en, this message translates to:
  /// **'Delete attempt {number}/{total}'**
  String speedFitDeleteAttempt(int number, int total);

  /// No description provided for @speedFitDeleteAttemptBody.
  ///
  /// In en, this message translates to:
  /// **'Remove only this attempt from the phone? The other attempts stay. It stays on the server, marked as deleted on the device.'**
  String get speedFitDeleteAttemptBody;

  /// No description provided for @speedFitRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get speedFitRecovery;

  /// No description provided for @speedFitRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'Stand or walk slowly. The drop of your heart rate is being measured.'**
  String get speedFitRecoveryHint;

  /// No description provided for @speedFitRecoverySkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get speedFitRecoverySkip;

  /// No description provided for @speedFitStopReps.
  ///
  /// In en, this message translates to:
  /// **'Repetitions at each stop'**
  String get speedFitStopReps;

  /// No description provided for @speedFitRepsHint.
  ///
  /// In en, this message translates to:
  /// **'Only attempts with the same number of repetitions are compared.'**
  String get speedFitRepsHint;

  /// No description provided for @stationRepsHint.
  ///
  /// In en, this message translates to:
  /// **'Write the valid repetitions of each station.'**
  String get stationRepsHint;

  /// No description provided for @stationRepsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get stationRepsTotal;

  /// No description provided for @progressLayoutList.
  ///
  /// In en, this message translates to:
  /// **'Show as a list'**
  String get progressLayoutList;

  /// No description provided for @progressLayoutGrid.
  ///
  /// In en, this message translates to:
  /// **'Show small charts'**
  String get progressLayoutGrid;

  /// No description provided for @progressStrengthHint.
  ///
  /// In en, this message translates to:
  /// **'Maximum estimated from every set'**
  String get progressStrengthHint;

  /// No description provided for @progressEmomHint.
  ///
  /// In en, this message translates to:
  /// **'Repetitions of the whole block'**
  String get progressEmomHint;

  /// No description provided for @progressGroupSimulation.
  ///
  /// In en, this message translates to:
  /// **'Simulation and SpeedFIT'**
  String get progressGroupSimulation;

  /// No description provided for @progressSimulationOf.
  ///
  /// In en, this message translates to:
  /// **'{level} simulation'**
  String progressSimulationOf(String level);

  /// No description provided for @progressGroupRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery in 60 seconds'**
  String get progressGroupRecovery;

  /// No description provided for @progressRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'How far the heart rate falls. More is better.'**
  String get progressRecoveryHint;

  /// No description provided for @progressWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week} of {count}'**
  String progressWeek(int week, int count);

  /// No description provided for @progressPlanSummary.
  ///
  /// In en, this message translates to:
  /// **'{keeping} of {compared} exercises keep up with the plan'**
  String progressPlanSummary(int keeping, int compared);

  /// No description provided for @progressAdviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Program advice'**
  String get progressAdviceTitle;

  /// No description provided for @progressAdviceReduce.
  ///
  /// In en, this message translates to:
  /// **'Down for the second week: {names}. If you also feel tired, go one step easier.'**
  String progressAdviceReduce(String names);

  /// No description provided for @progressAdviceHold.
  ///
  /// In en, this message translates to:
  /// **'Keep the same numbers: {names}.'**
  String progressAdviceHold(String names);

  /// No description provided for @progressAdviceOthers.
  ///
  /// In en, this message translates to:
  /// **'Go on with the plan in the other exercises.'**
  String get progressAdviceOthers;

  /// No description provided for @progressAdviceGoOn.
  ///
  /// In en, this message translates to:
  /// **'Go on with the plan.'**
  String get progressAdviceGoOn;

  /// No description provided for @progressBelow.
  ///
  /// In en, this message translates to:
  /// **'below plan'**
  String get progressBelow;

  /// No description provided for @progressWithin.
  ///
  /// In en, this message translates to:
  /// **'on plan'**
  String get progressWithin;

  /// No description provided for @progressAbove.
  ///
  /// In en, this message translates to:
  /// **'above plan'**
  String get progressAbove;

  /// No description provided for @progressEstimatedMax.
  ///
  /// In en, this message translates to:
  /// **'Estimated maximum'**
  String get progressEstimatedMax;

  /// No description provided for @progressEstimatedMaxHint.
  ///
  /// In en, this message translates to:
  /// **'Every set becomes a one-rep maximum: 3 repetitions are 93 %, 4 are 90 % and 5 are 87 %.'**
  String get progressEstimatedMaxHint;

  /// No description provided for @progressStrengthBand.
  ///
  /// In en, this message translates to:
  /// **'Minimum is 3 repetitions in every set with the planned weight, excellent is 5.'**
  String get progressStrengthBand;

  /// No description provided for @progressVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get progressVolume;

  /// No description provided for @progressEmomBand.
  ///
  /// In en, this message translates to:
  /// **'Excellent is the plan of the week, minimum is the plan two weeks earlier. The shorter EMOM later in the week is not counted.'**
  String get progressEmomBand;

  /// No description provided for @progressStationPace.
  ///
  /// In en, this message translates to:
  /// **'Reps per minute'**
  String get progressStationPace;

  /// No description provided for @progressStationPaceHint.
  ///
  /// In en, this message translates to:
  /// **'The program makes the simulation longer, so repetitions per minute are compared.'**
  String get progressStationPaceHint;

  /// No description provided for @progressStationTotal.
  ///
  /// In en, this message translates to:
  /// **'Total repetitions'**
  String get progressStationTotal;

  /// No description provided for @progressSessionLength.
  ///
  /// In en, this message translates to:
  /// **'Length of the training'**
  String get progressSessionLength;

  /// No description provided for @progressRepetitionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 repetition} other{{count} repetitions}}'**
  String progressRepetitionCount(int count);

  /// No description provided for @progressRepetitionsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Without repetitions'**
  String get progressRepetitionsUnknown;

  /// No description provided for @progressSpeedFitHint.
  ///
  /// In en, this message translates to:
  /// **'Best attempt of the day with the same repetitions. Lower is faster.'**
  String get progressSpeedFitHint;

  /// No description provided for @progressDrop.
  ///
  /// In en, this message translates to:
  /// **'Drop in 60 seconds'**
  String get progressDrop;

  /// No description provided for @progressDropHint.
  ///
  /// In en, this message translates to:
  /// **'Peak of each effort minus the heart rate one minute after it, averaged over the training.'**
  String get progressDropHint;

  /// No description provided for @progressDropEmom.
  ///
  /// In en, this message translates to:
  /// **'Drop before minute'**
  String get progressDropEmom;

  /// No description provided for @progressDropEmomHint.
  ///
  /// In en, this message translates to:
  /// **'Peak of each minute minus the heart rate right before the next one, averaged over the training.'**
  String get progressDropEmomHint;

  /// No description provided for @progressActual.
  ///
  /// In en, this message translates to:
  /// **'Your result'**
  String get progressActual;

  /// No description provided for @progressPlanHigh.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get progressPlanHigh;

  /// No description provided for @progressPlanLow.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get progressPlanLow;

  /// No description provided for @progressPlanRange.
  ///
  /// In en, this message translates to:
  /// **'Plan for the week'**
  String get progressPlanRange;

  /// No description provided for @progressTestedMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum from the first test'**
  String get progressTestedMax;

  /// No description provided for @progressTrainings.
  ///
  /// In en, this message translates to:
  /// **'Trainings'**
  String get progressTrainings;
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
