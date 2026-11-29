import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

sealed class AppUpdateState {
  const AppUpdateState();
}

class AppUpdateUnknown extends AppUpdateState {
  const AppUpdateUnknown();
}

class AppUpdateUpToDate extends AppUpdateState {
  const AppUpdateUpToDate();
}

class AppUpdateAvailable extends AppUpdateState {
  const AppUpdateAvailable(this.policy);

  final UpdatePolicy policy;
}

class AppUpdateRequired extends AppUpdateState {
  const AppUpdateRequired(this.policy);

  final UpdatePolicy policy;
}

class AppUpdateController extends Notifier<AppUpdateState> {
  @override
  AppUpdateState build() => const AppUpdateUnknown();

  void apply(UpdatePolicy policy) {
    state = switch (policy.status) {
      UpdateStatus.required => AppUpdateRequired(policy),
      UpdateStatus.recommended => AppUpdateAvailable(policy),
      UpdateStatus.none => const AppUpdateUpToDate(),
    };
  }

  void dismissSoft() {
    if (state is! AppUpdateAvailable) {
      return;
    }
    state = const AppUpdateUpToDate();
  }
}

final appUpdateControllerProvider =
    NotifierProvider<AppUpdateController, AppUpdateState>(
      AppUpdateController.new,
    );
