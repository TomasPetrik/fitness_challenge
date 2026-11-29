import 'package:flutter/material.dart';

/// Placeholder home until the first build phase supplies its own route.
class AppShellPage extends StatelessWidget {
  const AppShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: Center(child: Text('Fitness Challenge'))),
    );
  }
}
