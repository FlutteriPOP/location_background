import 'package:flutter/foundation.dart';

class AppLogger {
  static String _time() {
    final now = DateTime.now();
    return "${_twoDigits(now.hour)}:"
        "${_twoDigits(now.minute)}:"
        "${_twoDigits(now.second)}";
  }

  static String _twoDigits(int n) => n.toString().padLeft(2, '0');

  static void log(String message) {
    if (kDebugMode) {
      print("[${_time()}] [INFO] $message");
    }
  }

  static void error(String message) {
    if (kDebugMode) {
      print("[${_time()}] [ERROR] $message");
    }
  }
}
