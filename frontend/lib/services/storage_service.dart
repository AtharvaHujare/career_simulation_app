import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  Box? get _authBox {
    try {
      if (Hive.isBoxOpen('authBox')) {
        return Hive.box('authBox');
      }
    } catch (_) {}
    return null;
  }

  Box? get _profileBox {
    try {
      if (Hive.isBoxOpen('profileBox')) {
        return Hive.box('profileBox');
      }
    } catch (_) {}
    return null;
  }

  // Auth Operations
  Future<void> saveToken(String token) async {
    final box = _authBox ?? await Hive.openBox('authBox');
    await box.put('token', token);
  }

  String? getToken() {
    return _authBox?.get('token') as String?;
  }

  Future<void> clearAuth() async {
    try {
      await _authBox?.clear();
      await _profileBox?.clear();
    } catch (_) {}
  }

  // Profile Operations
  Future<void> saveProfile(Map<String, dynamic> profile) async {
    final box = _profileBox ?? await Hive.openBox('profileBox');
    await box.put('user', profile);
  }

  Map<String, dynamic>? getProfile() {
    final data = _profileBox?.get('user');
    if (data != null) {
      return Map<String, dynamic>.from(data as Map);
    }
    return null;
  }
}
