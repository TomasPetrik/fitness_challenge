import 'dart:async';
import 'dart:math' as math;

import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/saved_straps_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_session.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/core/debug/api_call_log.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Local, deterministic fixtures for screenshot export.
///
/// Nothing here is written to the API or to a real account.
/// Dates sit in October and November 2026 so, from mid-December 2026 onward,
/// history labels use absolute dates instead of weekday names.
abstract final class GoldenTestData {
  static const String planProductId = '01a2f3c0-7c11-7a11-9c01-000000000049';

  static final DateTime anchor = DateTime(2026, 11, 20, 18, 5);

  static const AthleteProfile profile = AthleteProfile(
    ageYears: 34,
    sex: Sex.male,
    weightKg: 78,
    restingBpm: 52,
    standards: <TrainingStandard>[
      TrainingStandard.bronze,
      TrainingStandard.silver,
      TrainingStandard.gold,
    ],
  );

  static const AthleteProfile profileGoldOnly = AthleteProfile(
    ageYears: 34,
    sex: Sex.male,
    weightKg: 78,
    restingBpm: 52,
    standards: <TrainingStandard>[TrainingStandard.gold],
  );

  static const AthleteProfile accountProfile = AthleteProfile(
    ageYears: 36,
    sex: Sex.male,
    weightKg: 81,
    restingBpm: 54,
    standards: <TrainingStandard>[
      TrainingStandard.silver,
      TrainingStandard.gold,
    ],
  );

  static const AccountSession member = AccountSession(
    email: 'mara.novak@example.com',
    premium: true,
    programs: <PurchasedProgram>[
      PurchasedProgram(id: planProductId, name: 'PROFESSIONAL'),
    ],
  );

  /// Signed in, no Premium and no owned training plan.
  static const AccountSession free = AccountSession(
    email: 'mara.novak@example.com',
    premium: false,
    programs: <PurchasedProgram>[],
  );

  static const List<SavedStrap> straps = <SavedStrap>[
    SavedStrap(id: 'polar-h10-8f2a', name: 'Polar H10'),
    SavedStrap(id: 'polar-h9-11c4', name: 'Polar H9'),
  ];

  static const HeartRateDevice polarH10 = HeartRateDevice(
    id: 'polar-h10-8f2a',
    name: 'Polar H10',
    connectionStatus: HeartRateConnectionStatus.connected,
    signalStrength: -58,
    sensorLocation: HeartRateSensorLocation.chest,
  );

  static const HeartRateDevice polarH9 = HeartRateDevice(
    id: 'polar-h9-11c4',
    name: 'Polar H9',
    connectionStatus: HeartRateConnectionStatus.disconnected,
    signalStrength: -74,
    sensorLocation: HeartRateSensorLocation.chest,
  );

  static final HeartRateSession liveSession = HeartRateSession(
    chartSamples: _pulse(
      anchor,
      const Duration(minutes: 4),
      floor: 142,
      peak: 176,
    ),
    sampleCount: 16,
    bpmSum: 16 * 158,
    latest: HeartRateMeasurement(bpm: 164, timestamp: anchor),
    minBpm: 142,
    maxBpm: 176,
  );

