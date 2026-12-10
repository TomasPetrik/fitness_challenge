import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:fitness_challenge/features/entry/domain/entry_gate.dart'
    show
        entryRecordBlocksAccountDataDownload,
        entryRecordBlocksAccountDataSync;

Future<bool> accountDataSyncBlocked(Ref ref) async {
  final EntryRecord record = await ref.read(entryStoreProvider).load();
  final String? email = signedInEmail(ref);
  return entryRecordBlocksAccountDataSync(record, email);
}

String? signedInEmail(Ref ref) {
  return ref.read(accountControllerProvider).asData?.value?.email;
}