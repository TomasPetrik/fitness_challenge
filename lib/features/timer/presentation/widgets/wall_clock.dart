import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Repaints [builder] from [DateTime.now] while a session is running.
///
/// The deadline is an absolute clock time. This widget only refreshes the
/// face, so a busy frame shows the real time left and does not stretch it.
class WallClock extends StatefulWidget {
  const WallClock({required this.active, required this.builder, super.key});

  final bool active;
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<WallClock> createState() => _WallClockState();
}

class _WallClockState extends State<WallClock>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  var _paintedAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((Duration _) {
      final now = DateTime.now();
      if (now.difference(_paintedAt) < const Duration(milliseconds: 100)) {
        return;
      }
      _paintedAt = now;
      setState(() {});
    });
    _follow();
  }

  @override
  void didUpdateWidget(WallClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _follow();
  }

  void _follow() {
    if (widget.active) {
      if (!_ticker.isActive) {
        _ticker.start();
      }
      return;
    }
    if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, DateTime.now());
  }
}
