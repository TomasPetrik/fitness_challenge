import 'dart:async';

import 'package:fitness_challenge/features/premium/data/program_reading_store.dart';
import 'package:fitness_challenge/features/premium/domain/program_reading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What was read in every program, by its product id.
final programReadingProvider =
    AsyncNotifierProvider<ProgramReadings, Map<String, ProgramReading>>(
      ProgramReadings.new,
    );

class ProgramReadings extends AsyncNotifier<Map<String, ProgramReading>> {
  @override
  Future<Map<String, ProgramReading>> build() {
    return ref.watch(programReadingStoreProvider).load();
  }

  void markRead(String productId, Iterable<String> partIds) {
    final ProgramReading reading = _of(productId);
    if (!reading.read.containsAll(partIds)) {
      _save(productId, reading.withRead(partIds));
    }
  }

  void openAt(String productId, String partId, int partPage) {
    final ProgramReading reading = _of(productId);
    if (reading.partId != partId || reading.partPage != partPage) {
      _save(productId, reading.at(partId, partPage));
    }
  }

  ProgramReading _of(String productId) {
    return state.value?[productId] ?? const ProgramReading();
  }

  void _save(String productId, ProgramReading reading) {
    final Map<String, ProgramReading> next = <String, ProgramReading>{
      ...?state.value,
      productId: reading,
    };
    state = AsyncData<Map<String, ProgramReading>>(next);
    unawaited(ref.read(programReadingStoreProvider).save(next));
  }
}

/// Place opened in the reader of the Program tab. Null shows the contents.
class ProgramReaderPlace {
  const ProgramReaderPlace({
    required this.productId,
    required this.partId,
    this.partPage = 0,
  });

  final String productId;
  final String partId;
  final int partPage;
}

final programReaderProvider =
    NotifierProvider<ProgramReader, ProgramReaderPlace?>(ProgramReader.new);

class ProgramReader extends Notifier<ProgramReaderPlace?> {
  @override
  ProgramReaderPlace? build() => null;

  void open(ProgramReaderPlace place) => state = place;

  void close() => state = null;
}