  /// Snapshot of GET /api/v1/products. The export does not call the API.
  static const List<CatalogProduct> catalog = <CatalogProduct>[
    CatalogProduct(
      id: '01a23b76-bb8e-7160-896f-170f6c3958df',
      name: 'ZAČIATOČNÍK',
      productKind: CatalogProduct.kindPlan,
      priceLabel: '€29.00',
      priceSuffix: '/ jednorazovo',
      includesPremium: true,
      subtitle: 'Ešte bez prvého opakovania',
      description:
          'Ak ešte nespravíš 1 čistý zhyb alebo 1 dip. Plán ťa dostane k prvému opakovaniu.',
      points: <String>[
        'Základy drepu, tlaku a ťahu',
        'Pripravené na 3 tréningy týždenne',
        'Inštruktážne videá v programe a appke',
      ],
      googleProductId: 'plan_beginner',
      appleProductId: 'com.petrixon.fch.program1.lifetime',
    ),
    CatalogProduct(
      id: '01a2390c-d897-7ccb-9f3b-081c23f74ac7',
      name: 'POKROČILÝ',
      productKind: CatalogProduct.kindPlan,
      priceLabel: '€39.00',
      priceSuffix: '/ jednorazovo',
      includesPremium: true,
      subtitle: 'Už máš prvé opakovania',
      description:
          'Ak dáš aspoň 1 čistý zhyb a 1 dip, ale ešte nie dlhú sériu.',
      points: <String>[
        'Progresívna lineárna periodizácia',
        'Komplexné testovanie 1RM maxím',
        'Regeneračné a dychové protokoly',
      ],
      googleProductId: 'plan_advanced',
      appleProductId: 'com.petrixon.fch.program2.lifetime',
    ),
    CatalogProduct(
      id: planProductId,
      name: 'PROFESSIONAL',
      productKind: CatalogProduct.kindPlan,
      priceLabel: '€49.00',
      priceSuffix: '/ jednorazovo',
      includesPremium: true,
      subtitle: 'Sériu už udržíš',
      description: 'Ak v jednom kuse dáš aspoň okolo 10 zhybov a 15 dipov.',
      points: <String>[
        'Vlnová špecializácia a mikropeaking',
        'Metabolická príprava pred pretekmi',
        'Dvojminútový test na konci plánu',
      ],
      googleProductId: 'plan_pro',
      appleProductId: 'com.petrixon.fch.program3.lifetime',
    ),
    CatalogProduct(
      id: '01a2f3c0-7c11-7a11-9c01-0000000000b1',
      name: 'PREMIUM MESAČNE',
      productKind: CatalogProduct.kindSubscription,
      priceLabel: '€7.99',
      priceSuffix: '/ mesiac',
      includesPremium: true,
      subtitle: 'Mesačne',
      description:
          'Knižnica tréningov, história a progres bez rozpisu tréningového plánu.',
      subscriptionPeriod: 'month',
      points: <String>[
        'Všetky typy tréningov v appke',
        'História, grafy a rekordy',
        'Bez rozpisu plánu po týždňoch',
      ],
      googleProductId: 'premium_monthly',
      appleProductId: 'com.petrixon.fch.premium.monthly',
    ),
    CatalogProduct(
      id: '01a2f3c0-7c11-7a11-9c01-0000000000b2',
      name: 'PREMIUM ROČNE',
      productKind: CatalogProduct.kindSubscription,
      priceLabel: '€39.99',
      priceSuffix: '/ rok',
      includesPremium: true,
      subtitle: 'Ročne',
      description: 'Ročné predplatné, rovnaký obsah ako mesačné.',
      subscriptionPeriod: 'year',
      featured: true,
      points: <String>[
        'Všetky typy tréningov v appke',
        'História, grafy a rekordy',
        'Bez rozpisu plánu po týždňoch',
      ],
      googleProductId: 'premium_yearly',
      appleProductId: 'com.petrixon.fch.premium.yearly',
    ),
  ];

  /// The export does not ask a store, so the snapshot prices stand in for it.
  static final Map<String, ProductDetails> storePrices =
      <String, ProductDetails>{
        for (final CatalogProduct product in catalog)
          product.id: ProductDetails(
            id: product.id,
            title: product.name,
            description: '',
            price: product.priceLabel,
            rawPrice: double.parse(product.priceLabel.substring(1)),
            currencyCode: 'EUR',
            currencySymbol: '€',
          ),
      };

