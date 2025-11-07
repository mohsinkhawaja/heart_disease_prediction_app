import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../models/user.dart';

class SessionService extends GetxService {
  final FlutterSecureStorage _secureStorage;

  // Storage keys
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userDataKey = 'user_data';
  static const String _onboardingKey = 'onboarding_completed';
  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language_code';

  SessionService(this._secureStorage);

  @override
  Future<void> onInit() async {
    super.onInit();
    await initialize();
  }

  /// Initialize session service
  Future<void> initialize() async {
    // Any initialization logic here
  }

  /// Store authentication tokens securely
  Future<void> storeTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      await _secureStorage.write(key: _accessTokenKey, value: accessToken);
      await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    } catch (e) {
      throw Exception('Failed to store tokens: $e');
    }
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    try {
      return await _secureStorage.read(key: _accessTokenKey);
    } catch (e) {
      return null;
    }
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    try {
      return await _secureStorage.read(key: _refreshTokenKey);
    } catch (e) {
      return null;
    }
  }

  /// Store user data
  Future<void> storeUser(User user) async {
    try {
      final userData = json.encode(user.toJson());
      await _secureStorage.write(key: _userDataKey, value: userData);
    } catch (e) {
      throw Exception('Failed to store user data: $e');
    }
  }

  /// Get current user
  Future<User?> getCurrentUser() async {
    try {
      final userData = await _secureStorage.read(key: _userDataKey);
      if (userData != null) {
        final userMap = json.decode(userData) as Map<String, dynamic>;
        return User.fromJson(userMap);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Update user data
  Future<void> updateUser(User user) async {
    await storeUser(user);
  }

  /// Clear all session data
  Future<void> clearSession() async {
    try {
      await _secureStorage.delete(key: _accessTokenKey);
      await _secureStorage.delete(key: _refreshTokenKey);
      await _secureStorage.delete(key: _userDataKey);
    } catch (e) {
      throw Exception('Failed to clear session: $e');
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    try {
      final token = await _secureStorage.read(key: _accessTokenKey);
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Store onboarding completion status
  Future<void> completeOnboarding() async {
    try {
      await _secureStorage.write(key: _onboardingKey, value: 'true');
    } catch (e) {
      throw Exception('Failed to store onboarding status: $e');
    }
  }

  /// Check if onboarding is completed
  Future<bool> isOnboardingCompleted() async {
    try {
      final completed = await _secureStorage.read(key: _onboardingKey);
      return completed == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Store theme preference
  Future<void> storeThemeMode(String themeMode) async {
    try {
      await _secureStorage.write(key: _themeKey, value: themeMode);
    } catch (e) {
      throw Exception('Failed to store theme mode: $e');
    }
  }

  /// Get theme preference
  Future<String?> getThemeMode() async {
    try {
      return await _secureStorage.read(key: _themeKey);
    } catch (e) {
      return null;
    }
  }

  /// Store language preference
  Future<void> storeLanguage(String languageCode) async {
    try {
      await _secureStorage.write(key: _languageKey, value: languageCode);
    } catch (e) {
      throw Exception('Failed to store language: $e');
    }
  }

  /// Get language preference
  Future<String?> getLanguage() async {
    try {
      return await _secureStorage.read(key: _languageKey);
    } catch (e) {
      return null;
    }
  }

  /// Clear all app data (including preferences)
  Future<void> clearAllData() async {
    try {
      await _secureStorage.deleteAll();
    } catch (e) {
      throw Exception('Failed to clear all data: $e');
    }
  }

  /// Get all stored keys (for debugging)
  Future<Map<String, String>> getAllData() async {
    try {
      return await _secureStorage.readAll();
    } catch (e) {
      return {};
    }
  }

  /// Check if specific key exists
  Future<bool> containsKey(String key) async {
    try {
      return await _secureStorage.containsKey(key: key);
    } catch (e) {
      return false;
    }
  }

  /// Store custom data
  Future<void> storeCustomData(String key, String value) async {
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (e) {
      throw Exception('Failed to store custom data: $e');
    }
  }

  /// Get custom data
  Future<String?> getCustomData(String key) async {
    try {
      return await _secureStorage.read(key: key);
    } catch (e) {
      return null;
    }
  }

  /// Delete custom data
  Future<void> deleteCustomData(String key) async {
    try {
      await _secureStorage.delete(key: key);
    } catch (e) {
      throw Exception('Failed to delete custom data: $e');
    }
  }

  /// Store session timeout
  Future<void> storeSessionTimeout(DateTime timeout) async {
    try {
      await _secureStorage.write(
        key: 'session_timeout',
        value: timeout.toIso8601String(),
      );
    } catch (e) {
      throw Exception('Failed to store session timeout: $e');
    }
  }

  /// Get session timeout
  Future<DateTime?> getSessionTimeout() async {
    try {
      final timeoutStr = await _secureStorage.read(key: 'session_timeout');
      if (timeoutStr != null) {
        return DateTime.parse(timeoutStr);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Check if session is expired
  Future<bool> isSessionExpired() async {
    try {
      final timeout = await getSessionTimeout();
      if (timeout == null) return false;

      return DateTime.now().isAfter(timeout);
    } catch (e) {
      return false;
    }
  }

  /// Extend session timeout
  Future<void> extendSession({
    Duration duration = const Duration(hours: 24),
  }) async {
    try {
      final newTimeout = DateTime.now().add(duration);
      await storeSessionTimeout(newTimeout);
    } catch (e) {
      throw Exception('Failed to extend session: $e');
    }
  }
}
