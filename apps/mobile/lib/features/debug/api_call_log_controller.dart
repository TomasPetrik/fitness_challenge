import 'package:fitness_challenge/core/debug/api_call_log.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ApiCallLogUiState {
  const ApiCallLogUiState({
    required this.entries,
    this.busy = false,
    this.error = false,
  });

  final List<ApiCallRecord> entries;
  final bool busy;
  final bool error;

  ApiCallLogUiState copyWith({
    List<ApiCallRecord>? entries,
    bool? busy,
    bool? error,
  }) {
    return ApiCallLogUiState(
      entries: entries ?? this.entries,
      busy: busy ?? this.busy,
      error: error ?? this.error,
    );
  }
}

class ApiCallLogController extends Notifier<ApiCallLogUiState> {
  late final ApiCallLogStore _store;

  @override
  ApiCallLogUiState build() {
    _store = ref.watch(apiCallLogStoreProvider);
    void sync() {
      state = state.copyWith(entries: _store.entries);
    }

    _store.addListener(sync);
    ref.onDispose(() => _store.removeListener(sync));
    return ApiCallLogUiState(entries: _store.entries);
  }

  Future<void> upload() async {
    if (!devApiCallLoggingEnabled || state.entries.isEmpty || state.busy) {
      return;
    }
    state = state.copyWith(busy: true, error: null);
    try {
      final List<Map<String, Object?>> payload = <Map<String, Object?>>[
        for (final ApiCallRecord entry in state.entries.reversed)
          entry.toApiJson(),
      ];
      await ref.read(fitnessApiProvider).uploadApiCallLogs(payload);
      _store.clear();
      state = state.copyWith(entries: _store.entries, busy: false);
    } on Object {
      state = state.copyWith(busy: false, error: true);
    }
  }

  Future<void> clearAll() async {
    if (!devApiCallLoggingEnabled || state.busy) {
      return;
    }
    state = state.copyWith(busy: true, error: null);
    var failed = false;
    try {
      await ref.read(fitnessApiProvider).deleteApiCallLogs();
    } on Object {
      failed = true;
    }
    _store.clear();
    state = state.copyWith(
      entries: _store.entries,
      busy: false,
      error: failed,
    );
  }
}

final apiCallLogProvider =
    NotifierProvider<ApiCallLogController, ApiCallLogUiState>(
      ApiCallLogController.new,
    );