  static final TrainingPlanDocument planDocument = TrainingPlanDocument(
    title: 'PROFESSIONAL',
    license: 'Osobná licencia pre mara.novak@example.com',
    chapters: const <TrainingPlanChapter>[
      TrainingPlanChapter(
        id: 'intro',
        title: '1. Úvod a filozofia tréningového programu',
        group: 1,
        startPage: 0,
        pageCount: 1,
      ),
      TrainingPlanChapter(
        id: 'testing',
        title: '2. Vstupné testovanie a stanovenie tréningovej úrovne',
        group: 2,
        startPage: 1,
        pageCount: 1,
      ),
      TrainingPlanChapter(
        id: 'discipline',
        title: '4. Fitness Challenge – športová disciplína',
        group: 3,
        startPage: 2,
        pageCount: 1,
      ),
      TrainingPlanChapter(
        id: 'tables',
        title: 'Príloha A – Testovacie protokoly a hodnotiace tabuľky',
        group: 4,
        startPage: 3,
        pageCount: 1,
      ),
    ],
    pages: const <TrainingPlanPage>[
      TrainingPlanPage(
        blocks: <TrainingPlanBlock>[
          TrainingPlanBlock(type: 'heading', level: 2, text: '1. Úvod a filozofia tréningového programu'),
          TrainingPlanBlock(type: 'heading', level: 3, text: '1.1 Predstavenie tréningového programu'),
          TrainingPlanBlock(
            type: 'paragraph',
            text:
                'Tri tréningy v týždni. Pondelok Gold na 2:00 / 2:00, streda sila '
                'a piatok EMOM 10 minút. Medzi sériami 3 minúty.',
          ),
          TrainingPlanBlock(type: 'heading', level: 3, text: '1.2 Štyri hlavné piliere fyzickej zdatnosti'),
          TrainingPlanBlock(
            type: 'paragraph',
            text:
                'Šesť stanovišť, šesť kôl. Cieľ je dokončiť prácu vnútri '
                'dvoch minút a zvyšok kola vydýchať.',
          ),
        ],
      ),
      TrainingPlanPage(
        blocks: <TrainingPlanBlock>[
          TrainingPlanBlock(type: 'heading', level: 2, text: '2. Vstupné testovanie a stanovenie tréningovej úrovne'),
          TrainingPlanBlock(type: 'heading', level: 3, text: '2.1 Účel vstupného testovania'),
          TrainingPlanBlock(
            type: 'paragraph',
            text:
                'Tri tréningy v týždni. Pondelok Gold na 2:00 / 2:00, streda sila '
                'a piatok EMOM 10 minút. Medzi sériami 3 minúty.',
          ),
          TrainingPlanBlock(type: 'heading', level: 3, text: '2.2 Testovanie výkonnosti'),
          TrainingPlanBlock(
            type: 'paragraph',
            text:
                'Šesť stanovišť, šesť kôl. Cieľ je dokončiť prácu vnútri '
                'dvoch minút a zvyšok kola vydýchať.',
          ),
        ],
      ),
      TrainingPlanPage(
        blocks: <TrainingPlanBlock>[
          TrainingPlanBlock(type: 'heading', level: 2, text: '4. Fitness Challenge – športová disciplína'),
          TrainingPlanBlock(type: 'heading', level: 3, text: '4.1 Charakteristika športovej disciplíny'),
          TrainingPlanBlock(
            type: 'paragraph',
            text:
                'Tri tréningy v týždni. Pondelok Gold na 2:00 / 2:00, streda sila '
                'a piatok EMOM 10 minút. Medzi sériami 3 minúty.',
          ),
        ],
      ),
      TrainingPlanPage(
        blocks: <TrainingPlanBlock>[
          TrainingPlanBlock(type: 'heading', level: 2, text: 'Príloha A – Testovacie protokoly a hodnotiace tabuľky'),
          TrainingPlanBlock(type: 'heading', level: 3, text: 'A.1 Referenčné hodnoty a výkonnostné parametre'),
          TrainingPlanBlock(
            type: 'paragraph',
            text:
                'Tri tréningy v týždni. Pondelok Gold na 2:00 / 2:00, streda sila '
                'a piatok EMOM 10 minút. Medzi sériami 3 minúty.',
          ),
        ],
      ),
    ],
  );

