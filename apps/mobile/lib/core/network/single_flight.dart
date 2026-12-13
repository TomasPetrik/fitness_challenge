/// Runs one action at a time and shares its result with callers that arrive
/// while it is still running.
class SingleFlight {
  Future<bool>? _run;

  Future<bool> share(Future<bool> Function() action) {
    final Future<bool>? current = _run;
    if (current != null) {
      return current;
    }
    final Future<bool> run = action();
    _run = run;
    return run.whenComplete(() {
      if (identical(_run, run)) {
        _run = null;
      }
    });
  }
}
