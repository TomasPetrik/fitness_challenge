import 'package:training_preview/plan_preview_bridge_stub.dart'
    if (dart.library.js_interop) 'package:training_preview/plan_preview_bridge_web.dart';
import 'package:training_preview/plan_preview_message.dart';

export 'package:training_preview/plan_preview_message.dart';

typedef PlanPreviewBridgeCallback = void Function(PlanPreviewMessage message);

/// Registers [onMessage] when running on web (admin console iframe).
void registerPlanPreviewBridge(PlanPreviewBridgeCallback onMessage) {
  registerPlanPreviewBridgeImpl(onMessage);
}