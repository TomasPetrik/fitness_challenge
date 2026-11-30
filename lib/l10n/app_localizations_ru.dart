// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get tabTraining => 'Тренировка';

  @override
  String get tabHistory => 'История';

  @override
  String get tabSettings => 'Настройки';

  @override
  String get appBarTraining => 'Тренировка';

  @override
  String get appBarHistory => 'История';

  @override
  String get appBarSettings => 'Настройки';

  @override
  String get appBarHeartRate => 'Пульс';

  @override
  String get appBarBleScan => 'Нагрудные датчики';

  @override
  String get appBarDetail => 'Детали';

  @override
  String get appBarActiveTraining => 'Активная тренировка';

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
  String get vibration => 'Вибрация';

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
  String get intervals => 'Интервалы';

  @override
  String get standardDetail =>
      'Работа и отдых точными кругами. Шесть упражнений этого уровня.';

  @override
  String get standardSpec => '6 упражнений · 6 кругов · 2:00 / 2:00';

  @override
  String emomDetail(String standard) {
    return 'Одно упражнение каждую минуту, шесть упражнений уровня $standard.';
  }

  @override
  String get emomSpec => '6 упражнений · по 1:00';

  @override
  String get sprintProtocol => 'Спринт-протокол';

  @override
  String get forTime => 'На время';

  @override
  String get speedFitDetail =>
      'Бёрпи, подтягивания и выпады. По десять повторений.';

  @override
  String get speedFitSpec => '3 упражнения · 10 повторений';

  @override
  String get intervalTraining => 'Интервальная тренировка';

  @override
  String get conditioning => 'Кондиция';

  @override
  String get cardioDetail =>
      'Короткие тяжёлые отрезки и короткий отдых для кондиции и VO2Max.';

  @override
  String get cardioSpec => '8 кругов · 0:45 / 0:15';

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
  String get allowBluetooth => 'Разрешить Bluetooth';

  @override
  String get noStrapConnected => 'Датчик не подключён.';

  @override
  String get findStrap => 'Найти датчик';

  @override
  String get connected => 'Подключено';

  @override
  String sensorLocation(String location) {
    return 'Датчик $location';
  }

  @override
  String averageBpm(String bpm) {
    return 'Среднее $bpm';
  }

  @override
  String maximumBpm(String bpm) {
    return 'Максимум $bpm';
  }

  @override
  String minimumBpm(String bpm) {
    return 'Минимум $bpm';
  }

  @override
  String get disconnect => 'Отключить';

  @override
  String get strapContact => 'Контакт датчика есть';

  @override
  String get noStrapContact => 'Нет контакта датчика';

  @override
  String energyKj(int energy) {
    return 'Энергия $energy кДж';
  }

  @override
  String rrIntervals(String intervals) {
    return 'RR $intervals мс';
  }

  @override
  String get locationOther => 'другое';

  @override
  String get locationChest => 'грудь';

  @override
  String get locationWrist => 'запястье';

  @override
  String get locationFinger => 'палец';

  @override
  String get locationHand => 'кисть';

  @override
  String get locationEar => 'мочка уха';

  @override
  String get locationFoot => 'стопа';

  @override
  String get age => 'Возраст';

  @override
  String restBpm(String bpm) {
    return 'Покой $bpm';
  }

  @override
  String maxHr(String bpm) {
    return 'Макс. $bpm';
  }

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
  String duration(String time) {
    return 'Длительность $time';
  }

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
  String get reset => 'Сброс';

  @override
  String get work => 'Работа';

  @override
  String get rest => 'Отдых';

  @override
  String totalDuration(String time) {
    return 'Всего $time';
  }

  @override
  String get difficultyHint => 'Сложность. Более длинный интервал тяжелее.';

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
  String get endTimerBody => 'Текущий таймер остановится и сбросится.';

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
      'Бёрпи, подтягивания и выпады. По десять повторений. Закончите как можно быстрее.';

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
  String roundsHint(int rounds) {
    return 'Круги $rounds, обычно 2–6';
  }

  @override
  String get updateAvailable => 'Доступно обновление';

  @override
  String get updateAvailableBody => 'Доступна новая версия Fitness Challenge.';

  @override
  String get later => 'Позже';

  @override
  String get update => 'Обновить';

  @override
  String get updateRequired => 'Нужно обновление';

  @override
  String get updateRequiredBody =>
      'Обновите Fitness Challenge, чтобы продолжить пользоваться приложением.';

  @override
  String get updateApp => 'Обновить Fitness Challenge';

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
      'Запишите, сколько повторений вы сделали в каждом упражнении.';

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
    return 'EMOM $current из $total';
  }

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
  String get noHeartRateYet => 'Пульса пока нет';

  @override
  String beatsPerMinute(int bpm) {
    return '$bpm ударов в минуту';
  }

  @override
  String get unknownStrap => 'Неизвестный датчик';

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
  String historyHighZones(int percent) {
    return '$percent% в Z4 / Z5';
  }
}
