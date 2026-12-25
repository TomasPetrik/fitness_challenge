import 'dart:async';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/presentation/account_pages.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_paywall_copy.dart';
import 'package:fitness_challenge/features/profile/presentation/standard_name.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Account, membership, and athlete profile — modal bottom sheet over the shell.
class MyAccountPage extends ConsumerStatefulWidget {
  const MyAccountPage({super.key});

  @override
  ConsumerState<MyAccountPage> createState() => _MyAccountPageState();
}

class _MyAccountPageState extends ConsumerState<MyAccountPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(accountControllerProvider.notifier).refresh());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> animation =
        ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;
    final AppPalette palette = AppPalette.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          FadeTransition(
            opacity: animation,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.pop(),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.canvas.withValues(alpha: 0.75),
                ),
              ),
            ),
          ),
          SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: const Cubic(0.16, 1, 0.3, 1),
                  ),
                ),
            child: const Align(
              alignment: Alignment.bottomCenter,
              child: _MyAccountSheet(),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyAccountSheet extends ConsumerWidget {
  const _MyAccountSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final ThemeData theme = Theme.of(context);
    final athlete = ref.watch(athleteProfileProvider);
    final units = ref.watch(measurementSystemProvider);
    final AsyncValue<AccountSession?> account = ref.watch(
      accountControllerProvider,
    );
    final AccountSession? session = account.asData?.value;
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final double maxSheetHeight = MediaQuery.sizeOf(context).height * 0.92;

    return Material(
      color: palette.surfaceLow,
      elevation: 24,
      shadowColor: Colors.black.withValues(alpha: 0.65),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        side: BorderSide(color: palette.surfaceBright),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
            shrinkWrap: true,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.surfaceBright,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: palette.amber,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Icon(Icons.person, color: palette.onAmber, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.profileSection.toUpperCase(),
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  _SheetIconButton(
                    icon: Icons.close,
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _ProfileStatsRow(
                l10n: l10n,
                athlete: athlete,
                units: units,
                onTap: () => unawaited(context.push('/onboarding?edit=1')),
              ),
              const SizedBox(height: 24),
              _SheetSectionTitle(l10n.membershipSection),
              const SizedBox(height: 10),
              ..._membershipSection(context, ref, l10n, session),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(height: 1),
              ),
              _SheetSectionTitle(l10n.accountSection),
              const SizedBox(height: 10),
              ..._accountSection(context, ref, l10n, session),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetIconButton extends StatelessWidget {
  const _SheetIconButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: palette.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 22, color: palette.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _SheetSectionTitle extends StatelessWidget {
  const _SheetSectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Text(label.toUpperCase(), style: theme.textTheme.labelSmall);
  }
}

class _ProfileChip extends StatelessWidget {
  const _ProfileChip({required this.label, this.highlight = false});

  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final ThemeData theme = Theme.of(context);
    // One text size for every chip, so all chips in the row are equally tall.
    final TextStyle? style = theme.textTheme.labelMedium?.copyWith(
      color: highlight ? palette.onAmber : palette.onSurfaceVariant,
      fontWeight: highlight ? FontWeight.w700 : null,
      fontVariations: highlight
          ? const <FontVariation>[FontVariation('wght', 700)]
          : null,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highlight ? palette.amber : palette.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: highlight ? palette.amber : palette.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(label, style: style),
      ),
    );
  }
}

class _ProfileStatsRow extends StatelessWidget {
  const _ProfileStatsRow({
    required this.l10n,
    required this.athlete,
    required this.units,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final AthleteProfileState athlete;
  final MeasurementSystem units;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final ThemeData theme = Theme.of(context);

    return Material(
      color: palette.surfaceHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: palette.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _profileStatsBody(
                  l10n: l10n,
                  athlete: athlete,
                  units: units,
                  theme: theme,
                  palette: palette,
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: palette.onSurfaceVariant,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _profileStatsBody({
  required AppLocalizations l10n,
  required AthleteProfileState athlete,
  required MeasurementSystem units,
  required ThemeData theme,
  required AppPalette palette,
}) {
  if (athlete case AthleteProfileReady(:final profile)) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        _ProfileChip(label: '${profile.ageYears}'),
        if (profile.weightKg case final int weight)
          _ProfileChip(
            label:
                '${BodyWeight.display(weight, units)} ${BodyWeight.unit(units)}',
          ),
        _ProfileChip(
          label: switch (profile.sex) {
            Sex.male => l10n.onboardingMale,
            Sex.female => l10n.onboardingFemale,
          },
        ),
        for (final TrainingStandard standard in profile.standards)
          _ProfileChip(
            label: standardName(l10n, standard).toUpperCase(),
            highlight: true,
          ),
      ],
    );
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        l10n.onboardingAppBarTitle,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        l10n.onboardingInfo,
        style: theme.textTheme.bodySmall?.copyWith(
          color: palette.onSurfaceVariant,
        ),
      ),
    ],
  );
}

class _MembershipPlanRow extends StatelessWidget {
  const _MembershipPlanRow({required this.title, required this.badge});

  final String title;
  final String badge;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final ThemeData theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            Expanded(child: Text(title, style: theme.textTheme.headlineSmall)),
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.amber,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Text(
                  badge.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: palette.onAmber,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MembershipNavRow extends StatelessWidget {
  const _MembershipNavRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final ThemeData theme = Theme.of(context);
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: palette.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: palette.onSurfaceVariant,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  const _AccountInfoRow({
    required this.icon,
    required this.label,
    this.destructive = false,
    this.emphasize = true,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool destructive;
  final bool emphasize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final Color foreground = destructive
        ? Theme.of(context).colorScheme.error
        : palette.onSurface;
    final Widget row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        children: <Widget>[
          Icon(
            icon,
            size: 22,
            color: destructive
                ? Theme.of(context).colorScheme.error
                : palette.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: emphasize ? FontWeight.w600 : FontWeight.w400,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return row;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: row,
      ),
    );
  }
}

List<Widget> _membershipSection(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
  AccountSession? session,
) {
  if (session == null) {
    return <Widget>[
      Text(l10n.guestUsingTitle, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 4),
      Text(
        l10n.membershipGuestBody,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppPalette.of(context).onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
      _MembershipNavRow(
        title: l10n.exploreTrainingPrograms,
        subtitle: l10n.myPlansBrowseHint,
        onTap: () => unawaited(context.push('/settings/plans')),
      ),
    ];
  }

  final bool hasPrograms = session.programs.isNotEmpty;
  final List<Widget> children = <Widget>[];

  if (hasPrograms) {
    for (final PurchasedProgram program in session.programs) {
      children.add(
        _MembershipPlanRow(
          title: localizedOwnedProgramTitle(l10n, program),
          badge: session.premium ? l10n.activeProgramAccess : l10n.premiumOff,
        ),
      );
      children.add(const SizedBox(height: 8));
    }
  } else {
    children.addAll(<Widget>[
      Text(l10n.noPrograms, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 4),
      Text(
        l10n.membershipNoProgramBody,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppPalette.of(context).onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
    ]);
  }

  children.add(
    _MembershipNavRow(
      title: l10n.myPrograms,
      subtitle: hasPrograms
          ? l10n.myPlansBrowseHint
          : l10n.exploreTrainingPrograms,
      onTap: () => unawaited(context.push('/settings/plans')),
    ),
  );

  return children;
}

List<Widget> _accountSection(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
  AccountSession? session,
) {
  final AppPalette palette = AppPalette.of(context);

  if (session == null) {
    return <Widget>[
      _AccountInfoRow(
        icon: Icons.login,
        label: l10n.signInToSync,
        onTap: () => unawaited(context.push('/welcome/email')),
      ),
    ];
  }

  return <Widget>[
    _AccountInfoRow(
      icon: Icons.mail_outline,
      label: session.email,
      emphasize: false,
    ),
    const SizedBox(height: 4),
    _AccountInfoRow(
      icon: Icons.logout,
      label: l10n.signOut,
      onTap: () => unawaited(_signOut(context, ref)),
    ),
    Padding(
      padding: const EdgeInsets.only(top: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: palette.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _AccountInfoRow(
            icon: Icons.delete_outline,
            label: l10n.deleteAccount,
            destructive: true,
            onTap: () {
              unawaited(
                confirmAccountDeletion(
                  context,
                  ref,
                  hasPurchase: session.programs.isNotEmpty,
                ),
              );
            },
          ),
        ),
      ),
    ),
  ];
}

/// Signing out removes the training plan from the phone, so changes the
/// account does not have need a decision first.
Future<void> _signOut(BuildContext context, WidgetRef ref) async {
  final EntryFlow flow = ref.read(entryFlowProvider);
  if (!await flow.savePlansToAccount()) {
    if (!context.mounted) {
      return;
    }
    final AppLocalizations l10n = context.l10n;
    final bool? leaves = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.signOutUnsavedTitle),
        content: Text(l10n.signOutUnsavedBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.signOut),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
    if (leaves != true) {
      return;
    }
  }
  await flow.leave();
}
