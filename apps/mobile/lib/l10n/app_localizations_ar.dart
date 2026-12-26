// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabHistory => 'السجل';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get appBarHome => 'الرئيسية';

  @override
  String get appBarHistory => 'السجل';

  @override
  String get appBarSettings => 'الإعدادات';

  @override
  String get appBarBleScan => 'أحزمة الصدر';

  @override
  String get appBarDetail => 'التفاصيل';

  @override
  String get appBarTrainingEnd => 'نهاية التدريب';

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
  String get debugApiLogTitle => 'طلبات API';

  @override
  String get debugApiLogEmpty => 'لا توجد طلبات بعد.';

  @override
  String get debugApiLogClear => 'مسح السجل';

  @override
  String get debugApiLogTooltip => 'سجل REST API';

  @override
  String get debugApiLogUpload => 'رفع إلى الخادم';

  @override
  String get debugApiLogActionFailed => 'تعذر الاتصال بالخادم.';

  @override
  String get debugApiLogRequest => 'الطلب';

  @override
  String get debugApiLogResponse => 'الاستجابة';

  @override
  String get debugApiLogNoBody => '—';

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
  String get intervals => 'شدة عالية';

  @override
  String get standardDetail =>
      'اختبار عبء للقوة والتحمل والانفجارية والقدرة الهوائية.';

  @override
  String get standardSpec => '6 تمارين · 6 جولات · 2:00 / 2:00';

  @override
  String get emomDetail =>
      'تمرين واحد كل دقيقة، من تمرين واحد حتى ستة تمارين. يبني تحمل العضلات.';

  @override
  String get emomVolume => 'حجم';

  @override
  String get emomSpec => '1-6 تمارين · دقيقة لكل تمرين';

  @override
  String get emomBadge => 'تحمل';

  @override
  String get durationStandard => '11-22 دقيقة';

  @override
  String get durationEmom => '30-60 دقيقة';

  @override
  String get durationCardio => '15-60 د';

  @override
  String get durationStrength => '90 دقيقة';

  @override
  String get durationSpeedFit => '1 دقيقة';

  @override
  String get sprintProtocol => 'بروتوكول السرعة';

  @override
  String get explosiveness => 'انفجارية';

  @override
  String get speedFitDetail => 'اختبار سرعة لثلاثة تمارين متتالية.';

  @override
  String get speedFitSpec => '3 تمارين · 10 تكرارات';

  @override
  String get intervalTraining => 'تدريب فتري';

  @override
  String get conditioning => 'لياقة';

  @override
  String get cardioDetail =>
      'يبني السرعة والتحمل الإيقاعي والقاعدة الهوائية للاستشفاء في المنطقة 2.';

  @override
  String get cardioSpec => 'SPRINT · 70–80% · المنطقة 2';

  @override
  String get cardioModes => 'سرعة / تمبو / خفيف';

  @override
  String get lightCardioMode => 'المنطقة 2';

  @override
  String get lightCardioDetail =>
      'استشفاء في المنطقة القلبية الثانية. بلا هدف تقدم.';

  @override
  String get lightCardioSpec => '30–60 د · المنطقة 2';

  @override
  String get durationLightCardio => '30-60 دقيقة';

  @override
  String get lightCardioIntro =>
      'استمر 30–60 دقيقة في المنطقة القلبية الثانية. هذا استشفاء بلا هدف تقدم. يبدأ زر البدء المؤقت ورسم النبض. أوقف التدريب عند الانتهاء.';

  @override
  String get lightCardioSessionTitle => 'كارديو خفيف';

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
  String get findStrap => 'ابحث عن حزام';

  @override
  String get connected => 'متصل';

  @override
  String get age => 'العمر';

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
  String get bluetoothRequiredTitle => 'البلوتوث متوقف';

  @override
  String get bluetoothRequiredBody => 'شغّله للعثور على أحزمة الصدر.';

  @override
  String get turnOnBluetooth => 'تشغيل البلوتوث';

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
  String get tapToStart => 'انقر للبدء';

  @override
  String get reset => 'إعادة ضبط';

  @override
  String get work => 'عمل';

  @override
  String get rest => 'راحة';

  @override
  String get emomSetupTitle => 'إعداد EMOM';

  @override
  String get intervalSetupTitle => 'إعداد التدريب';

  @override
  String get rounds => 'الجولات';

  @override
  String get emomSetupStandard => 'المعيار';

  @override
  String get emomSet => 'تعيين';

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
      'بيربي وضغط وعقلة واندفاع. عشرة تكرارات لكل منها. أنهِ بأسرع ما يمكن.';

  @override
  String get speedFitAbout => 'عن تمرين SpeedFIT';

  @override
  String get speedFitCourseLead => 'نفّذ هذه التمارين الثلاثة بأسرع ما يمكن.';

  @override
  String get speedFitCoursePullUps => 'عقلة';

  @override
  String get speedFitCourseLunges => 'اندفاع';

  @override
  String get speedFitCourseStep1 =>
      'ابدأ ببيربي وضغط. نفّذ 10 تكرارات مع دامبلز واضغطهما فوق الرأس إلى وضع الوقوف في كل مرة.';

  @override
  String get speedFitCourseStep2 =>
      'اجرِ 2 م إلى العقلة. نفّذ 10 عقلة بكامل الجسم، الذراعين والساقين.';

  @override
  String get speedFitCourseStep3 =>
      'اجرِ 15 م إلى الاندفاع. نفّذ 10 اندفاعات والبار على الظهر.';

  @override
  String get speedFitCourseStep4 =>
      'اجرِ 2 م عائدًا إلى الهاتف واضغط إيقاف. يُسجَّل الوقت.';

  @override
  String get speedFitCourseClose => 'فهمت';

  @override
  String get shortTrainingSaveTitle => 'حفظ هذا التدريب؟';

  @override
  String get shortTrainingSaveBody => 'استمر هذا التدريب أقل من دقيقتين.';

  @override
  String shortTrainingSaveBodySpeedFit(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds ثانية',
      few: '$seconds ثوانٍ',
    );
    return 'استمر هذا التدريب أقل من $_temp0.';
  }

  @override
  String get shortTrainingSave => 'حفظ';

  @override
  String get interruptedTrainingTitle => 'تدريب متقطع';

  @override
  String get interruptedTrainingBody => 'تم حفظ التدريب في السجل تلقائيًا.';

  @override
  String get interruptedTrainingClose => 'حسنًا';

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
  String get updateAvailable => 'يتوفر تحديث';

  @override
  String get updateAvailableBody => 'يتوفر إصدار أحدث من Petrik Fitness.';

  @override
  String get later => 'لاحقًا';

  @override
  String get update => 'تحديث';

  @override
  String get updateRequired => 'تحديث التطبيق إلزامي';

  @override
  String get updateRequiredBody =>
      'حدّث Petrik Fitness لمواصلة استخدام التطبيق.';

  @override
  String updateVersionStep(String from, String to) {
    return '$from → $to';
  }

  @override
  String get updateApp => 'تحديث التطبيق';

  @override
  String get updateLinkMissing => 'رابط التحديث مفقود';

  @override
  String couldNotOpen(String url) {
    return 'تعذر فتح $url';
  }

  @override
  String get repetitions => 'التكرارات';

  @override
  String get repetitionsHint =>
      'اكتب تكرارات كل دقيقة. الدقيقة الأولى تملأ البقية إلى أن تغيّر واحدة منها.';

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
    return '$current من $total';
  }

  @override
  String roundOf(int current, int total) {
    return 'الجولة $current من $total';
  }

  @override
  String pauseAfterRound(int round) {
    return 'استراحة بعد الجولة $round';
  }

  @override
  String prepareRound(int round) {
    return 'استعد للجولة $round';
  }

  @override
  String get cardioSessionTitle => 'فترات الكارديو';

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
  String get tabStandards => 'التمارين';

  @override
  String get tabProgram => 'البرنامج';

  @override
  String get appBarStandards => 'التمارين';

  @override
  String get appBarProgram => 'برنامج التدريب';

  @override
  String get stdGoldChinTitle => 'عقلة بقبضة علوية';

  @override
  String get stdGoldChinBody =>
      'البداية بمرفقين ممدودين وقبضة علوية بلا أرجحة. اسحب حتى يتجاوز الذقن العارضة ثم عد إلى المد الكامل.';

  @override
  String get stdGoldSquatPullTitle => 'قرفصاء وسحب';

  @override
  String get stdGoldSquatPullBody =>
      'انزل في قرفصاء واسحب الكيتل بل إلى الصدر ثم عد إلى البداية.';

  @override
  String get stdGoldDipsTitle => 'غطس على المتوازي';

  @override
  String get stdGoldDipsBody =>
      'على المتوازي انزل من مد المرفقين إلى 90° مع إبقاء الرجلين أمامًا. ثبّت لثانية ثم عد إلى المد.';

  @override
  String get stdGoldLungeTitle => 'اندفاع بالمشي';

  @override
  String get stdGoldLungeBody =>
      'بار على الكتفين. اخطُ في اندفاع حتى تنثني الركبة نحو 90°.';

  @override
  String get stdGoldToesTitle => 'أصابع القدم إلى العارضة';

  @override
  String get stdGoldToesBody =>
      'من التعلق بذراعين ممدودتين ارفع الرجلين حتى تلمس أصابع القدم العارضة ثم عد إلى المد.';

  @override
  String get stdGoldBurpeeTitle => 'بيربي وضغط';

  @override
  String get stdGoldBurpeeBody =>
      'بيربي مع دامبلز ثم اضغطهما فوق الرأس إلى وضع الوقوف.';

  @override
  String get stdSilverRowTitle => 'سحب من الاستلقاء';

  @override
  String get stdSilverRowBody =>
      'الجسم معلق. في الأسفل الذراعان ممدودتان وفي الأعلى يلمس الصدر العارضة.';

  @override
  String get stdSilverHexTitle => 'قرفصاء ببار سداسي';

  @override
  String get stdSilverHexBody =>
      'قرفصاء ببار سداسي عليه من كل جهة قرصان بوزن 20 كغ.';

  @override
  String get stdSilverBenchTitle => 'غطس على المقعد';

  @override
  String get stdSilverBenchBody =>
      'اليدان على المقعد والمرفقان ممدودان. انزل حتى يصلا إلى 90° ثم ادفع للأعلى.';

  @override
  String get stdSilverLungeTitle => 'اندفاع';

  @override
  String get stdSilverLungeBody =>
      'أبقِ الدامبلز في اليدين وانزل في اندفاع حتى تنثني الركبة إلى 90°.';

  @override
  String get stdSilverSitTitle => 'جلوس بوزن';

  @override
  String get stdSilverSitBody =>
      'قرص 10 كغ على الصدر. اجلس حتى يصبح الجذع عموديًا.';

  @override
  String get stdSilverSnatchTitle => 'خطف الكيتل بل';

  @override
  String get stdSilverSnatchBody =>
      'ارفع كيتل بل واحدًا من الأرض إلى المد الكامل فوق الرأس.';

  @override
  String get stdBronzeChinTitle => 'عقلة بقبضة سفلية';

  @override
  String get stdBronzeChinBody =>
      'قبضة سفلية. اسحب حتى يلمس الصدر العارضة. الكعبان على الأرض بلا أرجحة.';

  @override
  String get stdBronzeSquatTitle => 'قرفصاء بالكيتل بل';

  @override
  String get stdBronzeSquatBody =>
      'انزل حتى يلمس الكيتل بل الأرض ثم عد إلى الوقوف.';

  @override
  String get stdBronzePushTitle => 'ضغط أرضي';

  @override
  String get stdBronzePushBody =>
      'انزل مع إبعاد المرفقين حتى يصلا إلى 90° والجسم في خط مستقيم.';

  @override
  String get stdBronzeLungeTitle => 'اندفاع للخلف';

  @override
  String get stdBronzeLungeBody =>
      'دامبل عند الصدر. اخطُ للخلف حتى تلمس الركبة الخلفية الأرض عند 90°.';

  @override
  String get stdBronzeSitTitle => 'جلوس';

  @override
  String get stdBronzeSitBody =>
      'الركبتان والوركان عند 90°. اجلس والمس القدمين بكلتا اليدين.';

  @override
  String get stdBronzeSwingTitle => 'أرجحة الكيتل بل';

  @override
  String get stdBronzeSwingBody =>
      'أرجح الكيتل بل من بين الرجلين إلى رفع كامل فوق الرأس.';

  @override
  String get stdStrengthChinDial => 'عقلة\nبوزن';

  @override
  String get stdStrengthDipDial => 'غطس\nبوزن';

  @override
  String get stdStrengthDeadliftDial => 'رفعة\nميتة';

  @override
  String get stdStrengthSquatDial => 'قرفصاء';

  @override
  String get stdStrengthChinTitle => 'عقلة بوزن';

  @override
  String get stdStrengthChinBody =>
      'قبضة علوية مع قرص على الحزام. اسحب حتى يتجاوز الذقن العارضة ثم عد إلى مد المرفقين.';

  @override
  String get stdStrengthDipTitle => 'غطس بوزن';

  @override
  String get stdStrengthDipBody =>
      'على المتوازي مع قرص على الحزام. انزل حتى يصل المرفقان إلى 90° ثم ادفع إلى المد.';

  @override
  String get stdStrengthDeadliftTitle => 'رفعة ميتة';

  @override
  String get stdStrengthDeadliftBody =>
      'انحنِ وارفع البار من الأرض إلى الوقوف. أبقِ الظهر مستقيماً والبار قريباً من الساقين.';

  @override
  String get stdStrengthSquatTitle => 'قرفصاء';

  @override
  String get stdStrengthSquatBody =>
      'البار على الكتفين. انزل حتى تهبط الوركان تحت الركبتين ثم عد إلى الوقوف.';

  @override
  String get stdSpeedFitPullUpBody =>
      'نفّذ 10 عقلة بكامل الجسم، الذراعين والساقين.';

  @override
  String get stdSpeedFitLungeBody => 'نفّذ 10 اندفاعات والبار على الظهر.';

  @override
  String get categoryCompetition => 'محاكاة المنافسة';

  @override
  String get categoryStrength => 'إعداد القوة';

  @override
  String get categoryEndurance => 'إعداد التحمل';

  @override
  String get categorySprint => 'سبرنت قصير (قدرة انفجارية)';

  @override
  String get categoryConditioning => 'إعداد الكارديو';

  @override
  String get strengthTitle => 'تدريب القوة';

  @override
  String get strengthBadge => 'قوة قصوى';

  @override
  String get strengthMode => 'ثقيل';

  @override
  String get strengthDetail =>
      'ثلاثة تمارين لبناء القوة القصوى والحفاظ عليها: عقلة، غطس، ورفعة ميتة أو قرفصاء.';

  @override
  String get strengthSpec => '3 تمارين · عقلة، غطس، DL / قرفصاء';

  @override
  String get strengthInstructions =>
      'ابنِ القوة القصوى وحافظ عليها. عقلة، غطس، ورفعة ميتة أو قرفصاء. استرح بقدر ما تحتاجه المجموعة الثقيلة التالية.';

  @override
  String historyHighZones(int percent) {
    return '$percent% في Z4 / Z5';
  }

  @override
  String get myAccountTitle => 'حسابي';

  @override
  String get membershipSection => 'العضوية وبرامج التدريب';

  @override
  String get trainingPreferencesSection => 'تفضيلات التدريب';

  @override
  String get preferencesSection => 'التفضيلات';

  @override
  String get aboutTheAppSection => 'حول التطبيق';

  @override
  String get membershipNoProgramBody =>
      'لا تملك برنامج تدريب بعد. تصفّح الكتالوج للبدء.';

  @override
  String get membershipGuestBody =>
      'البرامج والمشتريات مرتبطة بحسابك بعد تسجيل الدخول.';

  @override
  String get exploreTrainingPrograms => 'استكشف برامج التدريب';

  @override
  String get activeProgramAccess => 'وصول نشط';

  @override
  String get deviceIdCopied => 'تم نسخ معرّف الجهاز';

  @override
  String get profileSection => 'الملف';

  @override
  String get onboardingAppBarTitle => 'إعداد الملف';

  @override
  String get onboardingInfo =>
      'هذه البيانات مطلوبة لعرض القيم بشكل صحيح في التطبيق، مثل التدريبات وأقصى معدل لضربات القلب.';

  @override
  String get onboardingSex => 'الجنس';

  @override
  String get onboardingMale => 'ذكر';

  @override
  String get onboardingFemale => 'أنثى';

  @override
  String get onboardingLevel => 'مستوى التدريب';

  @override
  String get onboardingLevelHint =>
      'يمكنك اختيار أكثر من مستوى. من الأسهل إلى الأصعب.';

  @override
  String get onboardingEasier => 'أسهل';

  @override
  String get onboardingMedium => 'متوسط';

  @override
  String get onboardingHarder => 'أصعب';

  @override
  String get onboardingMaxHrLabel => 'أقصى معدل لضربات القلب (نبضة/د)';

  @override
  String onboardingAgeRange(int min, int max) {
    return 'أدخل عمرًا من $min إلى $max.';
  }

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingSave => 'حفظ';

  @override
  String get onboardingSaveFailed => 'تعذر حفظ الملف.';

  @override
  String get bleModuleActive => 'وحدة BLE نشطة';

  @override
  String get rescan => 'أعد البحث';

  @override
  String get removePairing => 'إلغاء الاقتران';

  @override
  String get scanRadarTitle => 'البحث عن مستشعرات BLE';

  @override
  String get scanRadarBody => 'جارٍ البحث عن أحزمة النبض القريبة…';

  @override
  String get scanProtocol => 'البروتوكول: GATT HR';

  @override
  String get scanLive => 'بحث مباشر';

  @override
  String get lastStrapSection => 'آخر حزام مستخدم (جهاز محفوظ)';

  @override
  String get autoSync => 'مزامنة تلقائية';

  @override
  String get strapReady => 'جاهز للاتصال';

  @override
  String get connectSensor => 'توصيل المستشعر';

  @override
  String foundStraps(int count) {
    return 'أجهزة BLE التي تم العثور عليها ($count)';
  }

  @override
  String get liveSignal => 'إشارة مباشرة';

  @override
  String get bleHr => 'BLE HR';

  @override
  String signalDbm(int dbm) {
    return '$dbm dBm';
  }

  @override
  String strapId(String id) {
    return 'المعرّف: $id';
  }

  @override
  String get autoConnectTitle => 'اتصال تلقائي';

  @override
  String get autoConnectBody => 'توصيل الحزام المعروف تلقائيًا عند بدء التطبيق';

  @override
  String get strapInstructionsTitle => 'تعليمات المستشعر';

  @override
  String get strapInstructionsBody =>
      'لقياس أدق، بلّل أقطاب الحزام بالماء وثبّت المستشعر أسفل الصدر مباشرة.';

  @override
  String get strapInstructionsSupport =>
      'يدعم التطبيق مستشعرات Bluetooth Low Energy (BLE) القياسية بملف Heart Rate.';

  @override
  String get strapFooterProfile => 'ملف Heart Rate القياسي';

  @override
  String get savedStrapWaiting => 'بانتظار الإشارة';

  @override
  String get savedStrapName => 'حزام محفوظ';

  @override
  String get connectedDevices => 'الأجهزة المتصلة';

  @override
  String get addDevice => 'إضافة جهاز';

  @override
  String get deviceConnected => 'متصل';

  @override
  String get strengthSetupTitle => 'إعداد تدريب القوة';

  @override
  String get strengthSets => 'مجموعات';

  @override
  String get strengthSetNow => 'عمل';

  @override
  String get strengthDoneSets => 'مجموعات مكتملة';

  @override
  String get strengthReps => '3-5 تكرارات';

  @override
  String get restBetweenSets => 'راحة بين المجموعات';

  @override
  String strengthSetOf(int current, int total) {
    return 'مجموعة $current من $total';
  }

  @override
  String pauseAfterSet(int set) {
    return 'استراحة بعد المجموعة $set';
  }

  @override
  String prepareSet(int set) {
    return 'استعد للمجموعة $set';
  }

  @override
  String get doneSet => 'المجموعة اكتملت';

  @override
  String get skipRest => 'تخطي الراحة';

  @override
  String get strengthCooldown => 'تهدئة';

  @override
  String get strengthWarmupTitle => 'إحماء';

  @override
  String get strengthWarmupIntro =>
      'قبل المجموعات العاملة، قم بالإحماء بهذه الأوزان.';

  @override
  String get strengthWarmupRestHint =>
      'استرح دقيقة إلى دقيقتين بين مجموعات الإحماء.';

  @override
  String strengthWarmupPlannedLoad(String unit) {
    return 'الحمل العامل المخطط ($unit)';
  }

  @override
  String get strengthWarmupPlannedHint =>
      'من الجلسة السابقة أو الخطة. غيّره إن كان الحمل اليوم مختلفًا.';

  @override
  String strengthWarmupSetEmpty(int reps) {
    return '$reps × بوزن الجسم';
  }

  @override
  String strengthWarmupSetWeighted(int reps, String load) {
    return '$reps × $load';
  }

  @override
  String get strengthWarmupStart => 'ابدأ المجموعات العاملة';

  @override
  String get weightsTitle => 'الأوزان';

  @override
  String get weightsHint => 'اكتب الوزن والتكرارات في كل مجموعة.';

  @override
  String get setRepsMark => 'تكرار';

  @override
  String get weightUnit => 'كغ';

  @override
  String get saveWeights => 'حفظ الأوزان';

  @override
  String get keyboardDone => 'تم';

  @override
  String exerciseWeightLine(int index, String weight) {
    return 'التمرين $index: $weight';
  }

  @override
  String strengthSetArrow(int from, int to) {
    return 'مجموعة $from → $to';
  }

  @override
  String get cardioActivity => 'النشاط';

  @override
  String get cardioAirBike => 'دراجة هوائية';

  @override
  String get cardioSkiErg => 'SkiErg';

  @override
  String get cardioRowing => 'تجديف';

  @override
  String get cardioRunning => 'جري';

  @override
  String get cardioBike => 'دراجة';

  @override
  String get cardioJumpRope => 'نط الحبل';

  @override
  String get units => 'الوحدات';

  @override
  String get metric => 'متري';

  @override
  String get imperial => 'إمبراطوري';

  @override
  String onboardingWeight(String unit) {
    return 'الوزن ($unit)';
  }

  @override
  String onboardingWeightRange(int min, int max, String unit) {
    return 'أدخل وزنًا من $min إلى $max $unit.';
  }

  @override
  String caloriesValue(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get historyCalories => 'السعرات';

  @override
  String get chartFullScreen => 'ملء الشاشة';

  @override
  String get chartClose => 'إغلاق';

  @override
  String get detailHeartCourse => 'معدل النبض';

  @override
  String get detailZones => 'توزيع المناطق';

  @override
  String get detailReps => 'التكرارات';

  @override
  String get historyEditRepetitions => 'تعديل التكرارات';

  @override
  String get historyEditWeights => 'تعديل الأوزان';

  @override
  String get detailOutput => 'الحجم';

  @override
  String get detailOutputHint => 'تكرارات الدقيقة × EMOM';

  @override
  String get detailStrengthVolumeHint => 'الوزن × التكرارات';

  @override
  String get detailDuration => 'المدة';

  @override
  String get detailMaxHeart => 'أقصى نبض';

  @override
  String detailZoneRange(int zone, int low, int high) {
    return 'Z$zone ($low–$high)';
  }

  @override
  String get pagesSection => 'Pages';

  @override
  String get paywallPage => 'Paywall';

  @override
  String get paywallTitle => 'افتح بريميوم';

  @override
  String get paywallBenefitAds => 'بدون إعلانات';

  @override
  String get paywallBenefitHistory => 'سجل التدريب كاملاً';

  @override
  String get paywallBenefitStats => 'رسوم وإحصاءات تحسن الأداء';

  @override
  String get paywallBenefitTypes => 'كل أنواع التدريب مفتوحة';

  @override
  String get paywallMonthly => 'شهري';

  @override
  String get paywallYearly => 'سنوي';

  @override
  String get paywallLifetime => 'مدى الحياة';

  @override
  String get paywallPerMonth => 'في الشهر';

  @override
  String get paywallPerYear => 'في السنة';

  @override
  String get paywallOnce => 'دفعة واحدة';

  @override
  String get paywallOrDivider => '— أو —';

  @override
  String get paywallTopChoice => 'الخيار الأفضل';

  @override
  String get paywallPlanBeginner => 'مبتدئ';

  @override
  String get paywallPlanBeginnerDescription =>
      'قبل أول تكرار سليم. يوصلك البرنامج إلى أول عقلة وأول غطس.';

  @override
  String get paywallPlanAdvanced => 'متقدم';

  @override
  String get paywallPlanAdvancedDescription =>
      'لديك أولى التكرارات بالفعل. يطيل البرنامج مجموعاتك العاملة.';

  @override
  String get paywallPlanPro => 'Pro';

  @override
  String get paywallPlanProDescription =>
      'تستطيع إكمال المجموعة. حجم التدريب والتعب وذروة الأداء.';

  @override
  String get paywallSubscriptionMonthly => 'بريميوم شهري';

  @override
  String get paywallSubscriptionYearly => 'بريميوم سنوي';

  @override
  String get paywallPriceUnavailable => 'غير متاح';

  @override
  String paywallYearlyUpsell(String difference) {
    return 'مقابل $difference إضافية تحصل على برنامج «مبتدئ» وبريميوم مدى الحياة.';
  }

  @override
  String get paywallPriceSuffixOnce => '/ دفعة واحدة';

  @override
  String get paywallPriceSuffixMonth => '/ شهر';

  @override
  String get paywallPriceSuffixYear => '/ سنة';

  @override
  String get paywallContinue => 'متابعة';

  @override
  String get paywallSkip => 'تخطي';

  @override
  String get paywallClose => 'إغلاق';

  @override
  String get paywallBenefitLibrary => 'مكتبة تدريبات بإعداداتك الخاصة';

  @override
  String get paywallSectionPlans => 'برامج التدريب';

  @override
  String get paywallSectionUpgrades => 'الترقيات';

  @override
  String get paywallSectionSubscription => 'الاشتراك';

  @override
  String get paywallWebPurchaseTitle => 'هل اشتريت على الويب من قبل؟';

  @override
  String get paywallRestorePurchases => 'استعادة المشتريات';

  @override
  String get paywallRestorePurchasesHint =>
      'يستعيد مشتريات App Store وGoogle Play بعد ربط الدفع داخل التطبيق.';

  @override
  String get paywallPurchaseSoon => 'الشراء داخل التطبيق قريبًا.';

  @override
  String get paywallSelectProduct => 'اختر برنامجًا أو اشتراكًا أولًا.';

  @override
  String get paywallStoreUnavailable =>
      'الشراء داخل التطبيق غير متاح على هذا الجهاز.';

  @override
  String get paywallPurchaseSuccess => 'تم التحقق من الشراء. تم فتح بريميوم.';

  @override
  String get paywallPurchaseFailed => 'تعذر إتمام الشراء.';

  @override
  String get paywallPurchaseTimeout =>
      'انتهت مهلة الشراء. حاول مجددًا أو استعد مشترياتك.';

  @override
  String get paywallRestoreSuccess => 'تمت استعادة المشتريات.';

  @override
  String get paywallActivateAccess => 'تفعيل الوصول';

  @override
  String get paywallActivateAccessSubtitle =>
      'هل دفعت على fitness.petrixon.com أو في Google Play؟ سجّل الدخول ببريدك الإلكتروني لنحمّل مشتريات الويب ونستعيد مشتريات التطبيق.';

  @override
  String get paywallActivateSuccess => 'تم تفعيل الوصول. تم فتح بريميوم.';

  @override
  String get paywallActivateNothingFound =>
      'لم نجد عملية شراء لهذا الحساب. استخدم البريد الذي دفعت به على الويب، أو حساب Google على هذا الهاتف لمشتريات Play.';

  @override
  String get paywallActivateStoreError =>
      'تعذر التحقق من مشتريات التطبيق. حاول مجددًا.';

  @override
  String get paywallActivateWebOnlyHint =>
      'سجّل الدخول بالبريد الذي استخدمته على fitness.petrixon.com. تتطلب الاستعادة داخل التطبيق Google Play على Android.';

  @override
  String get paywallPurchaseLinkedElsewhere =>
      'عملية الشراء هذه في Google Play مرتبطة بحساب Petrik Fitness آخر. سجّل الدخول بذلك البريد أو تواصل مع الدعم.';

  @override
  String get paywallSubscriptionLegal =>
      'تتجدد الاشتراكات تلقائيًا. يمكنك الإلغاء في أي وقت من إعدادات حسابك في App Store أو Google Play.';

  @override
  String get paywallCatalogRetry => 'تعذر تحميل العروض. اضغط لإعادة المحاولة.';

  @override
  String get accountSection => 'الحساب';

  @override
  String get continueWithEmail => 'المتابعة بالبريد';

  @override
  String get continueWithoutAccount => 'المتابعة دون تسجيل الدخول';

  @override
  String get welcomeTitle => 'Petrik Fitness';

  @override
  String get welcomeBody => 'لنكن أكثر صحة وأسرع وأقوى';

  @override
  String get guestDataWarning =>
      'دون حساب تبقى التدريبات على هذا الهاتف. حذف التطبيق أو فقدان الهاتف قد يمسحها. يمكنك تسجيل الدخول والمزامنة لاحقًا.';

  @override
  String get emailContinueBody => 'أدخل بريدك. سنرسل رمزًا من ستة أرقام.';

  @override
  String get guestUsingTitle => 'هذا الهاتف بلا حساب';

  @override
  String get guestUsingBody =>
      'التدريبات والإعدادات على هذا الهاتف غير محفوظة في حساب. سجّل الدخول عندما تريدها على هواتفك الأخرى.';

  @override
  String get signInToSync => 'تسجيل الدخول والمزامنة';

  @override
  String get syncSection => 'المزامنة';

  @override
  String get syncSynced => 'تمت المزامنة';

  @override
  String get syncPending => 'بانتظار المزامنة';

  @override
  String get syncFailed =>
      'لم تكتمل المزامنة. النسخة على الهاتف ما زالت موجودة.';

  @override
  String get syncLocal => 'على هذا الهاتف فقط';

  @override
  String get foundProfileTitle => 'وجدنا ملفًا موجودًا';

  @override
  String get foundProfileBody =>
      'هذا الحساب يحتوي بالفعل على إعدادات شخصية. أيها تريد أن تستخدم؟';

  @override
  String get profileChoiceNote => 'هذا الاختيار لا يغيّر سجل التدريبات.';

  @override
  String get useAccountSettings => 'استخدام إعدادات الحساب';

  @override
  String get usePhoneSettings => 'استخدام إعدادات هذا الهاتف';

  @override
  String get noProfileYet => 'لا يوجد ملف بعد';

  @override
  String get historyChoiceTitle => 'ماذا تريد أن تفعل بسجل تدريباتك؟';

  @override
  String get useAccountHistory => 'استخدام السجل من حسابي';

  @override
  String get usePhoneHistory => 'استخدام السجل من هذا الهاتف';

  @override
  String get mergeHistory => 'دمج السجلين';

  @override
  String get mergeRecommended => 'موصى به';

  @override
  String get historyReplaceWarning =>
      'هذا يستبدل السجل المستخدم حاليًا في الحساب. تبقى نسخة الحساب محفوظة ويمكن استعادتها.';

  @override
  String get historyAccountBody =>
      'يبقى سجل الحساب. التدريبات الموجودة فقط على هذا الهاتف تبقى عليه ولا تُرفع.';

  @override
  String get historyPhoneBody => 'يصبح سجل الهاتف هو سجل الحساب.';

  @override
  String get historyMergeBody =>
      'تُحفظ كل التدريبات والنتائج والتواريخ والأرقام. التدريب الموجود في الطرفين يُحفظ مرة واحدة.';

  @override
  String get confirmHistory => 'استبدال سجل الحساب';

  @override
  String historySessions(int count) {
    return '$count تدريبات';
  }

  @override
  String historyRange(String summary, String from, String to) {
    return '$summary, $from – $to';
  }

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'حذف هذا الحساب؟';

  @override
  String get deleteAccountBody =>
      'يخرج هذا الهاتف من الحساب. ستفقد سجل التدريبات، وبيانات البدء (العمر والجنس والوزن ونبض الراحة والمعايير) وإعدادات التدريب المحفوظة للحساب.';

  @override
  String get deleteAccountPurchase =>
      'برنامج التدريب المشترى يبقى. يمكنك تسجيل الدخول بالبريد نفسه في أي وقت وإعادة التطبيق إلى Premium.';

  @override
  String get deleteAccountConfirm => 'حذف الحساب';

  @override
  String get couldNotSyncTitle => 'تعذرت المزامنة';

  @override
  String get couldNotSyncBody =>
      'تدريبات هذا الهاتف وإعداداته ما زالت موجودة. أعد المحاولة عندما تكون متصلًا.';

  @override
  String get tryAgain => 'إعادة المحاولة';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signingInProgress => 'جارٍ تسجيل الدخول ومزامنة بياناتك…';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get alreadyPurchased => 'لدي برنامج تدريب مشترى';

  @override
  String get unlockPurchase => 'لدي برنامج تدريب بالفعل';

  @override
  String get unlockPurchaseBody =>
      'هل تمتلك برنامج تدريب مشترى؟ أكّد البريد الذي دفعت به وسيُفتح بريميوم.';

  @override
  String get email => 'البريد';

  @override
  String get verificationCode => 'رمز التحقق';

  @override
  String get pasteCode => 'لصق الرمز';

  @override
  String get resendCode => 'إرسال رمز جديد';

  @override
  String resendIn(int seconds) {
    return 'رمز جديد خلال $seconds ث';
  }

  @override
  String get wrongCode => 'البريد أو كلمة المرور أو الرمز غير صحيح.';

  @override
  String get expiredCode => 'انتهت صلاحية الرمز.';

  @override
  String get tooManyAttempts => 'محاولات كثيرة. اطلب رمزاً جديداً.';

  @override
  String get rateLimited => 'طلبات كثيرة. انتظر قليلاً.';

  @override
  String get linkConflict => 'هذا البريد مرتبط بحساب آخر.';

  @override
  String get authUnavailable => 'تسجيل الدخول غير متاح الآن.';

  @override
  String get invalidAuth =>
      'تحقق من البريد واستخدم كلمة مرور من 10 أحرف على الأقل.';

  @override
  String get premiumOn => 'بريميوم مفعّل';

  @override
  String get premiumOff => 'بريميوم غير مفعّل';

  @override
  String get premiumUnlockedTitle => 'تم فتح بريميوم';

  @override
  String get premiumUnlockedBody =>
      'هذا البريد يتضمن بريميوم. التطبيق مفتوح بالكامل.';

  @override
  String get premiumMissingTitle => 'لا يوجد بريميوم على هذا البريد';

  @override
  String get premiumMissingBody =>
      'هذا البريد ليس لديه شراء يفتح بريميوم. الحساب يبقى مسجّل الدخول.';

  @override
  String get premiumTryAnotherEmail => 'استخدام بريد آخر';

  @override
  String get premiumBuy => 'شراء بريميوم';

  @override
  String get noPrograms => 'لا توجد برامج تدريب مشتراة بعد';

  @override
  String get myPrograms => 'برامج التدريب';

  @override
  String get purchasedPlans => 'برامجك';

  @override
  String get choosePlan => 'اختر البرنامج';

  @override
  String get myPlansActivate => 'تفعيل';

  @override
  String get myPlansActive => 'نشط';

  @override
  String get myPlansGetPlan => 'احصل على البرنامج';

  @override
  String get myPlansOpenPlan => 'فتح البرنامج';

  @override
  String get myPlansBrowseHint => 'تصفّح البرامج وفعّل ما تملكه';

  @override
  String get myPlansActivated => 'هذا البرنامج نشط الآن.';

  @override
  String get downloadFailed => 'تعذر تحميل برنامج التدريب.';

  @override
  String get sessions => 'الجلسات';

  @override
  String get thisPhone => 'هذا الهاتف';

  @override
  String get revokeSession => 'خروج';

  @override
  String get signOutEverywhere => 'خروج من كل الأجهزة';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutUnsavedTitle => 'التغييرات غير محفوظة في حسابك';

  @override
  String get signOutUnsavedBody =>
      'تعذّر إرسال خطة التدريب أو قيمها. تحقق من اتصالك بالإنترنت. إذا سجّلت الخروج الآن فستفقد هذه التغييرات.';

  @override
  String get legalSection => 'قانوني';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfUse => 'شروط الاستخدام';

  @override
  String get tabProgression => 'التقدم';

  @override
  String get appBarProgression => 'التقدم';

  @override
  String get progressionEmpty =>
      'ابدأ التدريب. تظهر بيانات التقدم بعد إنهاء تدريبين على الأقل.';

  @override
  String progressionStrengthHint(String unit) {
    return '$unit × التكرارات';
  }

  @override
  String get progressionRepetitions => 'التكرارات';

  @override
  String get progressionTime => 'الوقت';

  @override
  String get performancePrevious => 'التدريب السابق';

  @override
  String get performanceCurrent => 'هذا التدريب';

  @override
  String get progressionPerformance => 'الأداء';

  @override
  String get progressionPerformanceHint =>
      'ذروة النبض وانخفاضه خلال 60 ثانية. في EMOM حتى الدقيقة التالية.';

  @override
  String get progressionPeak => 'الذروة';

  @override
  String get progressionDrop => 'الانخفاض';

  @override
  String get chartExercise => 'التمرين';

  @override
  String get chartDifference => 'الفرق';

  @override
  String get chartOfMaximum => 'من الحد الأقصى';

  @override
  String get chartZone => 'المنطقة';

  @override
  String get cardioSetupTitle => 'إعداد الكارديو';

  @override
  String get cardioSetupType => 'النوع';

  @override
  String get cardioSprint => 'سرعة';

  @override
  String get cardioSteady => 'تمبو';

  @override
  String get cardioZoneTab => 'المنطقة 2';

  @override
  String get cardioWindow => 'النافذة';

  @override
  String get cardioEvery => 'كل';

  @override
  String get cardioZoneDuration => 'المدة';

  @override
  String cardioMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String cardioSprintSummary(String rest, int rounds) {
    return '10 ث سرعة · $rest راحة · $rounds جولات';
  }

  @override
  String cardioSteadySummary(String rest, int rounds) {
    return '$rest راحة · $rounds جولات';
  }

  @override
  String get cardioEasyPace => 'إيقاع سهل';

  @override
  String cardioEasyMark(String time) {
    return '$time سهل';
  }

  @override
  String get cardioSprintMark => '10 ث\nسرعة';

  @override
  String cardioSprintLap(int seconds) {
    return '${seconds}s سرعة';
  }

  @override
  String cardioTempoLap(int seconds) {
    return '${seconds}s قوي';
  }

  @override
  String get cardioSprintHint =>
      'تبدأ بسهولة. سرعة 5-10 ث في نهاية النافذة. النافذة من 3:00 إلى 1:00. أنت تختار عدد الجولات.';

  @override
  String get cardioSteadyHint =>
      'تبدأ بسهولة. 15–30 ث عند 70–80٪ في نهاية كل نافذة، كل 1:30 إلى 3:00. نحو 30 د.';

  @override
  String get cardioZoneHint =>
      '30–60 دقيقة في المنطقة 2. استشفاء بلا هدف تقدم.';

  @override
  String get cardioSprintSession => 'فترات السرعة';

  @override
  String get cardioSteadySession => 'تمبو 70–80%';

  @override
  String get progressionHeart => 'النبض';

  @override
  String get progressionMeanPeak => 'متوسط الذروة BPM';

  @override
  String get progressionAfterMinute => 'بعد 1 د';

  @override
  String get progressionBeforeMinute => 'قبل الدقيقة';

  @override
  String get personalizedPlanTitle => 'خطة مخصّصة';

  @override
  String get personalizedPlanIntro =>
      'أدخل نتائج الاختبارات وستُحسب الجداول أدناه من جديد فورًا. الأرقام في الحقول مجرد مثال.';

  @override
  String get programSetPlan => 'إعداد الخطة';

  @override
  String get programSetConfirm => 'تأكيد';

  @override
  String get programSetEndsPrevious =>
      'ستنتهي خطتك السابقة. تبقى التدريبات التي أنجزتها في السجل.';

  @override
  String get programSetStrengthOnly =>
      'تبدأ الخطة بمرحلة القوة: يُضبط تدريب القوة فقط وتبقى التدريبات الأخرى كما هي.';

  @override
  String get programSetOverwrites =>
      'تبدأ الخطة من الأسبوع 1 وتستبدل إعدادات التدريبات الحالية.';

  @override
  String get programLength => 'مدة الإعداد (بالأشهر)';

  @override
  String get programLengthLong => '4+';

  @override
  String get programTotalMonths => 'إجمالي الأشهر';

  @override
  String get programDiscipline => 'الفئة';

  @override
  String get programMaxStrength => 'القوة القصوى';

  @override
  String get programMaxMode => 'أُدخل الأوزان القصوى كـ';

  @override
  String get programMaxModeOneRepMax => '1RM (تقديري)';

  @override
  String get programMaxModeTest => 'اختبار 3–5RM';

  @override
  String get programLiftPullUp => 'عقلة، وزن إضافي (كغ)';

  @override
  String get programLiftDip => 'غطس، وزن إضافي (كغ)';

  @override
  String get programLiftDeadlift => 'رفعة ميتة (كغ)';

  @override
  String get programLiftSquat => 'قرفصاء (كغ)';

  @override
  String get programTestRepetitions => 'التكرارات';

  @override
  String programEstimatedOneRepMax(String weight) {
    return '1RM ≈ $weight كغ';
  }

  @override
  String get programEnduranceTests => 'اختبارات تحمل القوة (تكرارات)';

  @override
  String get programEnduranceTestsNote =>
      'من نتيجة الاختبار تُحسب بداية EMOM، أي التكرارات في الدقيقة. يمكنك تغييرها بأيقونة القلم. إذا لم تستطع الحفاظ عليها 5 دقائق في EMOM التجريبي، فاخفضها.';

  @override
  String get programTestOneSet => 'الأقصى في مجموعة واحدة';

  @override
  String get programTestOneSetMinute => 'الأقصى في مجموعة، حتى دقيقة';

  @override
  String get programTestOneMinute => 'الأقصى في دقيقة واحدة';

  @override
  String get programEmomStart => 'بداية EMOM';

  @override
  String get programStartRestore => 'استعادة العدد المحسوب';

  @override
  String get programStartEdit => 'تغيير العدد المحسوب';

  @override
  String programEmomFormulaCapped(int test, int divisor, int maximum) {
    return '$test ÷ $divisor، بحد أقصى $maximum';
  }

  @override
  String get programByFeelHint => 'في الفضي والبرونزي حسب أدائك.';

  @override
  String programFieldRange(int min, int max) {
    return '$min–$max';
  }

  @override
  String programPhaseNote(int total, int strength) {
    String _temp0 = intl.Intl.pluralLogic(
      strength,
      locale: localeName,
      other: '$strength أسبوع',
      many: '$strength أسبوعًا',
      few: '$strength أسابيع',
      two: 'أسبوعان',
      one: 'أسبوع واحد',
    );
    return 'عندما يكون عدد أسابيع الإعداد $total، يبدأ بمرحلة قوة مع كارديو خفيف: $_temp0. ثم تأتي 12 أسبوعًا من الخطة المركّبة. يغطي جدول القوة الإعداد كله، وتغطي الجداول الأخرى آخر 12 أسبوعًا.';
  }

  @override
  String get programTablesNote =>
      'الجداول إرشادية. إذا لم تستطع زيادة الحمل في أحد الأسابيع، فثبّته من ذلك الأسبوع أو عد إلى المستوى السابق وحافظ عليه. أثناء التثبيت حافظ على الشدة حتى مع مجموعات أو تكرارات أقل.';

  @override
  String get programWeek => 'الأسبوع';

  @override
  String get programPhase => 'المرحلة';

  @override
  String get programPhaseStrength => 'قوة';

  @override
  String get programPhaseComplex => 'مركّبة';

  @override
  String get programStrengthTitle => 'تدريب القوة';

  @override
  String get programStrengthPullUp => 'عقلة (وزن إضافي)';

  @override
  String get programStrengthDip => 'غطس (وزن إضافي)';

  @override
  String get programStrengthDeadlift => 'رفعة ميتة';

  @override
  String get programStrengthSquat => 'قرفصاء';

  @override
  String get programSets => 'المجموعات × التكرارات';

  @override
  String get programSetsRegular => '3–5 × 3–5';

  @override
  String get programSetsDeload => '2 × 3–5 (تخفيف الحمل)';

  @override
  String programKg(String weight) {
    return '$weight كغ';
  }

  @override
  String get programStrengthNote =>
      'استرح 3 دقائق بين المجموعات. زد الوزن فقط عندما تكون كل المجموعات سليمة تقنيًا، وإلا فابقَ على الوزن نفسه. الهدف نحو 90% من 1RM ولا يتجاوزه الوزن.';

  @override
  String get programEmomTitle => 'EMOM';

  @override
  String get programEmomTargets => 'التكرارات في الدقيقة';

  @override
  String programEmomTarget(String exercise, int repetitions) {
    return '$exercise: $repetitions';
  }

  @override
  String programEmomTargetByFeel(String exercise) {
    return '$exercise: حسب أدائك';
  }

  @override
  String get programEmomBlock => 'مدة البلوك لكل تمرين';

  @override
  String get programEmomTotal => 'الإجمالي';

  @override
  String programMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String get programEmomChange => 'ما الذي تغيّر';

  @override
  String get programEmomStartWeek => 'البداية';

  @override
  String get programEmomLongerBlock => 'البلوك أطول بدقيقة، والتكرارات نفسها';

  @override
  String get programEmomMoreRepetitions => 'تكرارات أكثر، والبلوك نفسه';

  @override
  String programEmomAddedExercise(String change) {
    return '$change؛ مع تمرين إضافي';
  }

  @override
  String get programEmomNote =>
      'يستخدم EMOM كل أسبوع تمارين المحاكاة نفسها. ابذل أقصى جهدك في الدقيقة الأخيرة من كل بلوك. يزداد في الأسبوع شيء واحد فقط: البلوك أو التكرارات. إذا لم تستطع الزيادة، فابقَ على أرقام الأسبوع السابق.';

  @override
  String get programExercise => 'التمرين';

  @override
  String get programLoad => 'الحمل';

  @override
  String get programLastMinute => 'الدقيقة الأخيرة من البلوك';

  @override
  String get programLoadBodyWeight => 'وزن الجسم';

  @override
  String programLoadPlate(int weight) {
    return 'قرص $weight كغ';
  }

  @override
  String programLoadKettlebell(int weight) {
    return 'كيتل بل $weight كغ';
  }

  @override
  String programLoadBarbell(int weight) {
    return 'بار $weight كغ';
  }

  @override
  String get programLoadLevelRules => 'حسب قواعد المستوى';

  @override
  String get programLastMinuteMaximum => 'الحد الأقصى';

  @override
  String get programLastMinuteDip => 'أضف 5–10 أو أكثر';

  @override
  String get programLastMinuteLegRaise => 'أضف 5–10';

  @override
  String get programLastMinuteSquat => '30 ثانية بأقصى جهد';

  @override
  String get programLastMinuteLunge => 'أضف 4–6';

  @override
  String get programSimulationTitle => 'المحاكاة';

  @override
  String get programExerciseCount => 'عدد التمارين';

  @override
  String get programExercises => 'الترتيب';

  @override
  String get programWorkAndRest => 'العمل والراحة';

  @override
  String get programSimulationNote =>
      'إذا لم تستطع الخطوة التالية في الوقت أو عدد التمارين، فكرّر الأسبوع السابق وحافظ عليه.';

  @override
  String get programSimulationLevelNote =>
      'يستخدم المستويان الفضي والبرونزي تمارين وأوزانًا مختلفة عن الذهبي. الشروط الدقيقة في قواعد IFBB الرسمية (الملحق B).';

  @override
  String get programSpeedFitTitle => 'SpeedFIT';

  @override
  String programSpeedFitAttempt(int number) {
    return 'المحاولة $number';
  }

  @override
  String programSpeedFitAttemptRepetitions(int number, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تكرار',
      many: '$count تكرارًا',
      few: '$count تكرارات',
      two: 'تكراران',
      one: 'تكرار واحد',
    );
    return 'المحاولة $number: $_temp0';
  }

  @override
  String get programSpeedFitNote =>
      'ثلاث محاولات مع راحة 3–5 دقائق. الرقم هو التكرارات في كل من المحطات الثلاث (بيربي، عقلة، اندفاع). إذا لم تستطع أكثر، فابقَ على رقم الأسبوع السابق.';

  @override
  String get programSprintTitle => 'فترات السرعة (15 دقيقة بعد تدريب القوة)';

  @override
  String get programSprintNote =>
      'إذا لم تستطع نافذة أقصر، فابقَ على النافذة التي تقدر عليها وحافظ عليها.';

  @override
  String get programTempoTitle => 'فترات متوسطة الشدة (30 دقيقة بعد EMOM)';

  @override
  String get programTempoNote =>
      'إذا لم تستطع عملًا أطول أو نافذة أقصر، فابقَ على مستوى الأسبوع السابق.';

  @override
  String get programWindow => 'النافذة';

  @override
  String get programWork => 'العمل';

  @override
  String programSprintWork(int seconds) {
    return '$seconds ث بأقصى جهد';
  }

  @override
  String programTempoWork(int seconds) {
    return '$seconds ث بشدة 70–80%';
  }

  @override
  String get programRest => 'الراحة';

  @override
  String get programCount => 'العدد';

  @override
  String homePlanWeek(int week, int total) {
    return 'الأسبوع $week من $total';
  }

  @override
  String homePlanTotal(int done, int total) {
    return 'التدريبات: $done من $total';
  }

  @override
  String homePlanWeekDone(int done, int total) {
    return 'أُنجز $done من $total';
  }

  @override
  String get homePlanWhole => 'الخطة كاملة';

  @override
  String get homePlanThisWeek => 'هذا الأسبوع';

  @override
  String homePlanStarts(String date) {
    return 'تبدأ في $date';
  }

  @override
  String homePlanToday(String date) {
    return 'اليوم، $date';
  }

  @override
  String get homePlanDone => 'مكتمل';

  @override
  String get homePlanMissed => 'فائت';

  @override
  String get homePlanPartly => 'مكتمل جزئيًا';

  @override
  String homePlanPartsDone(int done, int total) {
    return '$done من $total';
  }

  @override
  String homePlanParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جزء',
      many: '$count جزءًا',
      few: '$count أجزاء',
      two: 'جزءان',
      one: 'جزء واحد',
    );
    return '$_temp0';
  }

  @override
  String homePlanExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تمرين',
      many: '$count تمرينًا',
      few: '$count تمارين',
      two: 'تمرينان',
      one: 'تمرين واحد',
    );
    return '$_temp0';
  }

  @override
  String get homePlanStartTraining => 'ابدأ التدريب';

  @override
  String get homePlanMove => 'نقل إلى يوم آخر';

  @override
  String get homePlanMoveHint => 'يتبادل اليومان مكانيهما، في هذا الأسبوع فقط.';

  @override
  String get homePlanMoveNone => 'لم يبقَ في هذا الأسبوع يوم يمكن النقل إليه.';

  @override
  String get homePlanMenu => 'خيارات الخطة';

  @override
  String get homePlanCalendar => 'عرض تقويم التدريب';

  @override
  String get homePlanEditDays => 'تغيير أيام التدريب';

  @override
  String get homePlanEnd => 'إنهاء الخطة';

  @override
  String get homePlanEndBody =>
      'تختفي الخطة من الشاشة الرئيسية. تبقى التدريبات التي أنجزتها في السجل.';

  @override
  String get homePlanFinished => 'اكتملت الخطة';

  @override
  String homePlanFinishedBody(int done, int total) {
    return 'أنجزت $done من $total من التدريبات. اختم بالاختبار النهائي، ثم أعدّ خطة جديدة.';
  }

  @override
  String get homePlanNewPhase => 'شكل جديد للخطة';

  @override
  String get homePlanChooseDays => 'اختيار أيام التدريب';

  @override
  String get homePlanCreate => 'أنشئ خطتك المخصّصة';

  @override
  String get homePlanCreateBody =>
      'أدخل نتائج اختباراتك وسيخطط التطبيق تدريباتك وأوزانك أسبوعًا بأسبوع. يشرح برنامج التدريب سبب بناء الخطة بهذا الشكل.';

  @override
  String get homePlanCreateAction => 'إنشاء الخطة';

  @override
  String get programContinueReading => 'متابعة القراءة';

  @override
  String get programStartReading => 'بدء القراءة';

  @override
  String get programGroupQuickStart => 'البداية السريعة';

  @override
  String get programGroupMethod => 'المنهجية';

  @override
  String get programGroupChapters => 'الفصول';

  @override
  String get programGroupAppendices => 'الملاحق';

  @override
  String get programUnderMinute => 'أقل من دقيقة';

  @override
  String get programPartRead => 'مقروء';

  @override
  String programPartsRead(int done, int total) {
    return 'قُرئ $done من $total';
  }

  @override
  String get programBackToContents => 'العودة إلى المحتويات';

  @override
  String get homePlanRead => 'قراءة برنامج التدريب';

  @override
  String get homeTutorialReplay => 'كيف تبدأ';

  @override
  String get homeTutorialRead => 'اقرأ برنامج التدريب أولًا';

  @override
  String get homeTutorialCreate => 'ثم أنشئ خطتك المخصّصة';

  @override
  String homePlanPartDone(String training) {
    return 'تم: $training';
  }

  @override
  String homePlanNextToday(String training) {
    return 'التالي في خطة اليوم: $training';
  }

  @override
  String get homePlanBackHome => 'العودة إلى الرئيسية';

  @override
  String get homePlanAllTrainings => 'كل التدريبات';

  @override
  String get programPhaseTitleStrength => 'مرحلة القوة';

  @override
  String get programPhaseTitleComplex => 'المرحلة المركّبة';

  @override
  String get programPhaseTitleFinalMonth => 'الشهر الأخير';

  @override
  String get programPhaseStrengthStart =>
      'ثلاثة تدريبات قوة أسبوعيًا وبينها كارديو خفيف.';

  @override
  String get programPhaseComplexStart =>
      'تنتقل الخطة إلى الجزء التالي. يجمع أسبوعه بين القوة وEMOM ومحاكاة المنافسة، لذلك يختلف توزيع الأيام.';

  @override
  String get programPhaseFinalMonthStart =>
      'تنتقل الخطة إلى جزئها الأخير. في الأسابيع الأربعة الأخيرة محاكاتان أسبوعيًا ولا يوجد يوم راحة، لذلك يختلف توزيع الأيام.';

  @override
  String get programDaysTitle => 'أيام التدريب';

  @override
  String get programTutorialReplay => 'كيفية تعديل الأيام';

  @override
  String get programTutorialTurn => 'أدر العجلة لتحريك الأسبوع كله';

  @override
  String get programTutorialSwap => 'اسحب يومًا فوق آخر ليتبادلا المكان';

  @override
  String get programTutorialRest =>
      'اضغط على الكارديو الخفيف لتحويله إلى يوم راحة';

  @override
  String get programTutorialNext => 'التالي';

  @override
  String get programTutorialDone => 'فهمت';

  @override
  String get programTutorialSkip => 'تخطي';

  @override
  String programDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تدريب أسبوعيًا',
      many: '$count تدريبًا أسبوعيًا',
      few: '$count تدريبات أسبوعيًا',
      two: 'تدريبان أسبوعيًا',
      one: 'تدريب واحد أسبوعيًا',
    );
    return '$_temp0';
  }

  @override
  String get programDaysRotate => 'عجلة لتحريك التدريبات';

  @override
  String get programDaysReset => 'استعادة الافتراضي';

  @override
  String get programDaysRecovery =>
      'تتوالى الأيام الشاقة أكثر مما توصي به الخطة. اترك بينها يومًا أخف إن استطعت.';

  @override
  String get programDaysOverview => 'محتوى الأسبوع';

  @override
  String get programDaysStart => 'بداية الخطة';

  @override
  String get programDaysEnd => 'نهاية الخطة';

  @override
  String get programDaysChangeEnd => 'تغيير تاريخ النهاية';

  @override
  String programPeriod(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks أسبوع',
      many: '$weeks أسبوعًا',
      few: '$weeks أسابيع',
      two: 'أسبوعان',
      one: 'أسبوع واحد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: ' و$days يوم',
      many: ' و$days يومًا',
      few: ' و$days أيام',
      two: ' ويومان',
      one: ' ويوم واحد',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get programCompetition => 'إنه يوم المنافسة';

  @override
  String get programCompetitionHint =>
      'الأيام الأربعة الأخيرة قبله: كارديو خفيف، قوة + سرعة، اختبار بنسبة 90%، ومرونة الحركة + كارديو خفيف.';

  @override
  String get programCompetitionDay => 'يوم المنافسة';

  @override
  String get programPartCompetitionTest => 'اختبار Fitness Challenge';

  @override
  String get programCompetitionTestHint => 'ابذل 90%، وليس أقصى جهدك.';

  @override
  String get programPartMobilityCardio => 'مرونة الحركة + كارديو خفيف';

  @override
  String programZoneDetail(int minutes) {
    return '$minutes د في المنطقة 2';
  }

  @override
  String get programPlanPreview => 'عرض الخطة كاملة';

  @override
  String get programMarkSimulation => 'محاكاة';

  @override
  String get programMarkTest => 'اختبار';

  @override
  String get programMarkCardio => 'كارديو';

  @override
  String get programDaysToday => 'اليوم';

  @override
  String get programMobilityHint => 'ابدأ بتمارين مرونة حركة خفيفة دون إرهاق.';

  @override
  String get programDaysRecalculated =>
      'يُعاد حساب التدريبات من هذا التاريخ وفق النهاية الجديدة، لذلك قد تتغير الأوزان والتكرارات فجأة. تبقى الأسابيع المنتهية كما هي.';

  @override
  String get programDaysValidFrom => 'سارية من';

  @override
  String get programDaysChangeStart => 'تغيير تاريخ البداية';

  @override
  String get programDaysCreate => 'إنشاء الجدول';

  @override
  String get programDaysSave => 'حفظ الجدول';

  @override
  String get programDayRest => 'يوم راحة';

  @override
  String get programPartStrength => 'قوة';

  @override
  String programPartStrengthLetter(String letter) {
    return 'قوة $letter';
  }

  @override
  String get programPartHalfStrength => 'قوة أقصر';

  @override
  String get programPartHalfEmom => 'EMOM أقصر';

  @override
  String get programPartSprint => 'سرعة';

  @override
  String get programPartTempo => 'تمبو 70–80%';

  @override
  String get programPartSimulation => 'محاكاة';

  @override
  String get programPartEasySimulation => 'محاكاة أسهل';

  @override
  String get programPartLightCardio => 'كارديو خفيف';

  @override
  String get programShortTempo => 'تمبو';

  @override
  String get programShortLight => 'خفيف';

  @override
  String programSpeedFitDetail(String repetitions) {
    return '3 محاولات، التكرارات: $repetitions';
  }

  @override
  String programIntervalDetail(int count, int work, String window) {
    return '$count × $work ث كل $window';
  }

  @override
  String programSimulationDetail(String work, String rest) {
    return '$work عمل / $rest راحة';
  }

  @override
  String get programEasySimulationHint => 'تدرّب بجهد أخف واترك احتياطًا.';

  @override
  String get programLightCardioDetail =>
      '30–60 د في المنطقة 2، مع مرونة الحركة أو التأهيل';

  @override
  String programSetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مجموعة',
      many: '$count مجموعة',
      few: '$count مجموعات',
      two: 'مجموعتان',
      one: 'مجموعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String programAccessory(int sets, String exercises) {
    return 'تمارين مساعدة، $sets × 6–10: $exercises';
  }

  @override
  String get programAccessoryA =>
      'سحب من الاستلقاء، ضغط الكتف بالبار، تمرين البطن بوزن';

  @override
  String get programAccessoryB =>
      'ثني البايسبس، غطس على الحلقات، أرجحة الكيتل بل';

  @override
  String get programAccessoryC =>
      'تمرين الضغط، اندفاع بالدامبلز، خطف الكيتل بل';

  @override
  String get programSetNextStep =>
      'في الخطوة التالية توزّع التدريبات على أسبوعك.';

  @override
  String programActive(String date) {
    return 'تبدأ خطتك من $date. ستجدها في الشاشة الرئيسية.';
  }

  @override
  String homePlanGoTo(String training) {
    return 'انتقل إلى: $training';
  }

  @override
  String get programPartCardioSprints => 'سباقات كارديو سريعة';

  @override
  String speedFitAttemptOf(int number, int total) {
    return 'المحاولة $number/$total';
  }

  @override
  String get speedFitNoPulse => 'لم يُسجَّل النبض في هذه المحاولة.';

  @override
  String speedFitFaster(String amount) {
    return 'أسرع بمقدار $amount من المحاولة السابقة';
  }

  @override
  String speedFitSlower(String amount) {
    return 'أبطأ بمقدار $amount من المحاولة السابقة';
  }

  @override
  String get speedFitSameTime => 'نفس زمن المحاولة السابقة';

  @override
  String speedFitDeleteAttempt(int number, int total) {
    return 'حذف المحاولة $number/$total';
  }

  @override
  String get speedFitDeleteAttemptBody =>
      'إزالة هذه المحاولة فقط من الهاتف؟ تبقى المحاولات الأخرى. تبقى على الخادم وتُعلَّم كمحذوفة على الجهاز.';

  @override
  String get speedFitRecovery => 'استشفاء';

  @override
  String get speedFitRecoveryHint => 'قف أو امشِ ببطء. يجري قياس انخفاض نبضك.';

  @override
  String get speedFitRecoverySkip => 'تخطي';

  @override
  String get speedFitStopReps => 'التكرارات في كل محطة';

  @override
  String get speedFitRepsHint =>
      'تُقارَن فقط المحاولات ذات عدد التكرارات نفسه.';

  @override
  String get stationRepsHint => 'اكتب التكرارات الصحيحة في كل محطة.';

  @override
  String get stationRepsTotal => 'الإجمالي';

  @override
  String get progressLayoutList => 'عرض كقائمة';

  @override
  String get progressLayoutGrid => 'عرض رسوم بيانية صغيرة';

  @override
  String get progressStrengthHint => 'الحد الأقصى المقدَّر من كل مجموعة';

  @override
  String get progressEmomHint => 'تكرارات البلوك كله';

  @override
  String get progressGroupSimulation => 'المحاكاة وSpeedFIT';

  @override
  String progressSimulationOf(String level) {
    return 'محاكاة: $level';
  }

  @override
  String get progressGroupRecovery => 'الاستشفاء خلال 60 ثانية';

  @override
  String get progressRecoveryHint => 'مقدار انخفاض النبض. الأكثر أفضل.';

  @override
  String progressWeek(int week, int count) {
    return 'الأسبوع $week من $count';
  }

  @override
  String progressPlanSummary(int keeping, int compared) {
    return 'التمارين المواكبة للخطة: $keeping من $compared';
  }

  @override
  String get progressAdviceTitle => 'نصيحة البرنامج';

  @override
  String progressAdviceReduce(String names) {
    return 'انخفاض للأسبوع الثاني: $names. إذا كنت تشعر بالتعب أيضًا، فخفّف خطوة واحدة.';
  }

  @override
  String progressAdviceHold(String names) {
    return 'أبقِ الأرقام نفسها: $names.';
  }

  @override
  String get progressAdviceOthers => 'واصل بقية التمارين حسب الخطة.';

  @override
  String get progressAdviceGoOn => 'واصل حسب الخطة.';

  @override
  String get progressBelow => 'دون الخطة';

  @override
  String get progressWithin => 'ضمن الخطة';

  @override
  String get progressAbove => 'فوق الخطة';

  @override
  String get progressEstimatedMax => 'الحد الأقصى التقديري';

  @override
  String get progressEstimatedMaxHint =>
      'تُحوَّل كل مجموعة إلى 1RM: 3 تكرارات تعادل 93%، و4 تعادل 90%، و5 تعادل 87%.';

  @override
  String get progressStrengthBand =>
      'الحد الأدنى 3 تكرارات في كل مجموعة بالوزن المخطط، والممتاز 5.';

  @override
  String get progressVolume => 'حجم التدريب';

  @override
  String get progressEmomBand =>
      'الممتاز هو خطة الأسبوع، والحد الأدنى هو خطة ما قبل أسبوعين. لا يُحتسب EMOM الأقصر في آخر الأسبوع.';

  @override
  String get progressStationPace => 'التكرارات في الدقيقة';

  @override
  String get progressStationPaceHint =>
      'تطول المحاكاة في البرنامج، لذلك تُقارَن التكرارات في الدقيقة.';

  @override
  String get progressStationTotal => 'إجمالي التكرارات';

  @override
  String get progressSessionLength => 'مدة التدريب';

  @override
  String progressRepetitionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تكرار',
      many: '$count تكرارًا',
      few: '$count تكرارات',
      two: 'تكراران',
      one: 'تكرار واحد',
    );
    return '$_temp0';
  }

  @override
  String get progressRepetitionsUnknown => 'دون عدد التكرارات';

  @override
  String get progressSpeedFitHint =>
      'أفضل محاولة في اليوم بعدد التكرارات نفسه. الأقل أسرع.';

  @override
  String get progressDrop => 'الانخفاض خلال 60 ثانية';

  @override
  String get progressDropHint =>
      'ذروة كل جهد ناقص النبض بعده بدقيقة، كمتوسط للتدريب.';

  @override
  String get progressDropEmom => 'الانخفاض قبل الدقيقة';

  @override
  String get progressDropEmomHint =>
      'ذروة كل دقيقة ناقص النبض قبل التالية مباشرة، كمتوسط للتدريب.';

  @override
  String get progressActual => 'نتيجتك';

  @override
  String get progressPlanHigh => 'ممتاز';

  @override
  String get progressPlanLow => 'الحد الأدنى';

  @override
  String get progressPlanRange => 'خطة الأسبوع';

  @override
  String get progressTestedMax => 'الحد الأقصى من الاختبار الأول';

  @override
  String get progressTrainings => 'التدريبات';
}
