import 'package:fitness_challenge/core/debug/api_call_body.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats JSON maps with indentation', () {
    final String? text = formatApiCallBody(<String, Object>{'ok': true, 'n': 1});
    expect(text, contains('"ok": true'));
    expect(text, contains('\n'));
  });

  test('truncates very long bodies', () {
    final String? text = formatApiCallBody('x' * (maxApiCallBodyChars + 10));
    expect(text, isNotNull);
    expect(text!, contains('[truncated]'));
    expect(text.length, lessThan(maxApiCallBodyChars + 40));
  });

  test('measures response byte size', () {
    expect(
      measureApiCallBodyBytes(<String, String>{'created': '1'}),
      greaterThan(10),
    );
    expect(formatApiCallBodySize(512), '512 B');
    expect(formatApiCallBodySize(null), '—');
  });
}