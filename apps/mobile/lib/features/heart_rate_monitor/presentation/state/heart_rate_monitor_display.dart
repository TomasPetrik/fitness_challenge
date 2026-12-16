import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_session.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';

/// Session chart data while the strap is live or trying to come back.
extension HeartRateMonitorDisplay on HeartRateMonitorState {
  HeartRateDevice? get telemetryDevice => switch (this) {
    HeartRateMonitorLive(:final device) => device,
    HeartRateMonitorReconnecting(:final device) => device,
    _ => null,
  };

  HeartRateSession? get telemetrySession => switch (this) {
    HeartRateMonitorLive(:final session) => session,
    HeartRateMonitorReconnecting(:final session) => session,
    _ => null,
  };

  DateTime? get telemetryChartFrom => switch (this) {
    HeartRateMonitorLive(:final connectedAt) => connectedAt,
    HeartRateMonitorReconnecting(:final connectedAt) => connectedAt,
    _ => null,
  };

  bool get telemetryLinked => this is HeartRateMonitorLive;
}