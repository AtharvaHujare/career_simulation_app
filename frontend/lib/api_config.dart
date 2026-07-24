import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  // ─── LOCAL NETWORK ───────────────────────────────────────────────────────
  static const String _localIp = '192.168.29.227';

  // ─── NGROK MODE ──────────────────────────────────────────────────────────
  // Set this to your backend ngrok URL when sharing with friends.
  // Example: 'https://abc123.ngrok-free.app'
  // Leave as empty string to use local IP mode.
  static const String _ngrokBackendUrl = '';

  // ─────────────────────────────────────────────────────────────────────────

  static String get baseUrl {
    if (_ngrokBackendUrl.isNotEmpty) {
      return _ngrokBackendUrl;
    }

    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000';
      }
    } catch (_) {}

    return 'http://127.0.0.1:8000';
  }

  /// Returns true if using ngrok (internet sharing mode)
  static bool get isNgrokMode => _ngrokBackendUrl.isNotEmpty;
}
