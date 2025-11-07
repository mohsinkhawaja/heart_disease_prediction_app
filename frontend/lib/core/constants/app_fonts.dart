import 'package:flutter/material.dart';

class AppFonts {
  // Font families
  static const String primaryFont = 'Roboto';
  static const String secondaryFont = 'OpenSans';
  static const String headingFont = 'Poppins';
  static const String monospaceFont = 'RobotoMono';
  
  // Font weights
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;
  
  // Font sizes
  static const double extraSmall = 10.0;
  static const double small = 12.0;
  static const double mediumfont = 14.0;
  static const double large = 16.0;
  static const double extraLarge = 18.0;
  static const double heading6 = 20.0;
  static const double heading5 = 22.0;
  static const double heading4 = 24.0;
  static const double heading3 = 28.0;
  static const double heading2 = 32.0;
  static const double heading1 = 36.0;
  static const double display = 40.0;
  
  // Text styles for headings
  static const TextStyle headlineExtraLarge = TextStyle(
    fontFamily: headingFont,
    fontSize: display,
    fontWeight: bold,
    height: 1.2,
  );
  
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: headingFont,
    fontSize: heading1,
    fontWeight: bold,
    height: 1.2,
  );
  
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: headingFont,
    fontSize: heading2,
    fontWeight: semiBold,
    height: 1.3,
  );
  
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: headingFont,
    fontSize: heading3,
    fontWeight: semiBold,
    height: 1.3,
  );
  
  // Title text styles
  static const TextStyle titleLarge = TextStyle(
    fontFamily: primaryFont,
    fontSize: heading4,
    fontWeight: medium,
    height: 1.4,
  );
  
  static const TextStyle titleMedium = TextStyle(
    fontFamily: primaryFont,
    fontSize: heading5,
    fontWeight: medium,
    height: 1.4,
  );
  
  static const TextStyle titleSmall = TextStyle(
    fontFamily: primaryFont,
    fontSize: heading6,
    fontWeight: medium,
    height: 1.4,
  );
  
  // Body text styles
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: primaryFont,
    fontSize: large,
    fontWeight: regular,
    height: 1.5,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: regular,
    height: 1.5,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontFamily: primaryFont,
    fontSize: small,
    fontWeight: regular,
    height: 1.5,
  );
  
  // Label text styles
  static const TextStyle labelLarge = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: medium,
    height: 1.4,
  );
  
  static const TextStyle labelMedium = TextStyle(
    fontFamily: primaryFont,
    fontSize: small,
    fontWeight: medium,
    height: 1.4,
  );
  
  static const TextStyle labelSmall = TextStyle(
    fontFamily: primaryFont,
    fontSize: extraSmall,
    fontWeight: medium,
    height: 1.4,
  );
  
  // Special text styles
  static const TextStyle caption = TextStyle(
    fontFamily: primaryFont,
    fontSize: small,
    fontWeight: regular,
    height: 1.3,
  );
  
  static const TextStyle overline = TextStyle(
    fontFamily: primaryFont,
    fontSize: extraSmall,
    fontWeight: regular,
    height: 1.3,
    letterSpacing: 1.5,
  );
  
  static const TextStyle button = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: medium,
    height: 1.0,
    letterSpacing: 0.5,
  );
  
  // Medical/Clinical text styles
  static const TextStyle medicalData = TextStyle(
    fontFamily: monospaceFont,
    fontSize: mediumfont,
    fontWeight: regular,
    height: 1.4,
  );
  
  static const TextStyle medicalLabel = TextStyle(
    fontFamily: primaryFont,
    fontSize: small,
    fontWeight: semiBold,
    height: 1.3,
    letterSpacing: 0.3,
  );
  
  static const TextStyle diagnosis = TextStyle(
    fontFamily: primaryFont,
    fontSize: large,
    fontWeight: semiBold,
    height: 1.4,
  );
  
  static const TextStyle prescription = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: regular,
    height: 1.6,
  );
  
  // Status text styles
  static const TextStyle statusNormal = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: semiBold,
    height: 1.3,
  );
  
  static const TextStyle statusAbnormal = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: semiBold,
    height: 1.3,
  );
  
  static const TextStyle statusCritical = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: bold,
    height: 1.3,
  );
  
  // Input text styles
  static const TextStyle inputText = TextStyle(
    fontFamily: primaryFont,
    fontSize: large,
    fontWeight: regular,
    height: 1.4,
  );
  
  static const TextStyle inputLabel = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: medium,
    height: 1.3,
  );
  
  static const TextStyle inputHint = TextStyle(
    fontFamily: primaryFont,
    fontSize: large,
    fontWeight: regular,
    height: 1.4,
  );
  
  static const TextStyle inputError = TextStyle(
    fontFamily: primaryFont,
    fontSize: small,
    fontWeight: regular,
    height: 1.3,
  );
  
  // Navigation text styles
  static const TextStyle navLabel = TextStyle(
    fontFamily: primaryFont,
    fontSize: extraSmall,
    fontWeight: medium,
    height: 1.2,
  );
  
  static const TextStyle tabLabel = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: medium,
    height: 1.3,
  );
  
  // Card text styles
  static const TextStyle cardTitle = TextStyle(
    fontFamily: primaryFont,
    fontSize: large,
    fontWeight: semiBold,
    height: 1.3,
  );
  
  static const TextStyle cardSubtitle = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: regular,
    height: 1.4,
  );
  
  static const TextStyle cardBody = TextStyle(
    fontFamily: primaryFont,
    fontSize: small,
    fontWeight: regular,
    height: 1.5,
  );
  
  // List text styles
  static const TextStyle listTitle = TextStyle(
    fontFamily: primaryFont,
    fontSize: large,
    fontWeight: medium,
    height: 1.3,
  );
  
  static const TextStyle listSubtitle = TextStyle(
    fontFamily: primaryFont,
    fontSize: mediumfont,
    fontWeight: regular,
    height: 1.4,
  );
  
  static const TextStyle listCaption = TextStyle(
    fontFamily: primaryFont,
    fontSize: small,
    fontWeight: regular,
    height: 1.3,
  );
  
  // Utility functions
  static TextStyle withColor(TextStyle style, Color color) {
    return style.copyWith(color: color);
  }
  
  static TextStyle withSize(TextStyle style, double size) {
    return style.copyWith(fontSize: size);
  }
  
  static TextStyle withWeight(TextStyle style, FontWeight weight) {
    return style.copyWith(fontWeight: weight);
  }
  
  static TextStyle withHeight(TextStyle style, double height) {
    return style.copyWith(height: height);
  }
  
  static TextStyle withSpacing(TextStyle style, double spacing) {
    return style.copyWith(letterSpacing: spacing);
  }
}
