import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Below the summary of a training: what of today's plan it finished and the
/// training that follows.
class ProgramNextTraining extends StatelessWidget {
  const ProgramNextTraining({
    required this.finished,
    required this.next,
    required this.onContinue,
    required this.onHome,
    this.attempt,
    this.onAttempt,
    super.key,
  });

  final ProgramPart finished;

  /// Null when nothing else is left for today.
  final ProgramPart? next;
  final VoidCallback onContinue;
  final VoidCallback onHome;

  /// Next attempt of Speed Fit, which can still be done before [next].
  final String? attempt;
  final VoidCallback? onAttempt;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final ProgramPart? next = this.next;
    final String? attempt = this.attempt;
    // Sprints alone do not say that they are the cardio of the day.
    final String? nextTitle = switch (next) {
      null => null,
      ProgramPart.sprint => l10n.programPartCardioSprints,
      _ => programPartTitle(l10n, next),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceHigh,
        border: Border(top: BorderSide(color: palette.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: <Widget>[
                  Icon(Icons.check_circle, size: 20, color: palette.live),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: <Widget>[
                        Text(
                          l10n.homePlanPartDone(
                            programPartTitle(l10n, finished),
                          ),
                          style: text.titleSmall,
                        ),
                        if (nextTitle != null)
                          Text(
                            l10n.homePlanNextToday(nextTitle),
                            style: text.bodyMedium?.copyWith(
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (attempt != null)
                OutlinedButton(
                  onPressed: onAttempt,
                  child: Text(
                    attempt.toUpperCase(),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (attempt != null && nextTitle != null)
                const SizedBox(height: 8),
              if (nextTitle != null)
                PrimaryCtaButton(
                  label: l10n.homePlanGoTo(nextTitle),
                  onPressed: onContinue,
                ),
              TextButton(
                onPressed: onHome,
                style: TextButton.styleFrom(
                  foregroundColor: palette.onSurfaceVariant,
                ),
                child: Text(l10n.homePlanBackHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
