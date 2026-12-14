import 'dart:convert';

import 'package:dio/dio.dart';

/// Max characters per logged request/response body (dev-only tooling).
const int maxApiCallBodyChars = 6000;

String? formatApiCallBody(Object? value) {
  if (value == null) {
    return null;
  }
  final String text = _bodyText(value);
  if (text.isEmpty) {
    return null;
  }
  if (text.length <= maxApiCallBodyChars) {
    return text;
  }
  return '${text.substring(0, maxApiCallBodyChars)}\n… [truncated]';
}

String _bodyText(Object value) {
  if (value is FormData) {
    final names = <String>[
      for (final MapEntry<String, String> field in value.fields) field.key,
      for (final MapEntry<String, MultipartFile> file in value.files)
        '${file.key} (file)',
    ];
    if (names.isEmpty) {
      return '<empty form-data>';
    }
    return '<form-data: ${names.join(', ')}>';
  }
  if (value is Map || value is List) {
    return const JsonEncoder.withIndent('  ').convert(value);
  }
  if (value is String) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    try {
      final Object? parsed = jsonDecode(trimmed);
      if (parsed is Map || parsed is List) {
        return const JsonEncoder.withIndent('  ').convert(parsed);
      }
    } on FormatException {
      // Plain text body.
    }
    return value;
  }
  if (value is List<int>) {
    return '<binary ${value.length} bytes>';
  }
  return value.toString();
}

/// Wire-style size of a body before dev-log truncation.
int? measureApiCallBodyBytes(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is List<int>) {
    return value.length;
  }
  if (value is String) {
    return utf8.encode(value).length;
  }
  if (value is Map || value is List) {
    return utf8.encode(jsonEncode(value)).length;
  }
  return utf8.encode(value.toString()).length;
}

String formatApiCallBodySize(int? bytes) {
  if (bytes == null) {
    return '—';
  }
  if (bytes < 1024) {
    return '$bytes B';
  }
  if (bytes < 1024 * 1024) {
    final double kb = bytes / 1024;
    return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
  }
  final double mb = bytes / (1024 * 1024);
  return '${mb.toStringAsFixed(1)} MB';
}