  static final List<ApiCallRecord> apiCalls = <ApiCallRecord>[
    ApiCallRecord(
      timestamp: DateTime(2026, 11, 20, 18, 4, 12),
      method: 'GET',
      path: '/api/me',
      statusCode: 200,
      durationMs: 84,
      responseBody: '{"email":"mara.novak@example.com","premium":true}',
    ),
    ApiCallRecord(
      timestamp: DateTime(2026, 11, 20, 18, 4, 40),
      method: 'GET',
      path: '/api/catalog',
      statusCode: 200,
      durationMs: 121,
      responseBody: '{"products":2}',
    ),
    ApiCallRecord(
      timestamp: DateTime(2026, 11, 18, 7, 16, 2),
      method: 'PUT',
      path: '/api/trainings',
      statusCode: 409,
      durationMs: 240,
      requestBody: '{"id":"gold-6"}',
      responseBody: '{"error":"conflict"}',
    ),
  ];

  static final List<SavedTraining> trainings = _buildTrainings();

  static List<SavedTraining> ofKind(TrainingKind kind) {
    return <SavedTraining>[
      for (final SavedTraining training in trainings)
        if (training.kind == kind) training,
    ];
  }

  static SavedTraining newest(TrainingKind kind) {
    final List<SavedTraining> rows = ofKind(kind);
    return rows.first;
  }

  /// Three finished sessions: one Gold, one EMOM, one strength.
  static List<SavedTraining> get few => <SavedTraining>[
    newest(TrainingKind.gold),
    newest(TrainingKind.emom),
    newest(TrainingKind.strength),
  ];

  static List<SavedTraining> _buildTrainings() {
    final rows = <SavedTraining>[
      for (final TrainingKind kind in TrainingKind.values)
        for (var index = 0; index < 8; index++) _session(kind, index),
    ];
    rows.sort(
      (SavedTraining a, SavedTraining b) => b.startedAt.compareTo(a.startedAt),
    );
    return List<SavedTraining>.unmodifiable(rows);
  }

  static SavedTraining _session(TrainingKind kind, int index) {
    final DateTime started = _startedAt(index);
    return switch (kind) {
      TrainingKind.gold ||
      TrainingKind.silver ||
      TrainingKind.bronze => _standard(kind, index, started),
      TrainingKind.emom => _emom(index, started),
      TrainingKind.speedFit => _speedFit(index, started),
      TrainingKind.cardio => _cardio(index, started),
      TrainingKind.strength => _strength(index, started),
      TrainingKind.lightCardio => _light(index, started),
    };
  }

  static DateTime _startedAt(int index) {
    const List<int> hours = <int>[6, 7, 12, 17, 18, 19, 16, 18];
    const List<int> minutes = <int>[40, 15, 10, 45, 30, 5, 20, 5];
    final DateTime day = anchor.subtract(Duration(days: (7 - index) * 4));
    return DateTime(day.year, day.month, day.day, hours[index], minutes[index]);
  }

  static SavedTraining _standard(
    TrainingKind kind,
    int index,
    DateTime started,
  ) {
    final StandardLevel level = switch (kind) {
      TrainingKind.silver => StandardLevel.silver,
      TrainingKind.bronze => StandardLevel.bronze,
      _ => StandardLevel.gold,
    };
    final List<int> base = switch (level) {
      StandardLevel.gold => const <int>[8, 6, 10, 8, 12, 6],
      StandardLevel.silver => const <int>[12, 10, 14, 12, 16, 8],
      StandardLevel.bronze => const <int>[6, 15, 12, 10, 16, 10],
    };
    final int bump = index ~/ 2;
    final List<int?> reps = <int?>[for (final int value in base) value + bump];
    const int work = 120;
    const int rest = 120;
    final List<EffortSpan> spans = _stations(
      start: started,
      count: 6,
      workSeconds: work,
      restSeconds: rest,
    );
    final Duration length = _length(spans);
    return SavedTraining(
      id: '${kind.name}-${index + 1}',
      startedAt: started,
      endedAt: started.add(length),
      samples: _pulse(started, length, floor: 132, peak: 178 + (index % 3)),
      kind: kind,
      exerciseReps: reps,
      exerciseMoves: <String>[
        for (final StandardMove move in level.moves) move.name,
      ],
      effortSpans: spans,
    );
  }

