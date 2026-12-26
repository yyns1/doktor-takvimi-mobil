// services/auth_service.dart

import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userTypeKey = 'user_type'; // 'doktor' veya 'hasta'
  static const String _lastActivityKey = 'last_activity';

  // Token kaydet
  static Future<void> saveToken(String token, String userType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userTypeKey, userType);
    await _updateLastActivity();
  }

  // Token al
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Kullanıcı tipini al
  static Future<String?> getUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userTypeKey);
  }

  // Token sil (çıkış yap)
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userTypeKey);
    await prefs.remove(_lastActivityKey);
  }

  // Son aktivite zamanını güncelle
  static Future<void> _updateLastActivity() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastActivityKey, DateTime.now().toIso8601String());
  }

  // Son aktivite zamanını manuel güncelle (kullanıcı bir şey yaptığında çağrılacak)
  static Future<void> updateActivity() async {
    await _updateLastActivity();
  }

  // 15 dakika içinde aktivite var mı kontrol et
  static Future<bool> isSessionValid() async {
    final prefs = await SharedPreferences.getInstance();
    final lastActivityStr = prefs.getString(_lastActivityKey);
    
    if (lastActivityStr == null) return false;

    try {
      final lastActivity = DateTime.parse(lastActivityStr);
      final now = DateTime.now();
      final difference = now.difference(lastActivity);

      // 15 dakika = 900 saniye
      return difference.inSeconds < 900; // 15 dakika
    } catch (e) {
      return false;
    }
  }
}



