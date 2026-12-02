import 'package:fitness_challenge/features/access/domain/access_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AccessPreviewController extends Notifier<AccessMode> {
  @override
  AccessMode build() => AccessMode.free;

  void apply(AccessMode mode) => state = mode;
}

final accessPreviewProvider =
    NotifierProvider<AccessPreviewController, AccessMode>(
      AccessPreviewController.new,
    );
