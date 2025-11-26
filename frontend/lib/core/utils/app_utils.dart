import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import 'dart:async';
import '../services/logger_service.dart';
// Firebase services (Commented out until configured)
// import 'package:firebase_analytics/firebase_analytics.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class AppUtils {
  // Show success snackbar
  static void showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      backgroundColor: AppColors.success,
      colorText: AppColors.surface,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.check_circle, color: AppColors.surface),
    );
  }

  // Show error snackbar
  static void showError(String message) {
    Get.snackbar(
      'Error',
      message,
      backgroundColor: AppColors.error,
      colorText: AppColors.surface,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.error, color: AppColors.surface),
    );
  }

  // Show warning snackbar
  static void showWarning(String message) {
    Get.snackbar(
      'Warning',
      message,
      backgroundColor: AppColors.warning,
      colorText: AppColors.surface,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.warning, color: AppColors.surface),
    );
  }

  // Show info snackbar
  static void showInfo(String message) {
    Get.snackbar(
      'Info',
      message,
      backgroundColor: AppColors.info,
      colorText: AppColors.surface,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.info, color: AppColors.surface),
    );
  }

  // Show loading dialog
  static void showLoading({String message = 'Loading...'}) {
    Get.dialog(
      PopScope(
        canPop: false, // Prevents popping the route (blocks back navigation)
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: AppColors.primary),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  // Hide loading dialog
  static void hideLoading() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }

  // Show confirmation dialog
  static Future<bool> showConfirmDialog({
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
  }) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              cancelText,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(
              confirmText,
              style: const TextStyle(color: AppColors.surface),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // Format date
  static String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  // Format time
  static String formatTime(DateTime time) {
    return "${time.hour.toString().padLeft(2, '0')}:"
        "${time.minute.toString().padLeft(2, '0')}";
  }

  // Validate email format
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w.+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$').hasMatch(email);
  }

  // Validate phone number
  static bool isValidPhone(String phone) {
    return RegExp(r'^\+?[1-9]\d{1,14}$').hasMatch(phone);
  }

  // Generate random string
  static String generateRandomString(int length) {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return String.fromCharCodes(
      Iterable.generate(
        length,
        (_) => chars.codeUnitAt(
          (chars.length * (DateTime.now().millisecondsSinceEpoch % 1000) / 1000)
              .floor(),
        ),
      ),
    );
  }

  // ========== ADDITIONAL METHODS FOR ENHANCED FUNCTIONALITY ==========

  /// Log events for analytics (Firebase, Mixpanel, etc.)
  static void logEvent(String eventName, Map<String, dynamic> parameters) {
    // For development, just print to console
    // In production, integrate with your analytics service
    Get.find<LoggerService>().d(
      'Event: $eventName params: $parameters',
      tag: 'AppUtils',
    );
    // Forward to Firebase Analytics (ignore failures silently)
    // Commented out until Firebase is configured
    // try {
    //   // Event name must be <=40 chars, alphanumeric/underscore per Firebase rules
    //   final sanitizedName = eventName
    //       .toLowerCase()
    //       .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
    //       .replaceAll(RegExp(r'_+'), '_')
    //       .trim()
    //       .substring(0, eventName.length < 40 ? eventName.length : 40);
    //   FirebaseAnalytics.instance.logEvent(
    //     name: sanitizedName,
    //     parameters: parameters,
    //   );
    // } catch (_) {}
  }

  /// Log errors for crash reporting (Firebase Crashlytics, Sentry, etc.)
  static void logError(
    String tag,
    String message, [
    dynamic error,
    StackTrace? stackTrace,
  ]) {
    // For development, print to console
    final logger = Get.find<LoggerService>();
    if (error != null || stackTrace != null) {
      logger.e(
        'Error [$tag]: $message',
        tag: 'AppUtils',
        error: error,
        stackTrace: stackTrace,
      );
    } else {
      logger.e('Error [$tag]: $message', tag: 'AppUtils');
    }

    // Commented out until Firebase is configured
    // try {
    //   FirebaseCrashlytics.instance.recordError(
    //     error ?? message,
    //     stackTrace ?? StackTrace.current,
    //     reason: '[$tag] $message',
    //   );
    // } catch (_) {}
  }

  /// Exit the application
  static void exitApp() {
    SystemNavigator.pop();
  }

  /// Vibrate device (for haptic feedback)
  static void vibrate() {
    HapticFeedback.lightImpact();
  }

  /// Heavy vibration (for important alerts)
  static void heavyVibrate() {
    HapticFeedback.heavyImpact();
  }

  /// Copy text to clipboard
  static void copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    showSuccess('Copied to clipboard');
  }

  /// Hide keyboard
  static void hideKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  /// Show bottom sheet
  static void showBottomSheet({
    required Widget child,
    bool isScrollControlled = false,
    bool enableDrag = true,
    Color? backgroundColor,
  }) {
    Get.bottomSheet(
      child,
      isScrollControlled: isScrollControlled,
      enableDrag: enableDrag,
      backgroundColor: backgroundColor ?? AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }

  /// Show custom dialog
  static void showCustomDialog({
    required Widget child,
    bool barrierDismissible = true,
    Color? barrierColor,
  }) {
    Get.dialog(
      child,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor,
    );
  }

  /// Format file size
  static String formatFileSize(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    final i = (bytes.bitLength - 1) ~/ 10;
    return "${(bytes / (1 << (i * 10))).toStringAsFixed(1)} ${suffixes[i]}";
  }

  /// Format duration
  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));

    if (duration.inHours > 0) {
      return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
    } else {
      return "$twoDigitMinutes:$twoDigitSeconds";
    }
  }

  /// Validate password strength
  static bool isStrongPassword(String password) {
    if (password.length < 8) return false;

    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasNumbers = password.contains(RegExp(r'[0-9]'));
    bool hasSpecialChars = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    return hasUppercase && hasLowercase && hasNumbers && hasSpecialChars;
  }

  /// Get password strength score (0-4)
  static int getPasswordStrength(String password) {
    int score = 0;

    if (password.length >= 8) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[a-z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;

    return score > 4 ? 4 : score;
  }

  /// Get password strength description
  static String getPasswordStrengthText(int strength) {
    switch (strength) {
      case 0:
      case 1:
        return 'Very Weak';
      case 2:
        return 'Weak';
      case 3:
        return 'Medium';
      case 4:
        return 'Strong';
      default:
        return 'Very Weak';
    }
  }

  /// Get password strength color
  static Color getPasswordStrengthColor(int strength) {
    switch (strength) {
      case 0:
      case 1:
        return AppColors.error;
      case 2:
        return AppColors.warning;
      case 3:
        return Colors.orange;
      case 4:
        return AppColors.success;
      default:
        return AppColors.error;
    }
  }

  /// Check internet connectivity
  static Future<bool> hasInternetConnection() async {
    try {
      // You can implement actual network check here
      // For now, return true
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Debounce function calls
  static Timer? _debounceTimer;
  static void debounce(
    VoidCallback callback, {
    Duration duration = const Duration(milliseconds: 500),
  }) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(duration, callback);
  }

  /// Throttle function calls
  static DateTime? _lastThrottleTime;
  static void throttle(
    VoidCallback callback, {
    Duration duration = const Duration(milliseconds: 1000),
  }) {
    final now = DateTime.now();
    if (_lastThrottleTime == null ||
        now.difference(_lastThrottleTime!) >= duration) {
      _lastThrottleTime = now;
      callback();
    }
  }
}
