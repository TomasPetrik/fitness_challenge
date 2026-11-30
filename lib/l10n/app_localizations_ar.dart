// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get tabTraining => 'التدريب';

  @override
  String get tabHistory => 'السجل';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get appBarTraining => 'التدريب';

  @override
  String get appBarHistory => 'السجل';

  @override
  String get appBarSettings => 'الإعدادات';

  @override
  String get appBarHeartRate => 'نبض القلب';

  @override
  String get appBarBleScan => 'أحزمة الصدر';

  @override
  String get appBarDetail => 'التفاصيل';

  @override
  String get appBarActiveTraining => 'تدريب جارٍ';

  @override
  String get back => 'رجوع';

  @override
  String get appearance => 'المظهر';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'لغة الهاتف';

  @override
  String get change => 'تغيير';

  @override
  String get timerSection => 'المؤقت';

  @override
  String get sound => 'الصوت';

  @override
  String get vibration => 'الاهتزاز';

  @override
  String startCountdown(int seconds) {
    return 'عد تنازلي قبل البدء $seconds ث';
  }

  @override
  String get deviceSection => 'الجهاز';

  @override
  String get environment => 'البيئة';

  @override
  String get api => 'API';

  @override
  String get deviceId => 'معرّف الجهاز';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get reading => 'جارٍ القراءة…';

  @override
  String get unavailable => 'غير متاح';

  @override
  String get chooseProtocol => 'اختر بروتوكول التدريب';

  @override
  String get tournamentMode => 'وضع البطولة';

  @override
  String get intervals => 'فترات';

  @override
  String get standardDetail =>
      'عمل وراحة في جولات دقيقة. ستة تمارين بهذا المستوى.';

  @override
  String get standardSpec => '6 تمارين · 6 جولات · 2:00 / 2:00';

  @override
  String emomDetail(String standard) {
    return 'تمرين واحد كل دقيقة، باستخدام تمارين $standard الستة.';
  }

  @override
  String get emomSpec => '6 تمارين · دقيقة لكل تمرين';

  @override
  String get sprintProtocol => 'بروتوكول السرعة';

  @override
  String get forTime => 'على الوقت';

  @override
  String get speedFitDetail => 'بيربي، عقلة، واندفاع. عشرة تكرارات لكل منها.';

  @override
  String get speedFitSpec => '3 تمارين · 10 تكرارات';

  @override
  String get intervalTraining => 'تدريب فتري';

  @override
  String get conditioning => 'لياقة';

  @override
  String get cardioDetail =>
      'جهود قصيرة قوية وراحة قصيرة لرفع اللياقة وVO2Max.';

  @override
  String get cardioSpec => '8 جولات · 0:45 / 0:15';

  @override
  String get standardGold => 'ذهبي';

  @override
  String get standardSilver => 'فضي';

  @override
  String get standardBronze => 'برونزي';

  @override
  String get historyLoadFailed => 'تعذر تحميل السجل.';

  @override
  String get historyEmpty => 'لا توجد تدريبات محفوظة بعد.';

  @override
  String historyStats(String time, String average, String maximum) {
    return '$time · متوسط $average · أقصى $maximum';
  }

  @override
  String timeValue(String time) {
    return 'الوقت $time';
  }

  @override
  String averageMax(String average, String maximum) {
    return 'المتوسط $average · الأقصى $maximum';
  }

  @override
  String exerciseRepsLine(int index, int reps) {
    return 'التمرين $index: $reps تكرار';
  }

  @override
  String get trainingOpenFailed => 'تعذر فتح هذا التدريب.';

  @override
  String get trainingMissing => 'هذا التدريب غير موجود في السجل.';

  @override
  String get delete => 'حذف';

  @override
  String get deleteTraining => 'حذف التدريب';

  @override
  String get deleteTrainingBody =>
      'إزالة هذا التدريب من الهاتف؟ يبقى على الخادم ويُعلَّم كمحذوف على الجهاز.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get export => 'تصدير';

  @override
  String get exportFailed => 'فشل التصدير.';

  @override
  String get exportAfterRecording => 'التصدير متاح بعد تسجيل التدريب';

  @override
  String get bluetoothOffLong => 'البلوتوث متوقف. شغّله لقراءة حزام الصدر.';

  @override
  String get bluetoothPermissionBody =>
      'يلزم إذن البلوتوث للعثور على حزام الصدر.';

  @override
  String get allowBluetooth => 'السماح بالبلوتوث';

  @override
  String get noStrapConnected => 'لا يوجد حزام متصل.';

  @override
  String get findStrap => 'ابحث عن حزام';

  @override
  String get connected => 'متصل';

  @override
  String sensorLocation(String location) {
    return 'المستشعر $location';
  }

  @override
  String averageBpm(String bpm) {
    return 'المتوسط $bpm';
  }

  @override
  String maximumBpm(String bpm) {
    return 'الأقصى $bpm';
  }

  @override
  String minimumBpm(String bpm) {
    return 'الأدنى $bpm';
  }

  @override
  String get disconnect => 'قطع الاتصال';

  @override
  String get strapContact => 'تم رصد تلامس الحزام';

  @override
  String get noStrapContact => 'لا يوجد تلامس للحزام';

  @override
  String energyKj(int energy) {
    return 'الطاقة $energy كيلوجول';
  }

  @override
  String rrIntervals(String intervals) {
    return 'RR $intervals مللي ثانية';
  }

  @override
  String get locationOther => 'أخرى';

  @override
  String get locationChest => 'الصدر';

  @override
  String get locationWrist => 'المعصم';

  @override
  String get locationFinger => 'الإصبع';

  @override
  String get locationHand => 'اليد';

  @override
  String get locationEar => 'شحمة الأذن';

  @override
  String get locationFoot => 'القدم';

  @override
  String get age => 'العمر';

  @override
  String restBpm(String bpm) {
    return 'الراحة $bpm';
  }

  @override
  String maxHr(String bpm) {
    return 'الأقصى $bpm';
  }

  @override
  String get scan => 'بحث';

  @override
  String get stop => 'إيقاف';

  @override
  String get noStrapsFound => 'لم يُعثر على أحزمة صدر.';

  @override
  String get checkingBluetooth => 'جارٍ فحص البلوتوث…';

  @override
  String get bluetoothOff => 'البلوتوث متوقف.';

  @override
  String get bluetoothPermissionRequired => 'إذن البلوتوث مطلوب.';

  @override
  String get scanning => 'جارٍ البحث…';

  @override
  String get connecting => 'جارٍ الاتصال…';

  @override
  String get strapConnected => 'الحزام متصل.';

  @override
  String get readyToScan => 'جاهز للبحث.';

  @override
  String get connect => 'اتصال';

  @override
  String duration(String time) {
    return 'المدة $time';
  }

  @override
  String get failureBluetoothDisabled => 'البلوتوث متوقف.';

  @override
  String get failurePermissionDenied => 'رُفض إذن البلوتوث.';

  @override
  String get failureScan => 'فشل البحث عن حزام الصدر.';

  @override
  String get failureNotFound => 'حزام الصدر هذا لم يعد متاحًا.';

  @override
  String get failureTimeout => 'لم يتصل حزام الصدر في الوقت المحدد.';

  @override
  String get failureConnect => 'تعذر توصيل حزام الصدر.';

  @override
  String get failureNoService => 'هذا الجهاز لا يوفّر نبض القلب.';

  @override
  String get failureNotify => 'لم يبدأ حزام الصدر بإرسال النبض.';

  @override
  String get failureDisconnected => 'انقطع اتصال حزام الصدر.';

  @override
  String get failureUnsupported => 'هذا الهاتف لا يدعم Bluetooth Low Energy.';

  @override
  String get modeInterval => 'فترة';

  @override
  String get modeCountdown => 'عد تنازلي';

  @override
  String get modeStopwatch => 'ساعة إيقاف';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get start => 'ابدأ';

  @override
  String get reset => 'إعادة ضبط';

  @override
  String get work => 'عمل';

  @override
  String get rest => 'راحة';

  @override
  String totalDuration(String time) {
    return 'المجموع $time';
  }

  @override
  String get difficultyHint => 'الصعوبة. الفترة الأطول أصعب.';

  @override
  String get exercises => 'التمارين';

  @override
  String get emomsEach => 'EMOM لكل تمرين';

  @override
  String get breakBetweenExercises => 'استراحة بين التمارين';

  @override
  String get breakLabel => 'استراحة';

  @override
  String get endTimerTitle => 'إنهاء المؤقت؟';

  @override
  String get endTimerBody => 'سيتوقف المؤقت الحالي ويُعاد ضبطه.';

  @override
  String get endTimerRecordingBody =>
      'سيتوقف المؤقت الحالي ويُعاد ضبطه. يُحفظ التسجيل الجاري.';

  @override
  String get endSessionTitle => 'إنهاء الجلسة؟';

  @override
  String get endSessionDiscardBody => 'ستنتهي الجلسة وسيتم تجاهل التغييرات.';

  @override
  String get endSession => 'إنهاء';

  @override
  String get speedFitInstructions =>
      'بيربي وعقلة واندفاع. عشرة تكرارات لكل منها. أنهِ بأسرع ما يمكن.';

  @override
  String get trainingFinished => 'انتهى التدريب.';

  @override
  String get phaseReady => 'جاهز';

  @override
  String get phaseGetReady => 'استعد';

  @override
  String get phaseRunning => 'جارٍ';

  @override
  String get phaseFinished => 'النهاية';

  @override
  String phaseWorkRound(int round, int total) {
    return 'عمل، الجولة $round من $total';
  }

  @override
  String phaseRestRound(int round, int total) {
    return 'راحة، الجولة $round من $total';
  }

  @override
  String phaseEmomWork(int exercise, int exerciseCount, int round, int emoms) {
    return 'التمرين $exercise من $exerciseCount، EMOM $round من $emoms';
  }

  @override
  String phaseEmomRest(int exercise) {
    return 'استراحة بعد التمرين $exercise';
  }

  @override
  String roundsHint(int rounds) {
    return 'الجولات $rounds، عادة 2–6';
  }

  @override
  String get updateAvailable => 'يتوفر تحديث';

  @override
  String get updateAvailableBody => 'يتوفر إصدار أحدث من Fitness Challenge.';

  @override
  String get later => 'لاحقًا';

  @override
  String get update => 'تحديث';

  @override
  String get updateRequired => 'التحديث مطلوب';

  @override
  String get updateRequiredBody =>
      'حدّث Fitness Challenge لمواصلة استخدام التطبيق.';

  @override
  String get updateApp => 'تحديث Fitness Challenge';

  @override
  String get updateLinkMissing => 'رابط التحديث مفقود';

  @override
  String couldNotOpen(String url) {
    return 'تعذر فتح $url';
  }

  @override
  String get repetitions => 'التكرارات';

  @override
  String get repetitionsHint => 'اكتب عدد التكرارات التي أديتها في كل تمرين.';

  @override
  String exerciseNumber(int index) {
    return 'التمرين $index';
  }

  @override
  String get saved => 'تم الحفظ';

  @override
  String get saveRepetitions => 'حفظ التكرارات';

  @override
  String emomExerciseOf(int current, int total) {
    return 'التمرين $current من $total';
  }

  @override
  String emomRoundOf(int current, int total) {
    return 'EMOM $current من $total';
  }

  @override
  String get workIntervalEffort => 'فترة العمل · أقصى جهد';

  @override
  String get seriesWork => 'مجموعة · عمل';

  @override
  String get preparation => 'تحضير';

  @override
  String get restPhase => 'راحة';

  @override
  String get continueLabel => 'متابعة';

  @override
  String pauseAfterExercise(int exercise) {
    return 'استراحة بعد التمرين $exercise';
  }

  @override
  String prepareExercise(int exercise) {
    return 'استعد للتمرين $exercise';
  }

  @override
  String get restPhaseTitle => 'مرحلة الراحة';

  @override
  String get roundLabel => 'جولة';

  @override
  String liveTelemetry(String name) {
    return '$name · قياس مباشر';
  }

  @override
  String get connectChestStrap => 'صل حزام الصدر';

  @override
  String get currentHeartRate => 'النبض الحالي';

  @override
  String get bpm => 'نبضة/د';

  @override
  String get connectStrapHint => 'صل حزام الصدر لرؤية النبض.';

  @override
  String startTarget(int exercise) {
    return 'الهدف لبدء التمرين $exercise';
  }

  @override
  String startTargetZone(int bpm) {
    return '< $bpm نبضة/د (قاعدة هوائية)';
  }

  @override
  String get noStrap => 'بدون حزام';

  @override
  String bpmDelta(String delta) {
    return '$delta نبضة/د';
  }

  @override
  String get zoneAerobic => 'ن3 هوائي';

  @override
  String get coachCue => 'توجيه المدرب';

  @override
  String get coachBreath => 'شهيق عميق من الأنف';

  @override
  String get emomsPerExercise => 'EMOM لكل تمرين';

  @override
  String get durationLabel => 'المدة';

  @override
  String get noHeartRateYet => 'لا يوجد نبض بعد';

  @override
  String beatsPerMinute(int bpm) {
    return '$bpm نبضة في الدقيقة';
  }

  @override
  String get unknownStrap => 'حزام غير معروف';

  @override
  String get historyYesterday => 'أمس';

  @override
  String get historyTime => 'الوقت';

  @override
  String get historyAvgHeart => 'متوسط النبض';

  @override
  String get historyMax => 'الأقصى';

  @override
  String get historyLoad => 'توزيع الجهد';

  @override
  String historyHighZones(int percent) {
    return '$percent% في Z4 / Z5';
  }
}
