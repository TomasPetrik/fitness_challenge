import 'dart:async';

import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

class SessionDurationText extends StatefulWidget {
  const SessionDurationText({required this.connectedAt, super.key});

  final DateTime connectedAt;

  @override
  State<SessionDurationText> createState() => _SessionDurationTextState();
}

class _SessionDurationTextState extends State<SessionDurationText> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = DateTime.now().difference(widget.connectedAt);
    final hours = elapsed.inHours;
    final minutes = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    final text = hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
    return Text(context.l10n.duration(text));
  }
}
