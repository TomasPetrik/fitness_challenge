import 'package:admin_plan_preview/plan_preview_bridge.dart';
import 'package:fch_design/fch_design.dart';
import 'package:fch_plan_reader/fch_plan_reader.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AdminPlanPreviewApp());
}

class AdminPlanPreviewApp extends StatefulWidget {
  const AdminPlanPreviewApp({super.key});

  @override
  State<AdminPlanPreviewApp> createState() => _AdminPlanPreviewAppState();
}

class _AdminPlanPreviewAppState extends State<AdminPlanPreviewApp> {
  TrainingPlanDocument? _document;
  TrainingPlanReaderLayout _layout = TrainingPlanReaderLayout.paged;
  String? _error;

  @override
  void initState() {
    super.initState();
    registerPlanPreviewBridge(_onBridgeMessage);
  }

  void _onBridgeMessage(PlanPreviewMessage message) {
    final Map<String, dynamic>? plan = message.plan;
    if (plan == null) {
      return;
    }
    final TrainingPlanDocument? document = TrainingPlanDocument.fromJson(plan);
    if (document == null) {
      setState(() => _error = 'Plan JSON could not be parsed.');
      return;
    }
    setState(() {
      _document = document;
      _error = null;
      _layout = message.layout == 'continuous'
          ? TrainingPlanReaderLayout.continuous
          : TrainingPlanReaderLayout.paged;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: ColoredBox(
        color: const Color(0xFF0A0E17),
        child: Center(
          child: _PhoneFrame(
            child: _document == null
                ? _Placeholder(message: _error)
                : TrainingPlanReader(
                    document: _document!,
                    layout: _layout,
                  ),
          ),
        ),
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 390,
      height: 844,
      decoration: BoxDecoration(
        color: AppPalette.dark.canvas,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message ??
              'Open Preview in the admin console to load the in-app plan.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppFonts.body,
            fontSize: 14,
            height: 1.4,
            color: AppPalette.dark.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}