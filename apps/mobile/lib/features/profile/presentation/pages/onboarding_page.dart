import 'dart:async';
import 'dart:io';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/premium/domain/feature_policy.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/standard_name.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Age, sex, and training levels, collected before the dashboard.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({this.editing = false, super.key});

  /// Opened again from settings. Saving returns to the previous screen.
  final bool editing;

  static const Key ageFieldKey = Key('onboarding-age');
  static const Key weightFieldKey = Key('onboarding-weight');

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final TextEditingController _age = TextEditingController();
  final TextEditingController _weight = TextEditingController();
  final Set<TrainingStandard> _levels = <TrainingStandard>{};
  Sex? _sex;
  var _seeded = false;
  var _saving = false;

  @override
  void dispose() {
    _age.dispose();
    _weight.dispose();
    super.dispose();
  }

  MeasurementSystem? _queuedUnits;

  void _followUnits(MeasurementSystem units) {
    final int? kilograms = _seededWeightKg;
    final MeasurementSystem? shown = _seededUnits;
    if (!_seeded ||
        kilograms == null ||
        shown == null ||
        shown == units ||
        _queuedUnits == units) {
      return;
    }
    _queuedUnits = units;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queuedUnits = null;
      if (!mounted || _seededUnits != shown) {
        return;
      }
      if (int.tryParse(_weight.text) != BodyWeight.display(kilograms, shown)) {
        _seededUnits = units;
        return;
      }
      _writeWeight(kilograms, units);
    });
  }

  /// Seed once when the stored profile arrives. [TextField.onChanged] does
  /// not run for this write, so it is safe during build.
  void _applySeed(AthleteProfileState state) {
    if (_seeded) {
      return;
    }
    switch (state) {
      case AthleteProfileLoading():
        return;
      case AthleteProfileNeeded(:final suggested):
        _levels.addAll(suggested);
      case AthleteProfileReady(:final profile):
        _age.text = '${profile.ageYears}';
        _seededWeightKg = profile.weightKg;
        _writeWeight(profile.weightKg, ref.read(measurementSystemProvider));
        _sex = profile.sex;
        _levels.addAll(profile.standards);
    }
    _seeded = true;
  }

  int? _parsedAge() {
    final int? age = int.tryParse(_age.text);
    if (age == null ||
        age < HeartRateLimits.minimumAge ||
        age > HeartRateLimits.maximumAge) {
      return null;
    }
    return age;
  }

  bool get _ageOutOfRange {
    return _age.text.length >= 2 && _parsedAge() == null;
  }

  int? _seededWeightKg;
  MeasurementSystem? _seededUnits;

  void _writeWeight(int? kilograms, MeasurementSystem system) {
    _seededUnits = system;
    if (kilograms == null) {
      return;
    }
    _weight.text = '${BodyWeight.display(kilograms, system)}';
  }

  int? _parsedWeight(MeasurementSystem system) {
    final int? shown = int.tryParse(_weight.text);
    if (shown == null) {
      return null;
    }
    return BodyWeight.kilograms(
      shown,
      system,
      minimumKg: AthleteProfile.minimumWeightKg,
      maximumKg: AthleteProfile.maximumWeightKg,
    );
  }

  bool _weightOutOfRange(MeasurementSystem system) {
    return _weight.text.length >= 2 && _parsedWeight(system) == null;
  }

  int? _maxBpm() {
    final int? age = _parsedAge();
    final Sex? sex = _sex;
    if (age == null || sex == null) {
      return null;
    }
    return referenceMaxBpm(age, sex: sex);
  }

  bool _canSubmit(MeasurementSystem system) {
    return !_saving &&
        _parsedAge() != null &&
        _parsedWeight(system) != null &&
        _sex != null &&
        _levels.isNotEmpty;
  }

  Future<void> _submit() async {
    final int? age = _parsedAge();
    final int? weight = _parsedWeight(ref.read(measurementSystemProvider));
    final Sex? sex = _sex;
    if (age == null ||
        weight == null ||
        sex == null ||
        _levels.isEmpty ||
        _saving) {
      return;
    }
    setState(() => _saving = true);
    final int? resting = switch (ref.read(athleteProfileProvider)) {
      AthleteProfileReady(:final profile) => profile.restingBpm,
      _ => null,
    };
    try {
      await ref
          .read(athleteProfileProvider.notifier)
          .save(
            AthleteProfile(
              ageYears: age,
              sex: sex,
              standards: orderedStandards(_levels),
              weightKg: weight,
              restingBpm: resting,
            ),
          );
    } on FileSystemException {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.onboardingSaveFailed)),
      );
      return;
    }
    if (!mounted) {
      return;
    }
    if (ref.read(athleteProfileProvider) is! AthleteProfileReady) {
      setState(() => _saving = false);
      return;
    }
    if (widget.editing) {
      context.pop();
      return;
    }
    if (!ref.read(featurePolicyProvider).allows(PremiumFeature.history)) {
      ref.read(offerPaywallProvider.notifier).offer();
    }
    context.go('/');
  }

  Future<void> _leaveGuestOnboarding() async {
    await ref.read(entryFlowProvider).abandonGuest();
    if (!mounted) {
      return;
    }
    context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    _applySeed(ref.watch(athleteProfileProvider));
    final MeasurementSystem units = ref.watch(measurementSystemProvider);
    _followUnits(units);
    if (!_seeded) {
      return const Scaffold();
    }
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final int? bpm = _maxBpm();
    final bool guestOnboarding =
        !widget.editing &&
        (ref.watch(entryRecordProvider).value?.guest ?? false);
    return PopScope(
      canPop: !guestOnboarding,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && guestOnboarding) {
          unawaited(_leaveGuestOnboarding());
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar.page(
          darkTitle: l10n.onboardingAppBarTitle,
          lightTitle: l10n.onboardingAppBarTitle,
          showCrest: false,
          showProfile: false,
          implyLeading: widget.editing || guestOnboarding,
          onBack: guestOnboarding
              ? () => unawaited(_leaveGuestOnboarding())
              : null,
        ),
        body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                glassTopInset(context) + 8,
                16,
                16,
              ),
              children: <Widget>[
                const _InfoNote(),
                const SizedBox(height: 24),
                _Heading(l10n.age),
                TextField(
                  key: OnboardingPage.ageFieldKey,
                  controller: _age,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.center,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 32,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: palette.onSurface,
                  ),
                  decoration: const InputDecoration(hintText: '—'),
                  onChanged: (_) => setState(() {}),
                ),
                if (_ageOutOfRange) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    l10n.onboardingAgeRange(
                      HeartRateLimits.minimumAge,
                      HeartRateLimits.maximumAge,
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                _Heading(l10n.onboardingWeight(BodyWeight.unit(units))),
                TextField(
                  key: OnboardingPage.weightFieldKey,
                  controller: _weight,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.center,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 32,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: palette.onSurface,
                  ),
                  decoration: const InputDecoration(hintText: '—'),
                  onChanged: (_) => setState(() {}),
                ),
                if (_weightOutOfRange(units)) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    l10n.onboardingWeightRange(
                      BodyWeight.display(AthleteProfile.minimumWeightKg, units),
                      BodyWeight.display(AthleteProfile.maximumWeightKg, units),
                      BodyWeight.unit(units),
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                _Heading(l10n.onboardingSex),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _SelectCard(
                        title: l10n.onboardingMale,
                        selected: _sex == Sex.male,
                        accent: palette.amber,
                        onTap: () => setState(() => _sex = Sex.male),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SelectCard(
                        title: l10n.onboardingFemale,
                        selected: _sex == Sex.female,
                        accent: palette.amber,
                        onTap: () => setState(() => _sex = Sex.female),
                      ),
                    ),
                  ],
                ),
                if (bpm != null) ...<Widget>[
                  const SizedBox(height: 24),
                  _MaxHeartRate(bpm: bpm),
                ],
                const SizedBox(height: 24),
                _Heading(l10n.onboardingLevel),
                Text(
                  l10n.onboardingLevelHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: palette.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                for (final TrainingStandard standard
                    in standardsByDifficulty) ...<Widget>[
                  if (standard != standardsByDifficulty.first)
                    const SizedBox(height: 8),
                  _SelectCard(
                    title: standardName(context.l10n, standard).toUpperCase(),
                    subtitle: _difficulty(l10n, standard),
                    selected: _levels.contains(standard),
                    accent: protocolMarkColor(standard.kind, palette),
                    strap: true,
                    onTap: () => _toggle(standard),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              12 + MediaQuery.paddingOf(context).bottom,
            ),
            child: PrimaryCtaButton(
              label: widget.editing
                  ? l10n.onboardingSave
                  : l10n.onboardingContinue,
              onPressed: _canSubmit(units) ? () => unawaited(_submit()) : null,
            ),
          ),
        ],
        ),
      ),
    );
  }

  void _toggle(TrainingStandard standard) {
    setState(() {
      if (!_levels.add(standard)) {
        _levels.remove(standard);
      }
    });
  }
}

