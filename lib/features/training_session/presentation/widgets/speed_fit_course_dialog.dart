import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Opens the Speed Fit course map. Shown once, then from the info icon.
Future<void> showSpeedFitCourseDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) => const SpeedFitCourseDialog(),
  );
}

class SpeedFitCourseDialog extends StatelessWidget {
  const SpeedFitCourseDialog({super.key});

  static const String guide = 'assets/speed_fit/course.webp';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = <String>[
      l10n.speedFitCourseStep1,
      l10n.speedFitCourseStep2,
      l10n.speedFitCourseStep3,
      l10n.speedFitCourseStep4,
    ];
    final theme = Theme.of(context);
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      contentPadding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.speedFitCourseLead,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                child: Image.asset(guide, fit: BoxFit.fitWidth),
              ),
              const SizedBox(height: 16),
              for (var index = 0; index < steps.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _StepMark('${index + 1}'),
                      const SizedBox(width: 8),
                      Expanded(child: Text(steps[index])),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.speedFitCourseClose),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepMark extends StatelessWidget {
  const _StepMark(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        shape: BoxShape.circle,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppPalette.of(context).surfaceHigh,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
