// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get tabHome => 'Главная';

  @override
  String get tabHistory => 'История';

  @override
  String get tabSettings => 'Настройки';

  @override
  String get appBarHome => 'Главная';

  @override
  String get appBarHistory => 'История';

  @override
  String get appBarSettings => 'Настройки';

  @override
  String get appBarBleScan => 'Нагрудные датчики';

  @override
  String get appBarDetail => 'Детали';

  @override
  String get appBarTrainingEnd => 'Конец тренировки';

  @override
  String get back => 'Назад';

  @override
  String get appearance => 'Оформление';

  @override
  String get light => 'Светлая';

  @override
  String get dark => 'Тёмная';

  @override
  String get language => 'Язык';

  @override
  String get languageSystem => 'Язык телефона';

  @override
  String get change => 'Изменить';

  @override
  String get timerSection => 'Таймер';

  @override
  String get sound => 'Звук';

  @override
  String startCountdown(int seconds) {
    return 'Отсчёт перед стартом $seconds с';
  }

  @override
  String get deviceSection => 'Устройство';

  @override
  String get environment => 'Среда';

  @override
  String get api => 'API';

  @override
  String get debugApiLogTitle => 'Вызовы API';

  @override
  String get debugApiLogEmpty => 'Пока нет запросов.';

  @override
  String get debugApiLogClear => 'Очистить историю';

  @override
  String get debugApiLogTooltip => 'Журнал REST API';

  @override
  String get debugApiLogUpload => 'Отправить на сервер';

  @override
  String get debugApiLogActionFailed => 'Не удалось связаться с сервером.';

  @override
  String get debugApiLogRequest => 'Запрос';

  @override
  String get debugApiLogResponse => 'Ответ';

  @override
  String get debugApiLogNoBody => '—';

  @override
  String get deviceId => 'ID устройства';

  @override
  String get appVersion => 'Версия приложения';

  @override
  String get reading => 'Чтение…';

  @override
  String get unavailable => 'Недоступно';

  @override
  String get chooseProtocol => 'Выбери протокол тренировки';

  @override
  String get tournamentMode => 'Турнирный режим';

  @override
  String get intervals => 'Высокая интенсивность';

  @override
  String get standardDetail =>
      'Нагрузочный тест силы, выносливости, взрывной силы и аэробной ёмкости.';

  @override
  String get standardSpec => '6 упражнений · 6 кругов · 2:00 / 2:00';

  @override
  String get emomDetail =>
      'Одно упражнение каждую минуту, от одного до шести упражнений. Развивает мышечную выносливость.';

  @override
  String get emomVolume => 'Объём';

  @override
  String get emomSpec => '1-6 упражнений · по 1:00';

  @override
  String get emomBadge => 'Выносливость';

  @override
  String get durationStandard => '11-22 мин';

  @override
  String get durationEmom => '30-60 мин';

  @override
  String get durationCardio => '15-60 мин';

  @override
  String get durationStrength => '90 мин';

  @override
  String get durationSpeedFit => '1 мин';

  @override
  String get sprintProtocol => 'Спринт-протокол';

  @override
  String get explosiveness => 'Взрывность';

  @override
  String get speedFitDetail => 'Тест скорости трёх упражнений подряд.';

  @override
  String get speedFitSpec => '3 упражнения · 10 повторений';

  @override
  String get intervalTraining => 'Интервальная тренировка';

  @override
  String get conditioning => 'Кондиция';

  @override
  String get cardioDetail =>
      'Развивает скорость, выносливость в темпе и аэробную базу для восстановления во 2-й зоне.';

  @override
  String get cardioSpec => 'SPRINT · 70–80 % · 2-я зона';

  @override
  String get cardioModes => 'Спринт / Темп / Лёгкое';

  @override
  String get lightCardioMode => '2-я зона';

  @override
  String get lightCardioDetail =>
      'Восстановление во 2-й пульсовой зоне. Без цели прогресса.';

  @override
  String get lightCardioSpec => '30–60 мин · 2-я зона';

  @override
  String get durationLightCardio => '30-60 мин';

  @override
  String get lightCardioIntro =>
      'Иди 30–60 минут во второй пульсовой зоне. Это восстановление, без цели прогресса. Старт запускает таймер и график пульса. Останови тренировку, когда закончишь.';

  @override
  String get lightCardioSessionTitle => 'Лёгкое кардио';

  @override
  String get standardGold => 'Золото';

  @override
  String get standardSilver => 'Серебро';

  @override
  String get standardBronze => 'Бронза';

  @override
  String get historyLoadFailed => 'Не удалось загрузить историю.';

  @override
  String get historyEmpty => 'Сохранённых тренировок пока нет.';

  @override
  String historyStats(String time, String average, String maximum) {
    return '$time · сред. $average · макс. $maximum';
  }

  @override
  String timeValue(String time) {
    return 'Время $time';
  }

  @override
  String averageMax(String average, String maximum) {
    return 'Среднее $average · макс. $maximum';
  }

  @override
  String exerciseRepsLine(int index, int reps) {
    return 'Упражнение $index: $reps повторений';
  }

  @override
  String get trainingOpenFailed => 'Не удалось открыть эту тренировку.';

  @override
  String get trainingMissing => 'Этой тренировки нет в истории.';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteTraining => 'Удалить тренировку';

  @override
  String get deleteTrainingBody =>
      'Удалить эту тренировку с телефона? На сервере она останется и будет отмечена как удалённая на устройстве.';

  @override
  String get cancel => 'Отмена';

  @override
  String get export => 'Экспорт';

  @override
  String get exportFailed => 'Экспорт не удался.';

  @override
  String get exportAfterRecording =>
      'Экспорт будет доступен после записи тренировки';

  @override
  String get bluetoothOffLong =>
      'Bluetooth выключен. Включи его, чтобы читать нагрудный датчик.';

  @override
  String get bluetoothPermissionBody =>
      'Чтобы найти нагрудный датчик, нужно разрешение Bluetooth.';

  @override
  String get findStrap => 'Найти датчик';

  @override
  String get connected => 'Подключено';

  @override
  String get age => 'Возраст';

  @override
  String get scan => 'Поиск';

  @override
  String get stop => 'Стоп';

  @override
  String get noStrapsFound => 'Нагрудные датчики не найдены.';

  @override
  String get checkingBluetooth => 'Проверка Bluetooth…';

  @override
  String get bluetoothOff => 'Bluetooth выключен.';

  @override
  String get bluetoothRequiredTitle => 'Bluetooth выключен';

  @override
  String get bluetoothRequiredBody =>
      'Включи его, чтобы найти нагрудные датчики.';

  @override
  String get turnOnBluetooth => 'Включить Bluetooth';

  @override
  String get bluetoothPermissionRequired => 'Нужно разрешение Bluetooth.';

  @override
  String get scanning => 'Поиск…';

  @override
  String get connecting => 'Подключение…';

  @override
  String get strapConnected => 'Датчик подключён.';

  @override
  String get readyToScan => 'Готово к поиску.';

  @override
  String get connect => 'Подключить';

  @override
  String get failureBluetoothDisabled => 'Bluetooth выключен.';

  @override
  String get failurePermissionDenied => 'Разрешение Bluetooth отклонено.';

  @override
  String get failureScan => 'Поиск нагрудного датчика не удался.';

  @override
  String get failureNotFound => 'Этот нагрудный датчик больше недоступен.';

  @override
  String get failureTimeout => 'Датчик не подключился вовремя.';

  @override
  String get failureConnect => 'Не удалось подключить нагрудный датчик.';

  @override
  String get failureNoService => 'Это устройство не передаёт пульс.';

  @override
  String get failureNotify => 'Датчик не начал передавать пульс.';

  @override
  String get failureDisconnected => 'Датчик отключился.';

  @override
  String get failureUnsupported =>
      'Этот телефон не поддерживает Bluetooth Low Energy.';

  @override
  String get modeInterval => 'Интервал';

  @override
  String get modeCountdown => 'Обратный отсчёт';

  @override
  String get modeStopwatch => 'Секундомер';

  @override
  String get pause => 'Пауза';

  @override
  String get start => 'Старт';

  @override
  String get tapToStart => 'Нажми, чтобы начать';

  @override
  String get reset => 'Сброс';

  @override
  String get work => 'Работа';

  @override
  String get rest => 'Отдых';

  @override
  String get emomSetupTitle => 'Настройка EMOM';

  @override
  String get intervalSetupTitle => 'Настройка тренировки';

  @override
  String get rounds => 'Круги';

  @override
  String get emomSetupStandard => 'Стандарт';

  @override
  String get emomSet => 'Задать';

  @override
  String get exercises => 'Упражнения';

  @override
  String get emomsEach => 'EMOM на упражнение';

  @override
  String get breakBetweenExercises => 'Пауза между упражнениями';

  @override
  String get breakLabel => 'Пауза';

  @override
  String get endTimerTitle => 'Завершить таймер?';

  @override
  String get endTimerRecordingBody =>
      'Текущий таймер остановится и сбросится. Идущая запись сохранится.';

  @override
  String get endSessionTitle => 'Завершить сессию?';

  @override
  String get endSessionDiscardBody =>
      'Сессия завершится, а изменения будут отброшены.';

  @override
  String get endSession => 'Завершить';

  @override
  String get speedFitInstructions =>
      'Бёрпи и жим, подтягивания и выпады. По десять повторений. Закончи как можно быстрее.';

  @override
  String get speedFitAbout => 'О дисциплине SpeedFIT';

  @override
  String get speedFitCourseLead => 'Сделай эти 3 упражнения как можно быстрее.';

  @override
  String get speedFitCoursePullUps => 'Подтягивания';

  @override
  String get speedFitCourseLunges => 'Выпады';

  @override
  String get speedFitCourseStep1 =>
      'Начни с бёрпи и жима. Сделай 10 повторений с гантелями и после каждого жми их над головой в стоя.';

  @override
  String get speedFitCourseStep2 =>
      'Пробеги 2 м до турника. Сделай 10 подтягиваний всем телом, руками и ногами.';

  @override
  String get speedFitCourseStep3 =>
      'Пробеги 15 м до выпадов. Сделай 10 выпадов со штангой на спине.';

  @override
  String get speedFitCourseStep4 =>
      'Пробеги 2 м обратно к телефону и нажми стоп. Время записывается.';

  @override
  String get speedFitCourseClose => 'Понятно';

  @override
  String get shortTrainingSaveTitle => 'Сохранить эту тренировку?';

  @override
  String get shortTrainingSaveBody => 'Эта тренировка длилась меньше 2 минут.';

  @override
  String shortTrainingSaveBodySpeedFit(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунд',
      one: '$seconds секунды',
    );
    return 'Эта тренировка длилась меньше $_temp0.';
  }

  @override
  String get shortTrainingSave => 'Сохранить';

  @override
  String get interruptedTrainingTitle => 'Прерванная тренировка';

  @override
  String get interruptedTrainingBody =>
      'Тренировка была автоматически сохранена в историю.';

  @override
  String get interruptedTrainingClose => 'Понятно';

  @override
  String get trainingFinished => 'Тренировка завершена.';

  @override
  String get phaseReady => 'Готово';

  @override
  String get phaseGetReady => 'Приготовься';

  @override
  String get phaseRunning => 'Идёт';

  @override
  String get phaseFinished => 'Конец';

  @override
  String phaseWorkRound(int round, int total) {
    return 'Работа, круг $round из $total';
  }

  @override
  String phaseRestRound(int round, int total) {
    return 'Отдых, круг $round из $total';
  }

  @override
  String phaseEmomWork(int exercise, int exerciseCount, int round, int emoms) {
    return 'Упражнение $exercise из $exerciseCount, EMOM $round из $emoms';
  }

  @override
  String phaseEmomRest(int exercise) {
    return 'Пауза после упражнения $exercise';
  }

  @override
  String get updateAvailable => 'Доступно обновление';

  @override
  String get updateAvailableBody => 'Доступна новая версия Petrik Fitness.';

  @override
  String get later => 'Позже';

  @override
  String get update => 'Обновить';

  @override
  String get updateRequired => 'Обязательное обновление приложения';

  @override
  String get updateRequiredBody =>
      'Обнови Petrik Fitness, чтобы продолжить пользоваться приложением.';

  @override
  String updateVersionStep(String from, String to) {
    return '$from → $to';
  }

  @override
  String get updateApp => 'Обновить приложение';

  @override
  String get updateLinkMissing => 'Нет ссылки на обновление';

  @override
  String couldNotOpen(String url) {
    return 'Не удалось открыть $url';
  }

  @override
  String get repetitions => 'Повторения';

  @override
  String get repetitionsHint =>
      'Запиши повторения каждой минуты. Первая минута заполнит остальные, пока не изменишь одну из них.';

  @override
  String exerciseNumber(int index) {
    return 'Упражнение $index';
  }

  @override
  String get saved => 'Сохранено';

  @override
  String get saveRepetitions => 'Сохранить повторения';

  @override
  String emomExerciseOf(int current, int total) {
    return 'Упражнение $current из $total';
  }

  @override
  String emomRoundOf(int current, int total) {
    return '$current / $total';
  }

  @override
  String roundOf(int current, int total) {
    return 'Круг $current из $total';
  }

  @override
  String pauseAfterRound(int round) {
    return 'Пауза после круга $round';
  }

  @override
  String prepareRound(int round) {
    return 'Приготовься к кругу $round';
  }

  @override
  String get cardioSessionTitle => 'Кардиоинтервалы';

  @override
  String get workIntervalEffort => 'Рабочий интервал · максимальное усилие';

  @override
  String get seriesWork => 'Серия · работа';

  @override
  String get preparation => 'Подготовка';

  @override
  String get restPhase => 'Отдых';

  @override
  String get continueLabel => 'Продолжить';

  @override
  String pauseAfterExercise(int exercise) {
    return 'Пауза после упражнения $exercise';
  }

  @override
  String prepareExercise(int exercise) {
    return 'Приготовься к упражнению $exercise';
  }

  @override
  String get restPhaseTitle => 'Фаза отдыха';

  @override
  String get roundLabel => 'Круг';

  @override
  String liveTelemetry(String name) {
    return '$name · телеметрия';
  }

  @override
  String get connectChestStrap => 'Подключи нагрудный датчик';

  @override
  String get currentHeartRate => 'Текущий пульс';

  @override
  String get bpm => 'уд/мин';

  @override
  String get connectStrapHint =>
      'Подключи нагрудный датчик, чтобы видеть пульс.';

  @override
  String startTarget(int exercise) {
    return 'Цель к старту упражнения $exercise';
  }

  @override
  String startTargetZone(int bpm) {
    return '< $bpm уд/мин (аэробная база)';
  }

  @override
  String get noStrap => 'Нет датчика';

  @override
  String bpmDelta(String delta) {
    return '$delta уд/мин';
  }

  @override
  String get zoneAerobic => 'Z3 аэроб';

  @override
  String get coachCue => 'Подсказка тренера';

  @override
  String get coachBreath => 'Глубокий вдох через нос';

  @override
  String get emomsPerExercise => 'EMOM на упражнение';

  @override
  String get durationLabel => 'Длительность';

  @override
  String get historyYesterday => 'Вчера';

  @override
  String get historyTime => 'Время';

  @override
  String get historyAvgHeart => 'Сред. пульс';

  @override
  String get historyMax => 'Макс.';

  @override
  String get historyLoad => 'Распределение нагрузки';

  @override
  String get tabStandards => 'Упражнения';

  @override
  String get tabProgram => 'Программа';

  @override
  String get appBarStandards => 'Упражнения';

  @override
  String get appBarProgram => 'Программа тренировок';

  @override
  String get stdGoldChinTitle => 'Подтягивания';

  @override
  String get stdGoldChinBody =>
      'Старт с прямыми локтями и хватом сверху, без раскачки. Подтянуться, пока подбородок не пройдёт над перекладиной, и вернуться в полное выпрямление.';

  @override
  String get stdGoldSquatPullTitle => 'Присед и тяга';

  @override
  String get stdGoldSquatPullBody =>
      'Присед и тяга гири к груди, затем возврат в старт.';

  @override
  String get stdGoldDipsTitle => 'Брусья';

  @override
  String get stdGoldDipsBody =>
      'На брусьях опуститься из прямых рук до 90° в локтях, ноги впереди. Пауза в секунду и возврат в выпрямление.';

  @override
  String get stdGoldLungeTitle => 'Выпады в ходьбе';

  @override
  String get stdGoldLungeBody =>
      'Штанга на плечах. Шаг в выпад, пока колено не согнётся примерно до 90°.';

  @override
  String get stdGoldToesTitle => 'Носки к перекладине';

  @override
  String get stdGoldToesBody =>
      'Из виса на прямых руках поднять ноги, пока носки не коснутся перекладины, и вернуться в полное выпрямление.';

  @override
  String get stdGoldBurpeeTitle => 'Бёрпи и жим';

  @override
  String get stdGoldBurpeeBody =>
      'Бёрпи с гантелями и жим их над головой в положение стоя.';

  @override
  String get stdSilverRowTitle => 'Тяга лёжа';

  @override
  String get stdSilverRowBody =>
      'Тело на весу. Внизу руки прямые, вверху грудь касается перекладины.';

  @override
  String get stdSilverHexTitle => 'Присед с гекс-грифом';

  @override
  String get stdSilverHexBody =>
      'Присед с гекс-грифом, на котором с каждой стороны по два блина по 20 кг.';

  @override
  String get stdSilverBenchTitle => 'Отжимания на скамье';

  @override
  String get stdSilverBenchBody =>
      'Руки на скамье, локти прямые. Опуститься до 90° в локтях и выжать себя обратно.';

  @override
  String get stdSilverLungeTitle => 'Выпады';

  @override
  String get stdSilverLungeBody =>
      'Гантели не ставить на пол. Выпад с коленом около 90°.';

  @override
  String get stdSilverSitTitle => 'Скручивания с весом';

  @override
  String get stdSilverSitBody =>
      'Блин 10 кг на груди. Сесть, пока корпус не станет вертикальным.';

  @override
  String get stdSilverSnatchTitle => 'Рывок гири';

  @override
  String get stdSilverSnatchBody =>
      'Поднять одну гирю с пола до полного выпрямления над головой.';

  @override
  String get stdBronzeChinTitle => 'Подтягивания снизу';

  @override
  String get stdBronzeChinBody =>
      'Хват снизу. Подтянуться, пока грудь не коснётся перекладины. Пятки на полу, без раскачки.';

  @override
  String get stdBronzeSquatTitle => 'Присед с гирей';

  @override
  String get stdBronzeSquatBody =>
      'Присесть, пока гиря не коснётся пола, и вернуться в стойку.';

  @override
  String get stdBronzePushTitle => 'Отжимания';

  @override
  String get stdBronzePushBody =>
      'Опуститься с локтями в стороны до 90°. Тело остаётся прямой линией.';

  @override
  String get stdBronzeLungeTitle => 'Выпады назад';

  @override
  String get stdBronzeLungeBody =>
      'Гантель у груди. Шаг назад, пока заднее колено не коснётся пола в 90°.';

  @override
  String get stdBronzeSitTitle => 'Скручивания';

  @override
  String get stdBronzeSitBody =>
      'Колени и бёдра под 90°. Сесть и коснуться стоп обеими руками.';

  @override
  String get stdBronzeSwingTitle => 'Мах гирей';

  @override
  String get stdBronzeSwingBody =>
      'Мах гирей из положения между ног до полного подъёма над головой.';

  @override
  String get stdStrengthChinDial => 'Подтягивания\nс весом';

  @override
  String get stdStrengthDipDial => 'Отжимания\nна брусьях с весом';

  @override
  String get stdStrengthDeadliftDial => 'Становая\nтяга';

  @override
  String get stdStrengthSquatDial => 'Присед';

  @override
  String get stdStrengthChinTitle => 'Подтягивания с весом';

  @override
  String get stdStrengthChinBody =>
      'Хват сверху и блин на поясе. Подтягивание, пока подбородок не пройдёт над перекладиной, и возврат к прямым локтям.';

  @override
  String get stdStrengthDipTitle => 'Отжимания на брусьях с весом';

  @override
  String get stdStrengthDipBody =>
      'На брусьях с блином на поясе. Опуститься, пока локти не будут под 90°, и выжать до прямых рук.';

  @override
  String get stdStrengthDeadliftTitle => 'Становая тяга';

  @override
  String get stdStrengthDeadliftBody =>
      'Наклон и подъём штанги с пола до стойки. Спина остаётся прямой, гриф идёт близко к ногам.';

  @override
  String get stdStrengthSquatTitle => 'Присед';

  @override
  String get stdStrengthSquatBody =>
      'Штанга на плечах. Присед, пока бёдра не опустятся ниже колен, и возврат в стойку.';

  @override
  String get stdSpeedFitPullUpBody =>
      'Сделай 10 подтягиваний всем телом, руками и ногами.';

  @override
  String get stdSpeedFitLungeBody => 'Сделай 10 выпадов со штангой на спине.';

  @override
  String get categoryCompetition => 'Симуляция соревнования';

  @override
  String get categoryStrength => 'Силовая подготовка';

  @override
  String get categoryEndurance => 'Подготовка выносливости';

  @override
  String get categorySprint => 'Короткий спринт (взрывная сила)';

  @override
  String get categoryConditioning => 'Кондиционная подготовка';

  @override
  String get strengthTitle => 'Силовая тренировка';

  @override
  String get strengthBadge => 'Максимальная сила';

  @override
  String get strengthMode => 'Тяжело';

  @override
  String get strengthDetail =>
      'Три упражнения для развития и поддержания максимальной силы: подтягивание, брусья и становая тяга или присед.';

  @override
  String get strengthSpec => '3 упражнения · подтягивание, брусья, DL / присед';

  @override
  String get strengthInstructions =>
      'Развивай и сохраняй максимальную силу. Подтягивание, брусья и становая тяга или присед. Отдыхай столько, сколько нужно следующей тяжёлой серии.';

  @override
  String historyHighZones(int percent) {
    return '$percent% в Z4 / Z5';
  }

  @override
  String get myAccountTitle => 'Мой аккаунт';

  @override
  String get membershipSection => 'Подписка и тренировочные программы';

  @override
  String get trainingPreferencesSection => 'Настройки тренировки';

  @override
  String get preferencesSection => 'Настройки';

  @override
  String get aboutTheAppSection => 'О приложении';

  @override
  String get membershipNoProgramBody =>
      'У тебя пока нет купленной тренировочной программы. Открой каталог, чтобы начать.';

  @override
  String get membershipGuestBody =>
      'Программы и покупки привязаны к аккаунту после входа.';

  @override
  String get exploreTrainingPrograms => 'Смотреть программы тренировок';

  @override
  String get activeProgramAccess => 'Активный доступ';

  @override
  String get deviceIdCopied => 'ID устройства скопирован';

  @override
  String get profileSection => 'Профиль';

  @override
  String get onboardingAppBarTitle => 'Настройка профиля';

  @override
  String get onboardingInfo =>
      'Эти данные нужны, чтобы приложение правильно показывало значения, например тренировки и максимальную частоту сердечных сокращений.';

  @override
  String get onboardingSex => 'Пол';

  @override
  String get onboardingMale => 'Мужчина';

  @override
  String get onboardingFemale => 'Женщина';

  @override
  String get onboardingLevel => 'Уровень тренировок';

  @override
  String get onboardingLevelHint =>
      'Можно выбрать несколько. От более лёгкого к более тяжёлому.';

  @override
  String get onboardingEasier => 'Легче';

  @override
  String get onboardingMedium => 'Средний';

  @override
  String get onboardingHarder => 'Тяжелее';

  @override
  String get onboardingMaxHrLabel => 'Максимальная ЧСС (уд/мин)';

  @override
  String onboardingAgeRange(int min, int max) {
    return 'Укажи возраст от $min до $max.';
  }

  @override
  String get onboardingContinue => 'Продолжить';

  @override
  String get onboardingSave => 'Сохранить';

  @override
  String get onboardingSaveFailed => 'Не удалось сохранить профиль.';

  @override
  String get bleModuleActive => 'Модуль BLE активен';

  @override
  String get rescan => 'Сканировать снова';

  @override
  String get removePairing => 'Удалить сопряжение';

  @override
  String get scanRadarTitle => 'Поиск BLE-датчиков';

  @override
  String get scanRadarBody => 'Ищу нагрудные датчики рядом…';

  @override
  String get scanProtocol => 'Протокол: GATT HR';

  @override
  String get scanLive => 'Живой поиск';

  @override
  String get lastStrapSection => 'Последний датчик (сохранённое устройство)';

  @override
  String get autoSync => 'Автосинхр.';

  @override
  String get strapReady => 'Готов к подключению';

  @override
  String get connectSensor => 'Подключить датчик';

  @override
  String foundStraps(int count) {
    return 'Найденные BLE-устройства ($count)';
  }

  @override
  String get liveSignal => 'Живой сигнал';

  @override
  String get bleHr => 'BLE HR';

  @override
  String signalDbm(int dbm) {
    return '$dbm дБм';
  }

  @override
  String strapId(String id) {
    return 'ID: $id';
  }

  @override
  String get autoConnectTitle => 'Автоподключение';

  @override
  String get autoConnectBody =>
      'Автоматически подключать известный датчик при запуске приложения';

  @override
  String get strapInstructionsTitle => 'Инструкции для датчика';

  @override
  String get strapInstructionsBody =>
      'Для точного измерения смочи электроды ремня водой и закрепи датчик прямо под грудью.';

  @override
  String get strapInstructionsSupport =>
      'Приложение поддерживает стандартные датчики Bluetooth Low Energy (BLE) с профилем Heart Rate.';

  @override
  String get strapFooterProfile => 'Стандартный профиль Heart Rate';

  @override
  String get savedStrapWaiting => 'Ожидание сигнала';

  @override
  String get savedStrapName => 'Сохранённый датчик';

  @override
  String get connectedDevices => 'Подключённые устройства';

  @override
  String get addDevice => 'Добавить устройство';

  @override
  String get deviceConnected => 'Подключено';

  @override
  String get strengthSetupTitle => 'Настройка силовой';

  @override
  String get strengthSets => 'Подходы';

  @override
  String get strengthSetNow => 'Работа';

  @override
  String get strengthDoneSets => 'Сделанные подходы';

  @override
  String get strengthReps => '3-5 повторений';

  @override
  String get restBetweenSets => 'Отдых между подходами';

  @override
  String strengthSetOf(int current, int total) {
    return 'Подход $current / $total';
  }

  @override
  String pauseAfterSet(int set) {
    return 'Пауза после подхода $set';
  }

  @override
  String prepareSet(int set) {
    return 'Приготовься к подходу $set';
  }

  @override
  String get doneSet => 'Подход готов';

  @override
  String get skipRest => 'Пропустить отдых';

  @override
  String get strengthCooldown => 'Заминка';

  @override
  String get strengthWarmupTitle => 'Разминка';

  @override
  String get strengthWarmupIntro =>
      'Перед рабочими подходами разомнись с этими весами.';

  @override
  String get strengthWarmupRestHint =>
      'Между разминочными подходами отдыхай 1–2 минуты.';

  @override
  String strengthWarmupPlannedLoad(String unit) {
    return 'Плановая рабочая нагрузка ($unit)';
  }

  @override
  String get strengthWarmupPlannedHint =>
      'Из прошлой тренировки или плана. Измени, если сегодня другой вес.';

  @override
  String strengthWarmupSetEmpty(int reps) {
    return '$reps × без веса';
  }

  @override
  String strengthWarmupSetWeighted(int reps, String load) {
    return '$reps × $load';
  }

  @override
  String get strengthWarmupStart => 'К рабочим подходам';

  @override
  String get weightsTitle => 'Веса';

  @override
  String get weightsHint => 'Напиши вес и повторения в каждом подходе.';

  @override
  String get setRepsMark => 'повт.';

  @override
  String get weightUnit => 'кг';

  @override
  String get saveWeights => 'Сохранить веса';

  @override
  String get keyboardDone => 'Готово';

  @override
  String exerciseWeightLine(int index, String weight) {
    return 'Упражнение $index: $weight';
  }

  @override
  String strengthSetArrow(int from, int to) {
    return 'Подход $from → $to';
  }

  @override
  String get cardioActivity => 'Нагрузка';

  @override
  String get cardioAirBike => 'Эйрбайк';

  @override
  String get cardioSkiErg => 'SkiErg';

  @override
  String get cardioRowing => 'Гребля';

  @override
  String get cardioRunning => 'Бег';

  @override
  String get cardioBike => 'Велосипед';

  @override
  String get cardioJumpRope => 'Скакалка';

  @override
  String get units => 'Единицы';

  @override
  String get metric => 'Метрические';

  @override
  String get imperial => 'Имперские';

  @override
  String onboardingWeight(String unit) {
    return 'Вес ($unit)';
  }

  @override
  String onboardingWeightRange(int min, int max, String unit) {
    return 'Укажи вес от $min до $max $unit.';
  }

  @override
  String caloriesValue(int kcal) {
    return '$kcal ккал';
  }

  @override
  String get historyCalories => 'Калории';

  @override
  String get chartFullScreen => 'На весь экран';

  @override
  String get chartClose => 'Закрыть';

  @override
  String get detailHeartCourse => 'Пульс';

  @override
  String get detailZones => 'Зоны';

  @override
  String get detailReps => 'Повторения';

  @override
  String get historyEditRepetitions => 'Изменить повторения';

  @override
  String get historyEditWeights => 'Изменить веса';

  @override
  String get detailOutput => 'Объём';

  @override
  String get detailOutputHint => 'Повторения за минуту × EMOM';

  @override
  String get detailStrengthVolumeHint => 'Вес × повторения';

  @override
  String get detailDuration => 'Длительность';

  @override
  String get detailMaxHeart => 'Макс. пульс';

  @override
  String detailZoneRange(int zone, int low, int high) {
    return 'З$zone ($low–$high)';
  }

  @override
  String get pagesSection => 'Pages';

  @override
  String get paywallPage => 'Paywall';

  @override
  String get paywallTitle => 'Открой Premium';

  @override
  String get paywallBenefitAds => 'Без рекламы';

  @override
  String get paywallBenefitHistory => 'Вся история тренировок';

  @override
  String get paywallBenefitStats => 'Графики и статистика роста результата';

  @override
  String get paywallBenefitTypes => 'Открыты все типы тренировок';

  @override
  String get paywallMonthly => 'Ежемесячно';

  @override
  String get paywallYearly => 'Ежегодно';

  @override
  String get paywallLifetime => 'Навсегда';

  @override
  String get paywallPerMonth => 'в месяц';

  @override
  String get paywallPerYear => 'в год';

  @override
  String get paywallOnce => 'разово';

  @override
  String get paywallOrDivider => '— ИЛИ —';

  @override
  String get paywallTopChoice => 'Лучший выбор';

  @override
  String get paywallPlanBeginner => 'Новичок';

  @override
  String get paywallPlanBeginnerDescription =>
      'Ещё без первого чистого повторения. Программа приведёт тебя к первому подтягиванию и отжиманию на брусьях.';

  @override
  String get paywallPlanAdvanced => 'Опытный';

  @override
  String get paywallPlanAdvancedDescription =>
      'Первые повторения уже получаются. Программа увеличит твои рабочие подходы.';

  @override
  String get paywallPlanPro => 'Pro';

  @override
  String get paywallPlanProDescription =>
      'Подход ты уже держишь. Объём, утомление и максимальный результат.';

  @override
  String get paywallSubscriptionMonthly => 'Premium на месяц';

  @override
  String get paywallSubscriptionYearly => 'Premium на год';

  @override
  String get paywallPriceUnavailable => 'Недоступно';

  @override
  String paywallYearlyUpsell(String difference) {
    return 'За $difference сверху — программа «Новичок» и Premium навсегда.';
  }

  @override
  String get paywallPriceSuffixOnce => '/ разово';

  @override
  String get paywallPriceSuffixMonth => '/ месяц';

  @override
  String get paywallPriceSuffixYear => '/ год';

  @override
  String get paywallContinue => 'Продолжить';

  @override
  String get paywallSkip => 'Пропустить';

  @override
  String get paywallClose => 'Закрыть';

  @override
  String get paywallBenefitLibrary =>
      'Библиотека тренировок со своими параметрами';

  @override
  String get paywallSectionPlans => 'Программы';

  @override
  String get paywallSectionUpgrades => 'Улучшения';

  @override
  String get paywallSectionSubscription => 'Подписка';

  @override
  String get paywallWebPurchaseTitle => 'Уже есть покупка на сайте?';

  @override
  String get paywallRestorePurchases => 'Восстановить покупки';

  @override
  String get paywallRestorePurchasesHint =>
      'Восстановит покупки из App Store и Google Play после подключения оплаты в приложении.';

  @override
  String get paywallPurchaseSoon => 'Покупка в приложении скоро появится.';

  @override
  String get paywallSelectProduct => 'Сначала выбери программу или подписку.';

  @override
  String get paywallStoreUnavailable =>
      'Покупки в приложении недоступны на этом устройстве.';

  @override
  String get paywallPurchaseSuccess => 'Покупка подтверждена. Premium открыт.';

  @override
  String get paywallPurchaseFailed => 'Не удалось завершить покупку.';

  @override
  String get paywallPurchaseTimeout =>
      'Время ожидания покупки истекло. Попробуй ещё раз или восстанови покупки.';

  @override
  String get paywallRestoreSuccess => 'Покупки восстановлены.';

  @override
  String get paywallActivateAccess => 'Активировать доступ';

  @override
  String get paywallActivateAccessSubtitle =>
      'Уже есть оплата на fitness.petrixon.com или в Google Play? Войди по email: загрузим покупку с сайта и восстановим оплату в приложении.';

  @override
  String get paywallActivateSuccess => 'Доступ активирован. Premium открыт.';

  @override
  String get paywallActivateNothingFound =>
      'Для этого аккаунта покупка не найдена. Используй email, указанный при оплате на сайте, или аккаунт Google на этом телефоне для покупок в Play.';

  @override
  String get paywallActivateStoreError =>
      'Не удалось проверить покупки в приложении. Попробуй ещё раз.';

  @override
  String get paywallActivateWebOnlyHint =>
      'Войди с email, который использовался на fitness.petrixon.com. Для восстановления в приложении нужен Google Play на Android.';

  @override
  String get paywallPurchaseLinkedElsewhere =>
      'Эта покупка в Google Play уже привязана к другому аккаунту Petrik Fitness. Войди с тем email или обратись в поддержку.';

  @override
  String get paywallSubscriptionLegal =>
      'Подписка продлевается автоматически. Отмена — в настройках App Store или Google Play.';

  @override
  String get paywallCatalogRetry =>
      'Не удалось загрузить предложения. Нажми, чтобы повторить.';

  @override
  String get accountSection => 'Аккаунт';

  @override
  String get continueWithEmail => 'Продолжить с эл. почтой';

  @override
  String get continueWithoutAccount => 'Продолжить без входа';

  @override
  String get welcomeTitle => 'Petrik Fitness';

  @override
  String get welcomeBody => 'БУДЕМ ЗДОРОВЕЕ, БЫСТРЕЕ, СИЛЬНЕЕ';

  @override
  String get guestDataWarning =>
      'Без аккаунта тренировки остаются на этом телефоне. Удаление приложения или потеря телефона может стереть их. Войти и синхронизировать можно позже.';

  @override
  String get emailContinueBody =>
      'Введи эл. почту. Мы отправим шестизначный код.';

  @override
  String get guestUsingTitle => 'На этом телефоне нет аккаунта';

  @override
  String get guestUsingBody =>
      'Тренировки и настройки на этом телефоне не сохраняются в аккаунте. Войди, когда захочешь видеть их и на других телефонах.';

  @override
  String get signInToSync => 'Войти и синхронизировать';

  @override
  String get syncSection => 'Синхронизация';

  @override
  String get syncSynced => 'Синхронизировано';

  @override
  String get syncPending => 'Ожидает синхронизации';

  @override
  String get syncFailed =>
      'Синхронизация не завершилась. Копия на телефоне сохранилась.';

  @override
  String get syncLocal => 'Только на этом телефоне';

  @override
  String get foundProfileTitle => 'Мы нашли существующий профиль';

  @override
  String get foundProfileBody =>
      'В этом аккаунте уже есть личные настройки. Какие использовать?';

  @override
  String get profileChoiceNote => 'Этот выбор не меняет историю тренировок.';

  @override
  String get useAccountSettings => 'Использовать настройки аккаунта';

  @override
  String get usePhoneSettings => 'Использовать настройки этого телефона';

  @override
  String get noProfileYet => 'Профиля пока нет';

  @override
  String get historyChoiceTitle => 'Что сделать с историей тренировок?';

  @override
  String get useAccountHistory => 'Использовать историю из аккаунта';

  @override
  String get usePhoneHistory => 'Использовать историю с этого телефона';

  @override
  String get mergeHistory => 'Объединить обе истории';

  @override
  String get mergeRecommended => 'Рекомендуется';

  @override
  String get historyReplaceWarning =>
      'Это заменит историю, которая сейчас используется в аккаунте. Копия аккаунта останется в резерве и её можно восстановить.';

  @override
  String get historyAccountBody =>
      'История аккаунта сохранится. Тренировки только с этого телефона останутся на телефоне и не загрузятся.';

  @override
  String get historyPhoneBody => 'История телефона станет историей аккаунта.';

  @override
  String get historyMergeBody =>
      'Сохранятся все тренировки, результаты, даты и рекорды. Тренировка, которая есть с обеих сторон, сохранится один раз.';

  @override
  String get confirmHistory => 'Заменить историю аккаунта';

  @override
  String historySessions(int count) {
    return '$count тренировок';
  }

  @override
  String historyRange(String summary, String from, String to) {
    return '$summary, $from – $to';
  }

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить этот аккаунт?';

  @override
  String get deleteAccountBody =>
      'Этот телефон выйдет из аккаунта. Пропадёт история тренировок, онбординг (возраст, пол, вес, пульс в покое и стандарты) и настройки тренировок, сохранённые в аккаунте.';

  @override
  String get deleteAccountPurchase =>
      'Купленная тренировочная программа остаётся. В любой момент можно войти с той же почтой и снова включить Premium.';

  @override
  String get deleteAccountConfirm => 'Удалить аккаунт';

  @override
  String get couldNotSyncTitle => 'Не удалось синхронизировать';

  @override
  String get couldNotSyncBody =>
      'Тренировки и настройки на этом телефоне сохранились. Повтори, когда будешь в сети.';

  @override
  String get tryAgain => 'Повторить';

  @override
  String get signIn => 'Войти';

  @override
  String get signingInProgress => 'Вход и синхронизация данных…';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String get alreadyPurchased => 'У меня уже есть тренировочная программа';

  @override
  String get unlockPurchase => 'У меня уже есть тренировочная программа';

  @override
  String get unlockPurchaseBody =>
      'Уже владеешь купленной тренировочной программой? Подтверди email, которым платил, и откроется Premium.';

  @override
  String get email => 'Эл. почта';

  @override
  String get verificationCode => 'Код подтверждения';

  @override
  String get pasteCode => 'Вставить код';

  @override
  String get resendCode => 'Отправить новый код';

  @override
  String resendIn(int seconds) {
    return 'Новый код через $seconds с';
  }

  @override
  String get wrongCode => 'Почта, пароль или код не подошли.';

  @override
  String get expiredCode => 'Срок кода истёк.';

  @override
  String get tooManyAttempts => 'Слишком много попыток. Запроси новый код.';

  @override
  String get rateLimited => 'Слишком много запросов. Подожди немного.';

  @override
  String get linkConflict => 'Этот адрес уже связан с другим аккаунтом.';

  @override
  String get authUnavailable => 'Вход сейчас недоступен.';

  @override
  String get invalidAuth => 'Проверь почту и пароль не короче 10 символов.';

  @override
  String get premiumOn => 'Premium включён';

  @override
  String get premiumOff => 'Premium выключен';

  @override
  String get premiumUnlockedTitle => 'Premium открыт';

  @override
  String get premiumUnlockedBody =>
      'На этом email есть Premium. Приложение открыто полностью.';

  @override
  String get premiumMissingTitle => 'На этом email нет Premium';

  @override
  String get premiumMissingBody =>
      'У этого email нет покупки, которая открывает Premium. Аккаунт остаётся в системе.';

  @override
  String get premiumTryAnotherEmail => 'Другой email';

  @override
  String get premiumBuy => 'Купить Premium';

  @override
  String get noPrograms => 'Купленных тренировочных программ пока нет';

  @override
  String get myPrograms => 'Мои тренировочные программы';

  @override
  String get purchasedPlans => 'Твои программы';

  @override
  String get choosePlan => 'Выбрать программу';

  @override
  String get myPlansActivate => 'Активировать';

  @override
  String get myPlansActive => 'Активный';

  @override
  String get myPlansGetPlan => 'Получить программу';

  @override
  String get myPlansOpenPlan => 'Открыть программу';

  @override
  String get myPlansBrowseHint => 'Каталог программ и активация купленных';

  @override
  String get myPlansActivated => 'Эта программа теперь активна.';

  @override
  String get downloadFailed => 'Не удалось загрузить тренировочную программу.';

  @override
  String get sessions => 'Сессии';

  @override
  String get thisPhone => 'Этот телефон';

  @override
  String get revokeSession => 'Выйти';

  @override
  String get signOutEverywhere => 'Выйти везде';

  @override
  String get signOut => 'Выйти';

  @override
  String get signOutUnsavedTitle => 'Изменения не сохранены в аккаунте';

  @override
  String get signOutUnsavedBody =>
      'Не удалось отправить тренировочный план или его значения. Проверь подключение к интернету. Если выйти сейчас, эти изменения будут потеряны.';

  @override
  String get legalSection => 'Правовое';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get termsOfUse => 'Условия использования';

  @override
  String get tabProgression => 'Прогресс';

  @override
  String get appBarProgression => 'Прогресс';

  @override
  String get progressionEmpty =>
      'Начни тренироваться. Данные прогресса появятся после как минимум двух тренировок.';

  @override
  String progressionStrengthHint(String unit) {
    return '$unit × повторения';
  }

  @override
  String get progressionRepetitions => 'Повторения';

  @override
  String get progressionTime => 'Время';

  @override
  String get performancePrevious => 'Предыдущая тренировка';

  @override
  String get performanceCurrent => 'Эта тренировка';

  @override
  String get progressionPerformance => 'Нагрузка';

  @override
  String get progressionPerformanceHint =>
      'Пиковый пульс и снижение за 60 секунд. В EMOM — до следующей минуты.';

  @override
  String get progressionPeak => 'Пик';

  @override
  String get progressionDrop => 'Падение';

  @override
  String get chartExercise => 'Упражнение';

  @override
  String get chartDifference => 'Разница';

  @override
  String get chartOfMaximum => 'От максимума';

  @override
  String get chartZone => 'Зона';

  @override
  String get cardioSetupTitle => 'Настройка кардио';

  @override
  String get cardioSetupType => 'Тип';

  @override
  String get cardioSprint => 'Спринт';

  @override
  String get cardioSteady => 'Темп';

  @override
  String get cardioZoneTab => '2-я зона';

  @override
  String get cardioWindow => 'Окно';

  @override
  String get cardioEvery => 'Каждые';

  @override
  String get cardioZoneDuration => 'Длительность';

  @override
  String cardioMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String cardioSprintSummary(String rest, int rounds) {
    return '10 с спринт · $rest отдых · $rounds кругов';
  }

  @override
  String cardioSteadySummary(String rest, int rounds) {
    return '$rest отдых · $rounds кругов';
  }

  @override
  String get cardioEasyPace => 'Лёгкий темп';

  @override
  String cardioEasyMark(String time) {
    return '$time легко';
  }

  @override
  String get cardioSprintMark => '10 с\nспринт';

  @override
  String cardioSprintLap(int seconds) {
    return '${seconds}s спринт';
  }

  @override
  String cardioTempoLap(int seconds) {
    return '${seconds}s тяжело';
  }

  @override
  String get cardioSprintHint =>
      'Сначала легко. Спринт 5-10 с в конце окна. Окно от 3:00 до 1:00. Число кругов задаёшь сам.';

  @override
  String get cardioSteadyHint =>
      'Сначала легко. 15–30 с на 70–80 % в конце каждого окна, каждые 1:30–3:00. Около 30 мин.';

  @override
  String get cardioZoneHint =>
      '30–60 минут во 2-й зоне. Восстановление, без цели по прогрессу.';

  @override
  String get cardioSprintSession => 'Спринтерские интервалы';

  @override
  String get cardioSteadySession => 'Темп 70–80 %';

  @override
  String get progressionHeart => 'Пульс';

  @override
  String get progressionMeanPeak => 'Средний пик BPM';

  @override
  String get progressionAfterMinute => 'Через 1 мин';

  @override
  String get progressionBeforeMinute => 'Перед минутой';

  @override
  String get personalizedPlanTitle => 'Персональный план';

  @override
  String get personalizedPlanIntro =>
      'Введи результаты тестов, и таблицы ниже сразу пересчитаются. Числа в полях — это пример.';

  @override
  String get programSetPlan => 'Настроить план';

  @override
  String get programSetConfirm => 'Подтвердить';

  @override
  String get programSetEndsPrevious =>
      'Предыдущий план завершится. Выполненные тренировки останутся в истории.';

  @override
  String get programSetStrengthOnly =>
      'План начнётся с силовой фазы: настроится только силовая, остальные тренировки не изменятся.';

  @override
  String get programSetOverwrites =>
      'План начнётся с 1-й недели и заменит текущие настройки тренировок.';

  @override
  String get programLength => 'Подготовка (месяцы)';

  @override
  String get programLengthLong => '4+';

  @override
  String get programTotalMonths => 'Всего месяцев';

  @override
  String get programDiscipline => 'Дисциплина';

  @override
  String get programMaxStrength => 'Максимальная сила';

  @override
  String get programMaxMode => 'Ввожу максимумы как';

  @override
  String get programMaxModeOneRepMax => '1RM (оценка)';

  @override
  String get programMaxModeTest => 'Тест 3–5RM';

  @override
  String get programLiftPullUp => 'Подтягивания, доп. вес (кг)';

  @override
  String get programLiftDip => 'Брусья, доп. вес (кг)';

  @override
  String get programLiftDeadlift => 'Становая тяга (кг)';

  @override
  String get programLiftSquat => 'Присед (кг)';

  @override
  String get programTestRepetitions => 'Повторения';

  @override
  String programEstimatedOneRepMax(String weight) {
    return '1RM ≈ $weight кг';
  }

  @override
  String get programEnduranceTests => 'Тесты силовой выносливости (повторения)';

  @override
  String get programEnduranceTestsNote =>
      'По результату теста рассчитывается старт EMOM, то есть повторения в минуту. Его можно изменить карандашом. Если в проверочном EMOM не удержишь его 5 минут, снизь его.';

  @override
  String get programTestOneSet => 'Максимум за один подход';

  @override
  String get programTestOneSetMinute => 'Максимум за подход, до 1 мин';

  @override
  String get programTestOneMinute => 'Максимум за 1 минуту';

  @override
  String get programEmomStart => 'Старт EMOM';

  @override
  String get programStartRestore => 'Вернуть рассчитанное число';

  @override
  String get programStartEdit => 'Изменить рассчитанное число';

  @override
  String programEmomFormulaCapped(int test, int divisor, int maximum) {
    return '$test ÷ $divisor, макс. $maximum';
  }

  @override
  String get programByFeelHint => 'Для Серебра и Бронзы — по возможностям.';

  @override
  String programFieldRange(int min, int max) {
    return '$min–$max';
  }

  @override
  String programPhaseNote(int total, int strength) {
    String _temp0 = intl.Intl.pluralLogic(
      strength,
      locale: localeName,
      other: '$strength недели',
      many: '$strength недель',
      few: '$strength недели',
      one: '$strength неделя',
    );
    return 'Если подготовка длится $total нед., сначала идёт силовая фаза с лёгким кардио: $_temp0. Затем следуют 12 недель комплексного плана. Таблица силы охватывает всю подготовку, остальные таблицы — последние 12 недель.';
  }

  @override
  String get programTablesNote =>
      'Таблицы ориентировочные. Если на какой-то неделе не получается повысить нагрузку, оставь её с этой недели прежней или вернись на предыдущий уровень и держи его. При поддержании сохраняй интенсивность, даже если подходов или повторений меньше.';

  @override
  String get programWeek => 'Неделя';

  @override
  String get programPhase => 'Фаза';

  @override
  String get programPhaseStrength => 'Силовая';

  @override
  String get programPhaseComplex => 'Комплексная';

  @override
  String get programStrengthTitle => 'Силовая тренировка';

  @override
  String get programStrengthPullUp => 'Подтягивания (доп. вес)';

  @override
  String get programStrengthDip => 'Брусья (доп. вес)';

  @override
  String get programStrengthDeadlift => 'Становая тяга';

  @override
  String get programStrengthSquat => 'Присед';

  @override
  String get programSets => 'Подходы × повторения';

  @override
  String get programSetsRegular => '3–5 × 3–5';

  @override
  String get programSetsDeload => '2 × 3–5 (разгрузка)';

  @override
  String programKg(String weight) {
    return '$weight кг';
  }

  @override
  String get programStrengthNote =>
      'Отдых между подходами 3 минуты. Добавляй вес, только если все подходы технически чистые, иначе оставайся на том же весе. Цель — около 90 % от 1RM, выше вес не поднимается.';

  @override
  String get programEmomTitle => 'EMOM';

  @override
  String get programEmomTargets => 'Повторения в минуту';

  @override
  String programEmomTarget(String exercise, int repetitions) {
    return '$exercise: $repetitions';
  }

  @override
  String programEmomTargetByFeel(String exercise) {
    return '$exercise: по возможностям';
  }

  @override
  String get programEmomBlock => 'Блок на упражнение';

  @override
  String get programEmomTotal => 'Всего';

  @override
  String programMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get programEmomChange => 'Что изменилось';

  @override
  String get programEmomStartWeek => 'Старт';

  @override
  String get programEmomLongerBlock =>
      'Блок на 1 мин длиннее, повторения те же';

  @override
  String get programEmomMoreRepetitions => 'Больше повторений, блок тот же';

  @override
  String programEmomAddedExercise(String change) {
    return '$change; плюс одно упражнение';
  }

  @override
  String get programEmomNote =>
      'В EMOM каждую неделю те же упражнения, что и в симуляции. Последнюю минуту каждого блока работай на максимум. За неделю растёт только что-то одно: блок или повторения. Если повысить не получается, оставь числа предыдущей недели.';

  @override
  String get programExercise => 'Упражнение';

  @override
  String get programLoad => 'Нагрузка';

  @override
  String get programLastMinute => 'Последняя минута блока';

  @override
  String get programLoadBodyWeight => 'вес тела';

  @override
  String programLoadPlate(int weight) {
    return 'блин $weight кг';
  }

  @override
  String programLoadKettlebell(int weight) {
    return 'гиря $weight кг';
  }

  @override
  String programLoadBarbell(int weight) {
    return 'штанга $weight кг';
  }

  @override
  String get programLoadLevelRules => 'по правилам уровня';

  @override
  String get programLastMinuteMaximum => 'максимум';

  @override
  String get programLastMinuteDip => 'добавь 5–10 и больше';

  @override
  String get programLastMinuteLegRaise => 'добавь 5–10';

  @override
  String get programLastMinuteSquat => '30 секунд на максимум';

  @override
  String get programLastMinuteLunge => 'добавь 4–6';

  @override
  String get programSimulationTitle => 'Симуляция';

  @override
  String get programExerciseCount => 'Количество упражнений';

  @override
  String get programExercises => 'Порядок';

  @override
  String get programWorkAndRest => 'Работа и отдых';

  @override
  String get programSimulationNote =>
      'Если следующий шаг по времени или упражнениям не получается, повтори предыдущую неделю и держи этот уровень.';

  @override
  String get programSimulationLevelNote =>
      'На уровнях Серебро и Бронза другие упражнения и веса, чем на уровне Золото. Точные условия — в официальных правилах IFBB (приложение B).';

  @override
  String get programSpeedFitTitle => 'SpeedFIT';

  @override
  String programSpeedFitAttempt(int number) {
    return 'Попытка $number';
  }

  @override
  String programSpeedFitAttemptRepetitions(int number, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повторения',
      many: '$count повторений',
      few: '$count повторения',
      one: '$count повторение',
    );
    return 'Попытка $number: $_temp0';
  }

  @override
  String get programSpeedFitNote =>
      'Три попытки с отдыхом 3–5 минут. Число — это повторения на каждой из трёх станций (бёрпи, подтягивания, выпады). Если больше не получается, оставь число предыдущей недели.';

  @override
  String get programSprintTitle =>
      'Спринтерские интервалы (15 минут, после силовой)';

  @override
  String get programSprintNote =>
      'Если более короткое окно не получается, оставайся на том, с которым справляешься.';

  @override
  String get programTempoTitle => 'Средние интервалы (30 минут, после EMOM)';

  @override
  String get programTempoNote =>
      'Если более длинная работа или более короткое окно не получаются, оставайся на уровне предыдущей недели.';

  @override
  String get programWindow => 'Окно';

  @override
  String get programWork => 'Работа';

  @override
  String programSprintWork(int seconds) {
    return '$seconds с на максимум';
  }

  @override
  String programTempoWork(int seconds) {
    return '$seconds с на 70–80 %';
  }

  @override
  String get programRest => 'Отдых';

  @override
  String get programCount => 'Количество';

  @override
  String homePlanWeek(int week, int total) {
    return 'Неделя $week из $total';
  }

  @override
  String homePlanTotal(int done, int total) {
    return 'Тренировки: $done из $total';
  }

  @override
  String homePlanWeekDone(int done, int total) {
    return 'Готово $done из $total';
  }

  @override
  String get homePlanWhole => 'Весь план';

  @override
  String get homePlanThisWeek => 'эта неделя';

  @override
  String homePlanStarts(String date) {
    return 'Начало: $date';
  }

  @override
  String homePlanToday(String date) {
    return 'Сегодня, $date';
  }

  @override
  String get homePlanDone => 'Готово';

  @override
  String get homePlanMissed => 'Пропущено';

  @override
  String get homePlanPartly => 'Частично';

  @override
  String homePlanPartsDone(int done, int total) {
    return '$done из $total';
  }

  @override
  String homePlanParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count части',
      many: '$count частей',
      few: '$count части',
      one: '$count часть',
    );
    return '$_temp0';
  }

  @override
  String homePlanExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count упражнения',
      many: '$count упражнений',
      few: '$count упражнения',
      one: '$count упражнение',
    );
    return '$_temp0';
  }

  @override
  String get homePlanStartTraining => 'Начать тренировку';

  @override
  String get homePlanMove => 'Перенести на другой день';

  @override
  String get homePlanMoveHint =>
      'Два дня поменяются местами, только на этой неделе.';

  @override
  String get homePlanMoveNone => 'На этой неделе больше нет дня для переноса.';

  @override
  String get homePlanMenu => 'Параметры плана';

  @override
  String get homePlanCalendar => 'Показать календарь тренировок';

  @override
  String get homePlanEditDays => 'Изменить дни тренировок';

  @override
  String get homePlanEnd => 'Завершить план';

  @override
  String get homePlanEndBody =>
      'План исчезнет с главного экрана. Выполненные тренировки останутся в истории.';

  @override
  String get homePlanFinished => 'План завершён';

  @override
  String homePlanFinishedBody(int done, int total) {
    return 'Выполнено тренировок: $done из $total. В завершение пройди итоговый тест, а затем настрой новый план.';
  }

  @override
  String get homePlanNewPhase => 'Новый формат плана';

  @override
  String get homePlanChooseDays => 'Выбрать дни тренировок';

  @override
  String get homePlanCreate => 'Создай персональный план';

  @override
  String get homePlanCreateBody =>
      'Введи результаты тестов, и приложение распланирует тренировки и веса на каждую неделю. Почему план построен именно так, объясняет тренировочная программа.';

  @override
  String get homePlanCreateAction => 'Создать план';

  @override
  String get programContinueReading => 'Продолжить чтение';

  @override
  String get programStartReading => 'Начать чтение';

  @override
  String get programGroupQuickStart => 'Быстрый старт';

  @override
  String get programGroupMethod => 'Методика';

  @override
  String get programGroupChapters => 'Главы';

  @override
  String get programGroupAppendices => 'Приложения';

  @override
  String get programUnderMinute => 'до 1 мин';

  @override
  String get programPartRead => 'Прочитано';

  @override
  String programPartsRead(int done, int total) {
    return 'Прочитано $done из $total';
  }

  @override
  String get programBackToContents => 'Назад к содержанию';

  @override
  String get homePlanRead => 'Читать программу';

  @override
  String get homeTutorialReplay => 'С чего начать';

  @override
  String get homeTutorialRead => 'Сначала прочитай программу';

  @override
  String get homeTutorialCreate => 'Затем создай персональный план';

  @override
  String homePlanPartDone(String training) {
    return 'Готово: $training';
  }

  @override
  String homePlanNextToday(String training) {
    return 'Дальше в плане на сегодня: $training';
  }

  @override
  String get homePlanBackHome => 'На главную';

  @override
  String get homePlanAllTrainings => 'Все тренировки';

  @override
  String get programPhaseTitleStrength => 'Силовая фаза';

  @override
  String get programPhaseTitleComplex => 'Комплексная фаза';

  @override
  String get programPhaseTitleFinalMonth => 'Последний месяц';

  @override
  String get programPhaseStrengthStart =>
      'Три силовые тренировки в неделю, между ними лёгкое кардио.';

  @override
  String get programPhaseComplexStart =>
      'План переходит к следующей части. Неделя в ней объединяет силовую, EMOM и симуляцию соревнования, поэтому дни распределены иначе.';

  @override
  String get programPhaseFinalMonthStart =>
      'План переходит к последней части. В последние четыре недели по две симуляции в неделю и ни одного выходного, поэтому дни распределены иначе.';

  @override
  String get programDaysTitle => 'Дни тренировок';

  @override
  String get programTutorialReplay => 'Как изменить дни';

  @override
  String get programTutorialTurn => 'Поверни колесо, чтобы сдвинуть всю неделю';

  @override
  String get programTutorialSwap =>
      'Перетащи день на другой, и они поменяются местами';

  @override
  String get programTutorialRest =>
      'Нажми на лёгкое кардио, чтобы сделать день выходным';

  @override
  String get programTutorialNext => 'Далее';

  @override
  String get programTutorialDone => 'Понятно';

  @override
  String get programTutorialSkip => 'Пропустить';

  @override
  String programDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировки в неделю',
      many: '$count тренировок в неделю',
      few: '$count тренировки в неделю',
      one: '$count тренировка в неделю',
    );
    return '$_temp0';
  }

  @override
  String get programDaysRotate => 'Колесо для сдвига тренировок';

  @override
  String get programDaysReset => 'Сбросить по умолчанию';

  @override
  String get programDaysRecovery =>
      'Тяжёлые дни идут подряд чаще, чем рекомендует план. Если можешь, оставь между ними более лёгкий день.';

  @override
  String get programDaysOverview => 'Что входит в неделю';

  @override
  String get programDaysStart => 'Начало плана';

  @override
  String get programDaysEnd => 'Конец плана';

  @override
  String get programDaysChangeEnd => 'Изменить дату окончания';

  @override
  String programPeriod(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks недели',
      many: '$weeks недель',
      few: '$weeks недели',
      one: '$weeks неделя',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: ' и $days дня',
      many: ' и $days дней',
      few: ' и $days дня',
      one: ' и $days день',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get programCompetition => 'Это день соревнования';

  @override
  String get programCompetitionHint =>
      'Последние 4 дня перед ним: лёгкое кардио, сила + спринты, тест на 90 % и мобильность + лёгкое кардио.';

  @override
  String get programCompetitionDay => 'День соревнования';

  @override
  String get programPartCompetitionTest => 'Тест Fitness Challenge';

  @override
  String get programCompetitionTestHint => 'Работай на 90 %, не на максимум.';

  @override
  String get programPartMobilityCardio => 'Мобильность + Лёгкое кардио';

  @override
  String programZoneDetail(int minutes) {
    return '$minutes мин во 2-й зоне';
  }

  @override
  String get programPlanPreview => 'Посмотреть весь план';

  @override
  String get programMarkSimulation => 'Сим.';

  @override
  String get programMarkTest => 'Тест';

  @override
  String get programMarkCardio => 'Кардио';

  @override
  String get programDaysToday => 'Сегодня';

  @override
  String get programMobilityHint =>
      'Начни с лёгкой мобильности, без утомления.';

  @override
  String get programDaysRecalculated =>
      'Тренировки начиная с этой даты пересчитаются под новое окончание, поэтому веса и повторения могут резко измениться. Завершённые недели останутся.';

  @override
  String get programDaysValidFrom => 'Действует с';

  @override
  String get programDaysChangeStart => 'Изменить дату начала';

  @override
  String get programDaysCreate => 'Создать расписание';

  @override
  String get programDaysSave => 'Сохранить расписание';

  @override
  String get programDayRest => 'Выходной';

  @override
  String get programPartStrength => 'Сила';

  @override
  String programPartStrengthLetter(String letter) {
    return 'Сила $letter';
  }

  @override
  String get programPartHalfStrength => 'Короткая силовая';

  @override
  String get programPartHalfEmom => 'Короткий EMOM';

  @override
  String get programPartSprint => 'Спринты';

  @override
  String get programPartTempo => 'Темп 70–80 %';

  @override
  String get programPartSimulation => 'Симуляция';

  @override
  String get programPartEasySimulation => 'Лёгкая симуляция';

  @override
  String get programPartLightCardio => 'Лёгкое кардио';

  @override
  String get programShortTempo => 'Темп';

  @override
  String get programShortLight => 'Лёгкий';

  @override
  String programSpeedFitDetail(String repetitions) {
    return '3 попытки, повторения: $repetitions';
  }

  @override
  String programIntervalDetail(int count, int work, String window) {
    return '$count × $work с каждые $window';
  }

  @override
  String programSimulationDetail(String work, String rest) {
    return '$work работа / $rest отдых';
  }

  @override
  String get programEasySimulationHint => 'Работай легче, с запасом.';

  @override
  String get programLightCardioDetail =>
      '30–60 мин во 2-й зоне, плюс мобильность или реабилитация';

  @override
  String programSetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подхода',
      many: '$count подходов',
      few: '$count подхода',
      one: '$count подход',
    );
    return '$_temp0';
  }

  @override
  String programAccessory(int sets, String exercises) {
    return 'Дополнительные упражнения, $sets × 6–10: $exercises';
  }

  @override
  String get programAccessoryA =>
      'тяга лёжа, армейский жим, подъём корпуса с весом';

  @override
  String get programAccessoryB =>
      'подъём на бицепс, отжимания на кольцах, мах гирей';

  @override
  String get programAccessoryC => 'отжимания, выпады с гантелями, рывок гири';

  @override
  String get programSetNextStep =>
      'На следующем шаге распределишь тренировки по неделе.';

  @override
  String programActive(String date) {
    return 'Твой план действует с $date. Он на главном экране.';
  }

  @override
  String homePlanGoTo(String training) {
    return 'Перейти: $training';
  }

  @override
  String get programPartCardioSprints => 'Кардио-спринты';

  @override
  String speedFitAttemptOf(int number, int total) {
    return 'Попытка $number/$total';
  }

  @override
  String get speedFitNoPulse => 'В этой попытке пульс не записан.';

  @override
  String speedFitFaster(String amount) {
    return 'На $amount быстрее предыдущей попытки';
  }

  @override
  String speedFitSlower(String amount) {
    return 'На $amount медленнее предыдущей попытки';
  }

  @override
  String get speedFitSameTime => 'То же время, что и в предыдущей попытке';

  @override
  String speedFitDeleteAttempt(int number, int total) {
    return 'Удалить попытку $number/$total';
  }

  @override
  String get speedFitDeleteAttemptBody =>
      'Удалить с телефона только эту попытку? Остальные останутся. На сервере она останется и будет отмечена как удалённая на устройстве.';

  @override
  String get speedFitRecovery => 'Восстановление';

  @override
  String get speedFitRecoveryHint =>
      'Стой или медленно ходи. Измеряется снижение пульса.';

  @override
  String get speedFitRecoverySkip => 'Пропустить';

  @override
  String get speedFitStopReps => 'Повторения на станции';

  @override
  String get speedFitRepsHint =>
      'Сравниваются только попытки с одинаковым числом повторений.';

  @override
  String get stationRepsHint =>
      'Запиши засчитанные повторения на каждой станции.';

  @override
  String get stationRepsTotal => 'Всего';

  @override
  String get progressLayoutList => 'Показать списком';

  @override
  String get progressLayoutGrid => 'Показать маленькие графики';

  @override
  String get progressStrengthHint =>
      'Максимум, рассчитанный по каждому подходу';

  @override
  String get progressEmomHint => 'Повторения за весь блок';

  @override
  String get progressGroupSimulation => 'Симуляция и SpeedFIT';

  @override
  String progressSimulationOf(String level) {
    return 'Симуляция: $level';
  }

  @override
  String get progressGroupRecovery => 'Восстановление за 60 секунд';

  @override
  String get progressRecoveryHint =>
      'Насколько снижается пульс. Чем больше, тем лучше.';

  @override
  String progressWeek(int week, int count) {
    return 'Неделя $week из $count';
  }

  @override
  String progressPlanSummary(int keeping, int compared) {
    return 'Упражнения не ниже плана: $keeping из $compared';
  }

  @override
  String get progressAdviceTitle => 'Совет программы';

  @override
  String progressAdviceReduce(String names) {
    return 'Вторую неделю снижается: $names. Если чувствуешь ещё и усталость, снизь нагрузку на один шаг.';
  }

  @override
  String progressAdviceHold(String names) {
    return 'Оставь те же числа: $names.';
  }

  @override
  String get progressAdviceOthers => 'Остальные упражнения продолжай по плану.';

  @override
  String get progressAdviceGoOn => 'Продолжай по плану.';

  @override
  String get progressBelow => 'ниже плана';

  @override
  String get progressWithin => 'по плану';

  @override
  String get progressAbove => 'выше плана';

  @override
  String get progressEstimatedMax => 'Расчётный максимум';

  @override
  String get progressEstimatedMaxHint =>
      'Каждый подход пересчитывается в 1RM: 3 повторения — это 93 %, 4 — 90 %, 5 — 87 %.';

  @override
  String get progressStrengthBand =>
      'Минимум — 3 повторения в каждом подходе с запланированным весом, отлично — 5.';

  @override
  String get progressVolume => 'Объём';

  @override
  String get progressEmomBand =>
      'Отлично — это план текущей недели, минимум — план двумя неделями ранее. Короткий EMOM в конце недели не учитывается.';

  @override
  String get progressStationPace => 'Повторения в минуту';

  @override
  String get progressStationPaceHint =>
      'В программе симуляция становится длиннее, поэтому сравниваются повторения в минуту.';

  @override
  String get progressStationTotal => 'Всего повторений';

  @override
  String get progressSessionLength => 'Длительность тренировки';

  @override
  String progressRepetitionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повторения',
      many: '$count повторений',
      few: '$count повторения',
      one: '$count повторение',
    );
    return '$_temp0';
  }

  @override
  String get progressRepetitionsUnknown => 'Без числа повторений';

  @override
  String get progressSpeedFitHint =>
      'Лучшая попытка дня с тем же числом повторений. Чем ниже, тем быстрее.';

  @override
  String get progressDrop => 'Снижение за 60 секунд';

  @override
  String get progressDropHint =>
      'Пик каждого отрезка минус пульс через минуту после него, среднее за тренировку.';

  @override
  String get progressDropEmom => 'Снижение перед минутой';

  @override
  String get progressDropEmomHint =>
      'Пик каждой минуты минус пульс прямо перед следующей, среднее за тренировку.';

  @override
  String get progressActual => 'Твой результат';

  @override
  String get progressPlanHigh => 'Отлично';

  @override
  String get progressPlanLow => 'Минимум';

  @override
  String get progressPlanRange => 'План на неделю';

  @override
  String get progressTestedMax => 'Максимум из первого теста';

  @override
  String get progressTrainings => 'Тренировки';
}