  static SavedTraining _emom(int index, DateTime started) {
    final int chin = 8 + index;
    final int dip = 6 + (index ~/ 2);
    const int chinMinutes = 6;
    const int dipMinutes = 4;
    final List<EffortSpan> spans = _stations(
      start: started,
      count: chinMinutes + dipMinutes,
      workSeconds: 60,
      restSeconds: 0,
    );
    return SavedTraining(
      id: 'emom-${index + 1}',
      startedAt: started,
      endedAt: started.add(const Duration(minutes: 10)),
      samples: _pulse(
        started,
        const Duration(minutes: 10),
        floor: 138,
        peak: 170,
      ),
      kind: TrainingKind.emom,
      exerciseReps: <int?>[chin, dip],
      emomCounts: const <int>[chinMinutes, dipMinutes],
      exerciseMoves: const <String>['goldChin', 'goldDips'],
      exerciseSetReps: <List<int?>>[
        List<int?>.filled(chinMinutes, chin),
        List<int?>.filled(dipMinutes, dip),
      ],
      effortSpans: spans,
    );
  }

  static SavedTraining _strength(int index, DateTime started) {
    final bool deadlift = index.isEven;
    final int chin = 8 + index;
    final int dip = 12 + index * 2;
    final int third = deadlift ? 80 + index * 4 : 70 + index * 3;
    final List<EffortSpan> spans = _strengthSpans(started);
    final Duration length = _length(spans);
    return SavedTraining(
      id: 'strength-${index + 1}',
      startedAt: started,
      endedAt: started.add(length),
      samples: _pulse(started, length, floor: 110, peak: 158),
      kind: TrainingKind.strength,
      exerciseWeights: <String>['$chin kg', '$dip kg', '$third kg'],
      exerciseSetReps: <List<int?>>[
        const <int?>[5, 5, 4, 4],
        const <int?>[6, 6, 5, 5],
        deadlift ? const <int?>[3, 3, 2, 2] : const <int?>[5, 5, 5, 4],
      ],
      exerciseMoves: <String>[
        'strengthChin',
        'strengthDip',
        deadlift ? 'strengthDeadlift' : 'strengthSquat',
      ],
      effortSpans: spans,
    );
  }

  static SavedTraining _speedFit(int index, DateTime started) {
    final int reps = 10 + (index ~/ 3);
    final List<EffortSpan> spans = _stations(
      start: started,
      count: 3,
      workSeconds: 45,
      restSeconds: 60,
    );
    final Duration length = Duration(minutes: 9 + (index % 3));
    return SavedTraining(
      id: 'speedFit-${index + 1}',
      startedAt: started,
      endedAt: started.add(length),
      samples: _pulse(started, length, floor: 150, peak: 186),
      kind: TrainingKind.speedFit,
      exerciseReps: <int?>[reps, reps, reps],
      exerciseMoves: const <String>[
        'goldBurpee',
        'speedFitPullUp',
        'speedFitLunge',
      ],
      effortSpans: spans,
    );
  }

