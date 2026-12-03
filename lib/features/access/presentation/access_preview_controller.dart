import 'package:fitness_challenge/features/access/domain/access_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AccessPreviewController extends Notifier<AccessForce> {
  @override
  AccessForce build() => AccessForce.none;

  void apply(AccessForce force) => state = force;
}

final accessPreviewProvider =
    NotifierProvider<AccessPreviewController, AccessForce>(
      AccessPreviewController.new,
    );
