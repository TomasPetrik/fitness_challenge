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
  String get chooseProtocol => 'Выберите протокол тренировки';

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
      'Bluetooth выключен. Включите его, чтобы читать нагрудный датчик.';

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
      'Включите его, чтобы найти нагрудные датчики.';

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
      'Бёрпи и жим, подтягивания и выпады. По десять повторений. Закончите как можно быстрее.';

  @override
  String get speedFitAbout => 'О дисциплине Speed Fit';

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
  String get phaseGetReady => 'Приготовьтесь';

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
      'Обновите Petrik Fitness, чтобы продолжить пользоваться приложением.';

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
      'Запишите повторения каждой минуты. Первая минута заполнит остальные, пока не измените одну из них.';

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
    return 'Приготовьтесь к кругу $round';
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
    return 'Приготовьтесь к упражнению $exercise';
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
  String get connectChestStrap => 'Подключите нагрудный датчик';

  @override
  String get currentHeartRate => 'Текущий пульс';

  @override
  String get bpm => 'уд/мин';

  @override
  String get connectStrapHint =>
      'Подключите нагрудный датчик, чтобы видеть пульс.';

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
      'Развивайте и сохраняйте максимальную силу. Подтягивание, брусья и становая тяга или присед. Отдыхайте столько, сколько нужно следующей тяжёлой серии.';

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
      'У вас пока нет купленной тренировочной программы. Откройте каталог, чтобы начать.';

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
    return 'Укажите возраст от $min до $max.';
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
      'Для точного измерения смочите электроды ремня водой и закрепите датчик прямо под грудью.';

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
    return 'Приготовьтесь к подходу $set';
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
      'Между разминочными подходами отдыхайте 1–2 минуты.';

  @override
  String strengthWarmupPlannedLoad(String unit) {
    return 'Плановая рабочая нагрузка ($unit)';
  }

  @override
  String get strengthWarmupPlannedHint =>
      'Из прошлой тренировки или плана. Измените, если сегодня другой вес.';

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
  String get weightsHint => 'Напишите вес и повторения в каждом подходе.';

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
    return 'Укажите вес от $min до $max $unit.';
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
  String get paywallTitle => 'Unlock Premium';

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
  String get paywallLifetime => 'Lifetime';

  @override
  String get paywallPerMonth => 'в месяц';

  @override
  String get paywallPerYear => 'в год';

  @override
  String get paywallOnce => 'разово';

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
  String get paywallPriceUnavailable => 'Недоступно';

  @override
  String paywallYearlyUpsell(String difference) {
    return 'За $difference сверху — программа Beginner и Premium навсегда.';
  }

  @override
  String get paywallPriceSuffixOnce => '/ one-time';

  @override
  String get paywallPriceSuffixMonth => '/ month';

  @override
  String get paywallPriceSuffixYear => '/ year';

  @override
  String get paywallContinue => 'Продолжить';

  @override
  String get paywallSkip => 'Пропустить';

  @override
  String get paywallClose => 'Закрыть';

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
  String get progressionVolumeEmom => 'Повторения × минуты';

  @override
  String get progressionWork => 'Работа';

  @override
  String get progressionExercises => 'Упражнения';

  @override
  String get progressionRepetitions => 'Повторения';

  @override
  String get progressionTime => 'Время';

  @override
  String get progressionAverageHeart => 'Средний пульс';

  @override
  String get performancePrevious => 'Предыдущая тренировка';

  @override
  String get performanceCurrent => 'Эта тренировка';

  @override
  String get progressionPerformance => 'Нагрузка';

  @override
  String get progressionPerformanceHint =>
      'Пик пульса и падение до начала следующего усилия.';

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
  String get progressionPulseDrop => 'Падение пульса';

  @override
  String get progressionInterval => 'Работа и отдых';

  @override
  String get progressionSessionTiming => 'Длительность, работа и отдых';

  @override
  String get progressionRest => 'Отдых';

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
  String get progressionMeanDrop => 'Среднее падение';

  @override
  String get progressionMeanFloor => 'Средняя нижняя граница';

  @override
  String get progressionAfterMinute => 'Через 1 мин';

  @override
  String get progressionAfterRest => 'После отдыха';

  @override
  String get progressionBeforeMinute => 'Перед минутой';

  @override
  String get personalizedPlanTitle => 'Персональный план';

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
}
