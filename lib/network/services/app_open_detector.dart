import 'package:shared_preferences/shared_preferences.dart';

/// Detects first app open per day and user changes for optimal sync strategy
/// - Tracks last open date for daily full sync
/// - Tracks current user ID and username to detect user changes
/// - Triggers full sync on new user login
class AppOpenDetector {
  static const String _lastOpenDateKey = 'last_app_open_date';
  static const String _lastUserIdKey = 'last_user_id';
  static const String _lastUsernameKey = 'last_username';

  static final AppOpenDetector _instance = AppOpenDetector._internal();
  factory AppOpenDetector() => _instance;
  AppOpenDetector._internal();

  /// Check if this is the first app open today or user has changed
  /// Returns true if:
  /// - First open of the day, OR
  /// - Different user is logged in
  /// Returns false if same user and already opened today
  Future<bool> isFirstOpenTodayOrUserChanged({
    required String currentUserId,
    required String? currentUsername,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Check if user has changed
    final lastUserId = prefs.getString(_lastUserIdKey);
    final lastUsername = prefs.getString(_lastUsernameKey);

    if (lastUserId != currentUserId) {
      // User changed - trigger full sync
      await _updateUserInfo(currentUserId, currentUsername);
      await _updateLastOpenDate(DateTime.now());
      return true;
    }

    // Username changed for same user - update it
    if (lastUsername != currentUsername && currentUsername != null) {
      await prefs.setString(_lastUsernameKey, currentUsername);
    }

    // 2. Check if first open of new day
    final lastOpenDateStr = prefs.getString(_lastOpenDateKey);
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);

    if (lastOpenDateStr == null) {
      // First time ever opening the app
      await _updateLastOpenDate(todayDate);
      return true;
    }

    final lastOpenDate = DateTime.parse(lastOpenDateStr);
    final lastOpenDateOnly = DateTime(
      lastOpenDate.year,
      lastOpenDate.month,
      lastOpenDate.day,
    );

    if (todayDate.isAfter(lastOpenDateOnly)) {
      // First open of a new day
      await _updateLastOpenDate(todayDate);
      return true;
    }

    // Same user, already opened today - incremental sync
    return false;
  }

  /// Legacy method for backward compatibility
  /// Check if this is the first app open today (ignores user changes)
  Future<bool> isFirstOpenToday() async {
    final prefs = await SharedPreferences.getInstance();
    final lastOpenDateStr = prefs.getString(_lastOpenDateKey);
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);

    if (lastOpenDateStr == null) {
      await _updateLastOpenDate(todayDate);
      return true;
    }

    final lastOpenDate = DateTime.parse(lastOpenDateStr);
    final lastOpenDateOnly = DateTime(
      lastOpenDate.year,
      lastOpenDate.month,
      lastOpenDate.day,
    );

    if (todayDate.isAfter(lastOpenDateOnly)) {
      await _updateLastOpenDate(todayDate);
      return true;
    }

    return false;
  }

  /// Update the last app open timestamp
  Future<void> _updateLastOpenDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastOpenDateKey, date.toIso8601String());
  }

  /// Update the current user info (ID and username)
  Future<void> _updateUserInfo(String userId, String? username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUserIdKey, userId);
    if (username != null) {
      await prefs.setString(_lastUsernameKey, username);
    }
  }

  /// Clear all tracking data (on logout)
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastOpenDateKey);
    await prefs.remove(_lastUserIdKey);
    await prefs.remove(_lastUsernameKey);
  }

  /// Clear only the last open date (keep user tracking)
  Future<void> clearLastOpenDate() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastOpenDateKey);
  }

  /// Get the last open date (for debugging)
  Future<DateTime?> getLastOpenDate() async {
    final prefs = await SharedPreferences.getInstance();
    final lastOpenDateStr = prefs.getString(_lastOpenDateKey);
    if (lastOpenDateStr == null) return null;
    return DateTime.parse(lastOpenDateStr);
  }

  /// Get the last user ID (for debugging)
  Future<String?> getLastUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastUserIdKey);
  }

  /// Get the last username (for debugging)
  Future<String?> getLastUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastUsernameKey);
  }
}
