import 'package:flutter/material.dart';
import 'auth_colors.dart';
import 'app_text_styles.dart';

/// Authentication specific text styles that extend the main app text styles
/// Uses different names to avoid conflicts with existing AppTextStyles
class AuthTextStyles {
  // Font family - using same as main app
  static const String authFontFamily = 'Inter';

  // Authentication Page Titles
  static const TextStyle authPageTitle = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700, // Bold
    height: 1.2,
    color: AuthColors.authTextOnPrimary,
  );

  static const TextStyle authPageSubtitle = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400, // Regular
    height: 1.4,
    color: AuthColors.authTextOnPrimary,
  );

  // Input Field Styles
  static const TextStyle authInputLabel = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    height: 1.3,
    color: AuthColors.authTextPrimary,
  );

  static const TextStyle authInputText = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400, // Regular
    height: 1.3,
    color: AuthColors.authTextPrimary,
  );

  static const TextStyle authInputHint = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400, // Regular
    height: 1.3,
    color: AuthColors.authTextHint,
  );

  static const TextStyle authInputError = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    height: 1.3,
    color: AuthColors.authTextError,
  );

  // Button Text Styles
  static const TextStyle authButtonLarge = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.25,
    color: AuthColors.authTextOnPrimary,
  );

  static const TextStyle authButtonMedium = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.25,
    color: AuthColors.authTextOnPrimary,
  );

  static const TextStyle authButtonSecondary = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.25,
    color: AuthColors.authTextPrimary,
  );

  // Link Styles
  static const TextStyle authLinkPrimary = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.3,
    color: AuthColors.authTextLink,
  );

  static const TextStyle authLinkSecondary = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400, // Regular
    height: 1.3,
    color: AuthColors.authTextSecondary,
    decoration: TextDecoration.underline,
  );

  // OTP Styles
  static const TextStyle otpTitle = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.3,
    color: AuthColors.authTextPrimary,
  );

  static const TextStyle otpSubtitle = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400, // Regular
    height: 1.5,
    color: AuthColors.authTextSecondary,
  );

  static const TextStyle otpDigitText = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.2,
    color: AuthColors.authTextPrimary,
    letterSpacing: 8.0,
  );

  static const TextStyle otpTimer = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400, // Regular
    height: 1.3,
    color: AuthColors.authTextSecondary,
  );

  // Helper Text Styles
  static const TextStyle authHelperText = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    height: 1.3,
    color: AuthColors.authTextSecondary,
  );

  static const TextStyle authCaptionText = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    height: 1.3,
    color: AuthColors.authTextSecondary,
  );

  // Success/Error Message Styles
  static const TextStyle authSuccessMessage = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    height: 1.3,
    color: AuthColors.authSuccessColor,
  );

  static const TextStyle authErrorMessage = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    height: 1.3,
    color: AuthColors.authErrorColor,
  );

  // Divider Text Style
  static const TextStyle authDividerText = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    height: 1.3,
    color: AuthColors.authTextSecondary,
  );

  // Google Button Text
  static const TextStyle googleButtonText = TextStyle(
    fontFamily: authFontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.25,
    color: AuthColors.authTextPrimary,
  );

  static var authLabelText;

  // Utility methods for creating variations
  static TextStyle withAuthColor(TextStyle style, Color color) {
    return style.copyWith(color: color);
  }

  static TextStyle withAuthWeight(TextStyle style, FontWeight weight) {
    return style.copyWith(fontWeight: weight);
  }

  static TextStyle withAuthSize(TextStyle style, double size) {
    return style.copyWith(fontSize: size);
  }
}