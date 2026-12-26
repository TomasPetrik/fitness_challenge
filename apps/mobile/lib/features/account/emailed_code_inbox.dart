import 'package:flutter_riverpod/flutter_riverpod.dart';

final emailedCodeInboxProvider = Provider<EmailedCodeInbox>(
  (Ref ref) => EmailedCodeInbox(),
);

/// Hands the code from the email button to the open code screen.
///
/// Without an open code screen the link is ignored here, so a link cannot sign
/// the phone in to an address the person did not just enter.
class EmailedCodeInbox {
  void Function(String code)? _listener;

  void listen(void Function(String code) listener) => _listener = listener;

  void stop(void Function(String code) listener) {
    if (_listener == listener) {
      _listener = null;
    }
  }

  /// Returns true when an open code screen took the code.
  bool deliver(Uri uri) {
    final String? code = codeFrom(uri);
    final void Function(String code)? listener = _listener;
    if (code == null || listener == null) {
      return false;
    }
    listener(code);
    return true;
  }

  /// Reads `https://fitness.petrixon.com/continue#code=123456` and the
  /// `petrikfch://continue#code=123456` form used by the web page.
  static String? codeFrom(Uri uri) {
    final bool isContinue = uri.scheme == 'petrikfch'
        ? uri.host == 'continue'
        : uri.path == '/continue' || uri.path == '/continue/';
    if (!isContinue) {
      return null;
    }
    return RegExp(r'^code=(\d{6})$').firstMatch(uri.fragment)?.group(1);
  }
}
