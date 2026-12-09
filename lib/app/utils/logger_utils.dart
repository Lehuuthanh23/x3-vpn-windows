import 'package:flutter/foundation.dart';

final _ansiPattern = RegExp(r'\x1B\[[0-?]*[ -/]*[@-~]');
final _escapedAnsiPattern = RegExp(r'\\?\^\[\[[0-9;]*[A-Za-z]');

/// Writes plain text to the Flutter debug console without ANSI formatting.
/// Long non-JSON lines are chunked so IDE consoles do not truncate them.
void logPlain(
  String message, {
  Object? error,
  StackTrace? stackTrace,
}) {
  _writePlain(message);
  if (error != null) _writePlain('Error: $error');
  if (stackTrace != null) _writePlain(stackTrace.toString());
}

void _writePlain(String message) {
  final sanitized = message
      .replaceAll(_ansiPattern, '')
      .replaceAll(_escapedAnsiPattern, '')
      .replaceAll('\r', '');

  for (final line in sanitized.split('\n')) {
    if (line.isEmpty) continue;
    if (line.length <= 800) {
      debugPrint(line);
      continue;
    }
    for (var offset = 0; offset < line.length; offset += 800) {
      final end = (offset + 800).clamp(0, line.length);
      debugPrint(line.substring(offset, end));
    }
  }
}
