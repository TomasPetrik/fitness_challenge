import 'dart:js_interop';

import 'package:admin_plan_preview/plan_preview_message.dart';
import 'package:web/web.dart';

void registerPlanPreviewBridgeImpl(void Function(PlanPreviewMessage message) onMessage) {
  void handler(MessageEvent event) {
    final JSObject? raw = event.data as JSObject?;
    final Object? decoded = raw?.dartify();
    if (decoded is! Map<Object?, Object?>) {
      return;
    }
    final Map<String, dynamic> map = <String, dynamic>{};
    decoded.forEach((Object? key, Object? value) {
      if (key is String) {
        map[key] = value;
      }
    });
    if (map['type'] != 'fch-plan-preview') {
      return;
    }
    final Object? plan = map['plan'];
    onMessage(
      PlanPreviewMessage(
        plan: plan is Map<Object?, Object?>
            ? plan.map(
                (Object? k, Object? v) =>
                    MapEntry(k is String ? k : '$k', v),
              )
            : null,
        layout: map['layout'] is String ? map['layout']! as String : null,
      ),
    );
  }

  window.onmessage = handler.toJS;
}