  static SavedTraining _cardio(int index, DateTime started) {
    final bool sprint = index.isEven;
    final int work = sprint ? 8 : 20;
    final int rest = sprint ? 52 : 70;
    const int rounds = 8;
    final List<EffortSpan> spans = _stations(
      start: started,
      count: rounds,
      workSeconds: work,
      restSeconds: rest,
    );
    final Duration length = _length(spans);
    return SavedTraining(
      id: 'cardio-${index + 1}',
      startedAt: started,
      endedAt: started.add(length),
      samples: _pulse(
        started,
        length,
        floor: sprint ? 150 : 136,
        peak: sprint ? 188 : 168,
      ),
      kind: TrainingKind.cardio,
      cardioMode: sprint ? 'sprint' : 'steady',
      effortSpans: spans,
    );
  }

  static SavedTraining _light(int index, DateTime started) {
    final int minutes = 35 + index * 2;
    final Duration length = Duration(minutes: minutes);
    final List<EffortSpan> spans = _stations(
      start: started,
      count: 1,
      workSeconds: length.inSeconds,
      restSeconds: 0,
    );
    return SavedTraining(
      id: 'lightCardio-${index + 1}',
      startedAt: started,
      endedAt: started.add(length),
      samples: _pulse(started, length, floor: 112, peak: 138),
      kind: TrainingKind.lightCardio,
      cardioMode: 'zone2',
      effortSpans: spans,
    );
  }

  static List<HeartRateMeasurement> _pulse(
    DateTime start,
    Duration length, {
    required int floor,
    required int peak,
  }) {
    final int steps = math.max(4, length.inSeconds ~/ 20);
    final int span = math.max(1, peak - floor);
    return <HeartRateMeasurement>[
      for (var i = 0; i < steps; i++)
        HeartRateMeasurement(
          bpm: floor + ((math.sin(i / 2.4) + 1) / 2 * span).round(),
          timestamp: start.add(Duration(seconds: 20 * i)),
        ),
    ];
  }

  static List<EffortSpan> _stations({
    required DateTime start,
    required int count,
    required int workSeconds,
    required int restSeconds,
  }) {
    final spans = <EffortSpan>[];
    var cursor = start;
    for (var index = 0; index < count; index++) {
      final DateTime workEnd = cursor.add(Duration(seconds: workSeconds));
      spans.add(
        EffortSpan(
          phase: EffortPhase.work,
          exercise: index,
          round: 0,
          startedAt: cursor,
          endedAt: workEnd,
          prescribedSeconds: workSeconds,
        ),
      );
      cursor = workEnd;
      final bool last = index == count - 1;
      if (!last && restSeconds > 0) {
        final DateTime restEnd = cursor.add(Duration(seconds: restSeconds));
        spans.add(
          EffortSpan(
            phase: EffortPhase.rest,
            exercise: index,
            round: 0,
            startedAt: cursor,
            endedAt: restEnd,
            prescribedSeconds: restSeconds,
          ),
        );
        cursor = restEnd;
      }
    }
    return spans;
  }

  static List<EffortSpan> _strengthSpans(DateTime start) {
    final spans = <EffortSpan>[];
    var cursor = start;
    const int exercises = 3;
    const int sets = 4;
    const int work = 35;
    const int setRest = 90;
    const int exerciseRest = 150;
    for (var exercise = 0; exercise < exercises; exercise++) {
      for (var set = 0; set < sets; set++) {
        final DateTime workEnd = cursor.add(const Duration(seconds: work));
        spans.add(
          EffortSpan(
            phase: EffortPhase.work,
            exercise: exercise,
            round: set,
            startedAt: cursor,
            endedAt: workEnd,
            prescribedSeconds: work,
          ),
        );
        cursor = workEnd;
        final bool lastSet = set == sets - 1;
        final bool lastExercise = exercise == exercises - 1;
        if (lastSet && lastExercise) {
          break;
        }
        final int rest = lastSet ? exerciseRest : setRest;
        final DateTime restEnd = cursor.add(Duration(seconds: rest));
        spans.add(
          EffortSpan(
            phase: EffortPhase.rest,
            exercise: exercise,
            round: set,
            startedAt: cursor,
            endedAt: restEnd,
            prescribedSeconds: rest,
          ),
        );
        cursor = restEnd;
      }
    }
    return spans;
  }

