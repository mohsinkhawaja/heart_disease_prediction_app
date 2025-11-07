import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF2E86AB);
  static const Color primaryLight = Color(0xFF62B3D6);
  static const Color primaryDark = Color(0xFF1A5D7D);

  // Secondary colors
  static const Color secondary = Color(0xFFF24236);
  static const Color secondaryLight = Color(0xFFFF7D6B);
  static const Color secondaryDark = Color(0xFFD32F2F);

  // Accent colors
  static const Color accent = Color(0xFFA23B72);
  static const Color accentLight = Color(0xFFD55B9F);
  static const Color accentDark = Color(0xFF7A2D55);

  // Neutral colors
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);

  // Text colors
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color textLight = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status colors
  static const Color success = Color(0xFF28A745);
  static const Color successLight = Color(0xFF71C57A);
  static const Color warning = Color(0xFFFFC107);
  static const Color warningLight = Color(0xFFFFD54F);
  static const Color error = Color(0xFFDC3545);
  static const Color errorLight = Color(0xFFEF5350);
  static const Color info = Color(0xFF17A2B8);
  static const Color infoLight = Color(0xFF4FC3F7);

  // Medical/Health specific colors
  static const Color heartRate = Color(0xFFE74C3C);
  static const Color normal = Color(0xFF27AE60);
  static const Color abnormal = Color(0xFFE67E22);
  static const Color critical = Color(0xFFE74C3C);

  // Utility colors
  static const Color grey = Color(0xFF6C757D);
  static const Color greyLight = Color(0xFFE9ECEF);
  static const Color greyDark = Color(0xFF495057);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color border = Color(0xFFDEE2E6);
  static const Color outline = Color(0xFF79747E);
  static const Color outlineVariant = Color(0xFFCAC4D0);
  static const Color backgroundSecondary = Color(0xFFF8F9FA);

  // Gradient colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFF8F9FA), Color(0xFFFFFFFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Role-specific colors
  static const Color patient = Color(0xFF2E86AB);
  static const Color doctor = Color(0xFF27AE60);
  static const Color admin = Color(0xFFA23B72);

  // Card colors
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color cardShadow = Color(0x1A000000);

  // Button colors
  static const Color buttonPrimary = primary;
  static const Color buttonSecondary = secondary;
  static const Color buttonDisabled = Color(0xFFBDBDBD);
  static const Color buttonText = Color(0xFFFFFFFF);

  // Input colors
  static const Color inputBackground = Color(0xFFFFFFFF);
  static const Color inputBorder = Color(0xFFCED4DA);
  static const Color inputFocused = primary;
  static const Color inputError = error;

  // Navigation colors
  static const Color navBackground = Color(0xFFFFFFFF);
  static const Color navSelected = primary;
  static const Color navUnselected = Color(0xFF9CA3AF);

  // Chart colors
  static const List<Color> chartColors = [
    Color(0xFF2E86AB),
    Color(0xFFF24236),
    Color(0xFFA23B72),
    Color(0xFF28A745),
    Color(0xFFFFC107),
    Color(0xFF17A2B8),
    Color(0xFF6F42C1),
    Color(0xFFE67E22),
  ];

  // Priority colors
  static const Color priorityLow = Color(0xFF28A745);
  static const Color priorityNormal = Color(0xFF17A2B8);
  static const Color priorityHigh = Color(0xFFFFC107);
  static const Color priorityUrgent = Color(0xFFDC3545);

  // Status indicators
  static const Color statusActive = Color(0xFF28A745);
  static const Color statusInactive = Color(0xFF6C757D);
  static const Color statusPending = Color(0xFFFFC107);
  static const Color statusRejected = Color(0xFFDC3545);
  static const Color statusApproved = Color(0xFF28A745);
}
