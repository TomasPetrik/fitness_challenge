import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Product id for the shell program tab (one owned plan per account).
String? ownedProgramIdForTab(AccountSession? session) {
  if (session == null || session.programs.isEmpty) {
    return null;
  }
  return session.programs.first.id;
}

final ownedProgramTabIdProvider = Provider<String?>((Ref ref) {
  final AccountSession? session = ref
      .watch(accountControllerProvider)
      .asData
      ?.value;
  return ownedProgramIdForTab(session);
});