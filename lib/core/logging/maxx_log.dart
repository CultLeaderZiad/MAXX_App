import 'package:material_ui/material_ui.dart';

/// App log. Debug output only. Do not pass tokens, keys, or passwords.
abstract final class MaxxLog {
  static void info(String message) {
    debugPrint('[MAXX] $message');
  }

  static void error(String message, Object error, StackTrace stack) {
    debugPrint('[MAXX] $message: $error');
    debugPrint('$stack');
  }
}