  static Duration _length(List<EffortSpan> spans) {
    if (spans.isEmpty) {
      return Duration.zero;
    }
    return spans.last.endedAt.difference(spans.first.startedAt);
  }
}

/// In-memory history. [loadAll] hides deleted rows, matching the file store.
class MemoryTrainingHistoryRepository implements TrainingHistoryRepository {
  MemoryTrainingHistoryRepository(List<SavedTraining> items)
    : _items = List<SavedTraining>.of(items);

  final List<SavedTraining> _items;

  List<SavedTraining> _sorted(bool deleted) {
    final rows = <SavedTraining>[
      for (final SavedTraining training in _items)
        if (training.isDeleted == deleted) training,
    ];
    rows.sort(
      (SavedTraining a, SavedTraining b) => b.startedAt.compareTo(a.startedAt),
    );
    return rows;
  }

  @override
  Stream<List<TrainingSummary>> watchSummaries() async* {
    yield <TrainingSummary>[
      for (final SavedTraining training in _sorted(false))
        TrainingSummary.fromSaved(training),
    ];
  }

  @override
  Future<Map<String, TrainingCardExtras>> loadCardExtras() async {
    return <String, TrainingCardExtras>{
      for (final SavedTraining training in _sorted(false))
        training.id: TrainingCardExtras(
          samples: training.samples,
          effortSpans: training.effortSpans,
        ),
    };
  }

  @override
  Future<List<SavedTraining>> loadAll() async => _sorted(false);

  @override
  Future<List<SavedTraining>> loadDeleted() async => _sorted(true);

  @override
  Future<SavedTraining?> load(String id) async {
    for (final SavedTraining training in _items) {
      if (training.id == id && !training.isDeleted) {
        return training;
      }
    }
    return null;
  }

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {
    final int index = _items.indexWhere(
      (SavedTraining row) => row.id == training.id,
    );
    if (index < 0) {
      _items.add(training);
      return;
    }
    _items[index] = training;
  }

  @override
  Future<void> delete(String id) async {
    final int index = _items.indexWhere((SavedTraining row) => row.id == id);
    if (index < 0) {
      return;
    }
    _items[index] = _items[index].markDeleted(GoldenTestData.anchor);
  }
}

class ThrowingTrainingHistoryRepository implements TrainingHistoryRepository {
  const ThrowingTrainingHistoryRepository();

  @override
  Stream<List<TrainingSummary>> watchSummaries() {
    return Stream<List<TrainingSummary>>.error(
      StateError('local history unavailable'),
    );
  }

  @override
  Future<Map<String, TrainingCardExtras>> loadCardExtras() async {
    throw StateError('local history unavailable');
  }

  @override
  Future<List<SavedTraining>> loadAll() async {
    throw StateError('local history unavailable');
  }

  @override
  Future<List<SavedTraining>> loadDeleted() async => const <SavedTraining>[];

  @override
  Future<SavedTraining?> load(String id) async => null;

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {}

  @override
  Future<void> delete(String id) async {}
}

class HangingTrainingHistoryRepository implements TrainingHistoryRepository {
  const HangingTrainingHistoryRepository();

  @override
  Stream<List<TrainingSummary>> watchSummaries() {
    return Stream<List<TrainingSummary>>.multi((_) {});
  }

  @override
  Future<Map<String, TrainingCardExtras>> loadCardExtras() {
    return Completer<Map<String, TrainingCardExtras>>().future;
  }

  @override
  Future<List<SavedTraining>> loadAll() =>
      Completer<List<SavedTraining>>().future;

  @override
  Future<List<SavedTraining>> loadDeleted() async => const <SavedTraining>[];

  @override
  Future<SavedTraining?> load(String id) async => null;

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {}

  @override
  Future<void> delete(String id) async {}
}
