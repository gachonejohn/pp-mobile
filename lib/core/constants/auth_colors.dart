import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Authentication specific colors that extend the main app colors
/// Uses different names to avoid conflicts with existing AppColors
class AuthColors {
  // Authentication Primary Colors - Blue theme from mockup
  static const Color authPrimary = Color(0xFF012F6B); // Main auth button color
  static const Color authPrimaryLight = Color(0xFF1A4A8A);
  static const Color authPrimaryDark = Color(0xFF001A3D);
  
  // Authentication Background Colors
  static const Color authBackgroundWhite = AppColors.backgroundPrimary;
  static const Color authBackgroundGray = Color(0xFFF8F9FA);
  static const Color authInputBackground = Color(0xFFF8F9FA);
  
  // Authentication Text Colors
  static const Color authTextOnPrimary = Color(0xFFFFFFFF); // White text on blue
  static const Color authTextPrimary = AppColors.textPrimary;
  static const Color authTextSecondary = AppColors.textSecondary;
  static const Color authTextHint = Color(0xFF9CA3AF);
  static const Color authTextError = Color(0xFFDC2626);
  static const Color authTextSuccess = Color(0xFF059669);
  static const Color authTextLink = Color(0xFF012F6B); // Same as primary for links
  
  // Authentication Border Colors
  static const Color authBorderLight = Color(0xFFE5E7EB);
  static const Color authBorderFocus = Color(0xFF012F6B); // Primary color for focused inputs
  static const Color authBorderError = Color(0xFFDC2626);
  
  // Authentication Icon Colors
  static const Color authIconPrimary = AppColors.iconPrimary;
  static const Color authIconSecondary = Color(0xFF9CA3AF);
  static const Color authIconOnPrimary = Color(0xFFFFFFFF);
  
  // Authentication State Colors
  static const Color authErrorColor = Color(0xFFDC2626);
  static const Color authWarningColor = Color(0xFFF59E0B);
  static const Color authSuccessColor = Color(0xFF059669);
  static const Color authInfoColor = Color(0xFF3B82F6);
  
  // Google Brand Colors
  static const Color googleRed = Color(0xFFDB4437);
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF0F9D58);
  static const Color googleYellow = Color(0xFFF4B400);
  
  // Authentication Gradient
  static const LinearGradient authPrimaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF012F6B),
      Color(0xFF1A4A8A),
    ],
  );
  
  // Loading and Disabled States
  static const Color authDisabledBackground = Color(0xFFE5E7EB);
  static const Color authDisabledText = Color(0xFF9CA3AF);
  static const Color authLoadingIndicator = Color(0xFFFFFFFF);
  
  // OTP Specific Colors
  static const Color otpBoxBackground = Color(0xFFF8F9FA);
  static const Color otpBoxBorder = Color(0xFFE5E7EB);
  static const Color otpBoxFocused = Color(0xFF012F6B);
  static const Color otpBoxError = Color(0xFFDC2626);
  
  // Helper method to add opacity
  static Color withAuthOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }
}