String _difficulty(AppLocalizations l10n, TrainingStandard standard) {
  return switch (standard) {
    TrainingStandard.bronze => l10n.onboardingEasier,
    TrainingStandard.silver => l10n.onboardingMedium,
    TrainingStandard.gold => l10n.onboardingHarder,
  };
}

class _InfoNote extends StatelessWidget {
  const _InfoNote();

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.info_outline, color: palette.amber, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.l10n.onboardingInfo,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: palette.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: AppFonts.body,
          fontSize: 11,
          height: 14 / 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: AppPalette.of(context).onSurfaceVariant,
        ),
      ),
    );
  }
}

class _MaxHeartRate extends StatelessWidget {
  const _MaxHeartRate({required this.bpm});

  final int bpm;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: <Widget>[
            Icon(Icons.monitor_heart_outlined, color: palette.amber),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.l10n.onboardingMaxHrLabel.toUpperCase(),
                    style: TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 11,
                      height: 14 / 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '$bpm',
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 32,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                      color: palette.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectCard extends StatelessWidget {
  const _SelectCard({
    required this.title,
    required this.selected,
    required this.accent,
    required this.onTap,
    this.subtitle,
    this.strap = false,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;
  final bool strap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final String? detail = subtitle;
    return Material(
      color: palette.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? accent : palette.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (strap)
                ColoredBox(color: accent, child: const SizedBox(width: 6)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              title,
                              style: TextStyle(
                                fontFamily: AppFonts.display,
                                fontSize: 18,
                                height: 1.15,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                                color: palette.onSurface,
                              ),
                            ),
                            if (detail != null) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                detail,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: palette.onSurfaceVariant),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Icon(
                        selected
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: selected ? accent : palette.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
