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
  String get speedFitAbout => 'عن تمرين Speed Fit';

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
  String get paywallTitle => 'Unlock Premium';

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
  String get paywallLifetime => 'Lifetime';

  @override
  String get paywallPerMonth => 'في الشهر';

  @override
  String get paywallPerYear => 'في السنة';

  @override
  String get paywallOnce => 'دفعة واحدة';

  @override
  String get paywallOrDivider => '— OR —';

  @override
  String get paywallTopChoice => 'Top choice';

  @override
  String get paywallPlanBeginner => 'Beginner';

  @override
  String get paywallPlanBeginnerDescription =>
      'Before your first clean rep. The plan builds your first pull-up and dip.';

  @override
  String get paywallPlanAdvanced => 'Advanced';

  @override
  String get paywallPlanAdvancedDescription =>
      'You already have first reps. The plan grows your working sets.';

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
  String get paywallPriceUnavailable => 'غير متاح';

  @override
  String paywallYearlyUpsell(String difference) {
    return 'مقابل $difference إضافية تحصل على برنامج Beginner وبريميوم مدى الحياة.';
  }

  @override
  String get paywallPriceSuffixOnce => '/ one-time';

  @override
  String get paywallPriceSuffixMonth => '/ month';

  @override
  String get paywallPriceSuffixYear => '/ year';

  @override
  String get paywallContinue => 'متابعة';

  @override
  String get paywallSkip => 'تخطي';

  @override
  String get paywallClose => 'إغلاق';

  @override
  String get paywallBenefitLibrary =>
      'Training library with your own parameters';

  @override
  String get paywallSectionPlans => 'Training plans';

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
  String get paywallSelectProduct => 'Choose a plan or subscription first.';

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
      'This Google Play purchase is already linked to another Vorkaut account. Sign in with that email or contact support.';

  @override
  String get paywallSubscriptionLegal =>
      'Subscriptions renew automatically. Cancel anytime in your App Store or Google Play account settings.';

  @override
  String get paywallCatalogRetry => 'Could not load offers. Tap to retry.';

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
  String get progressionVolumeEmom => 'التكرارات × الدقائق';

  @override
  String get progressionWork => 'العمل';

  @override
  String get progressionExercises => 'التمارين';

  @override
  String get progressionRepetitions => 'التكرارات';

  @override
  String get progressionTime => 'الوقت';

  @override
  String get progressionAverageHeart => 'متوسط النبض';

  @override
  String get performancePrevious => 'التدريب السابق';

  @override
  String get performanceCurrent => 'هذا التدريب';

  @override
  String get progressionPerformance => 'الأداء';

  @override
  String get progressionPerformanceHint =>
      'ذروة النبض ومدى انخفاضه قبل الجهد التالي.';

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
  String get progressionPulseDrop => 'انخفاض النبض';

  @override
  String get progressionInterval => 'العمل والراحة';

  @override
  String get progressionSessionTiming => 'المدة والعمل والراحة';

  @override
  String get progressionRest => 'الراحة';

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
  String get cardioSteadySession => 'تمبو ٧٠–٨٠٪';

  @override
  String get progressionHeart => 'النبض';

  @override
  String get progressionMeanPeak => 'متوسط الذروة BPM';

  @override
  String get progressionMeanDrop => 'متوسط الانخفاض';

  @override
  String get progressionMeanFloor => 'متوسط الحد الأدنى';

  @override
  String get progressionAfterMinute => 'بعد 1 د';

  @override
  String get progressionAfterRest => 'بعد الراحة';

  @override
  String get progressionBeforeMinute => 'قبل الدقيقة';

  @override
  String get personalizedPlanTitle => 'خطة مخصّصة';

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
  String get homePlanRead => 'Read the training program';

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
}
