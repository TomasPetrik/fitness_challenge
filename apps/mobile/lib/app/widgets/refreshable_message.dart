import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A short text in the middle of a screen that has nothing to list yet. It
/// can still be pulled down to refresh.
class RefreshableMessage extends StatelessWidget {
  const RefreshableMessage({
    required this.message,
    required this.onRefresh,
    super.key,
  });

  final String message;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          // The body reaches under both glass bars, so this is the middle of
          // the whole screen.
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppPalette.of(context).onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
