import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class TokenStorage {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _expiryKey = 'token_expiry';
  static const String _userIdKey = 'user_id';
  static const String _technicianTypeIdKey = 'technician_type_id';
  static const String _lastChatIdKey = 'last_chat_id';

  static Future<void> saveLastChatId(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastChatIdKey, chatId);
    print('[TokenStorage] lastChatId saved: $chatId');
  }

  static Future<String?> getLastChatId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_lastChatIdKey);
    print('[TokenStorage] getLastChatId → ${id ?? "null"}');
    return id;
  }

  static Future<void> clearLastChatId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastChatIdKey);
  }

  static Future<void> saveTokens({
    required String token,
    required String refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    DateTime? expiry;
    try {
      expiry = JwtDecoder.getExpirationDate(token);
    } catch (_) {
      expiry = DateTime.now().add(const Duration(hours: 1));
    }

    await prefs.setString(_tokenKey, token);
    await prefs.setString(_refreshTokenKey, refreshToken);
    await prefs.setInt(_expiryKey, expiry.millisecondsSinceEpoch);

    try {
      final decoded = JwtDecoder.decode(token);
      final userId =
          decoded['sub'] ??
          decoded['userId'] ??
          decoded['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier'];
      if (userId != null) {
        await prefs.setString(_userIdKey, userId.toString());
        print('[TokenStorage] userId saved: $userId');
      }
    } catch (e) {
      print('[TokenStorage] Could not extract userId from token: $e');
    }

    print('');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('[TokenStorage] Tokens saved');
    print(' Token        : $token');
    print('RefreshToken : $refreshToken');
    print('Expiry       : $expiry');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  static Future<void> saveTechnicianTypeId(String technicianTypeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_technicianTypeIdKey, technicianTypeId);
    print('[TokenStorage] technicianTypeId saved: $technicianTypeId');
  }

  static Future<String?> getTechnicianTypeId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_technicianTypeIdKey);
    print('[TokenStorage] getTechnicianTypeId → ${id != null ? id : "null"}');
    return id;
  }

  static Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
    print('[TokenStorage] userId saved manually: $userId');
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_userIdKey);
    print('[TokenStorage] getUserId → ${id ?? "null"}');
    return id;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    print('[TokenStorage] getToken → ${token != null ? "exists" : "null"}');
    return token;
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(_refreshTokenKey);
    print(
      '[TokenStorage] getRefreshToken → ${refreshToken != null ? "exists" : "null"}',
    );
    return refreshToken;
  }

  static Future<DateTime?> getTokenExpiry() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_expiryKey);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  static Future<bool> isTokenExpired() async {
    final expiry = await getTokenExpiry();
    if (expiry == null) {
      print('[TokenStorage] No expiry found → treating as expired');
      return true;
    }
    final buffer = const Duration(minutes: 5);
    final isExpired = DateTime.now().isAfter(expiry.subtract(buffer));
    print('[TokenStorage] isTokenExpired → $isExpired (expiry: $expiry)');
    return isExpired;
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final loggedIn = token != null && token.isNotEmpty;
    print('[TokenStorage] isLoggedIn → $loggedIn');
    return loggedIn;
  }

  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_expiryKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_technicianTypeIdKey);
    print('[TokenStorage] All tokens cleared (logged out)');
  }
}
