import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

/// Custom button widget following the design system
/// Implements the button styles from the mockup with proper padding and styling
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final ButtonType type;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double? width;
  final double height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.type = ButtonType.primary,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.width,
    this.height = 48.0, // Standard button height from design
    this.padding,
    this.borderRadius,
  });

  /// Primary button constructor - main action button
  const CustomButton.primary({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.width,
    this.height = 48.0,
    this.textColor, // <-- add this line
  })  : type = ButtonType.primary,
        backgroundColor = null,
        borderColor = null,
        padding = null,
        borderRadius = null;

  /// Secondary button constructor - less emphasized actions
  const CustomButton.secondary({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.width,
    this.height = 48.0,
    this.textColor,
  })  : type = ButtonType.secondary,
        backgroundColor = null,
        borderColor = null,
        padding = null,
        borderRadius = null;

  /// Outlined button constructor - tertiary actions
  const CustomButton.outlined({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.width,
    this.height = 48.0,
    this.textColor,
  })  : type = ButtonType.outlined,
        backgroundColor = null,
        borderColor = null,
        padding = null,
        borderRadius = null;

  /// Text button constructor - minimal emphasis
  const CustomButton.text({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.width,
    this.height = 48.0,
    this.textColor,
  })  : type = ButtonType.text,
        backgroundColor = null,
        borderColor = null,
        padding = null,
        borderRadius = null;

  /// Google sign-in button constructor
  const CustomButton.google({
    super.key,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.width,
    this.height = 48.0, required String text,
  })  : text = 'Continue with Google',
        type = ButtonType.google,
        icon = null,
        backgroundColor = null,
        textColor = null,
        borderColor = null,
        padding = null,
        borderRadius = null;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = (isEnabled && !isLoading) ? onPressed : null;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: _buildButton(context, effectiveOnPressed),
    );
  }

  /// Build the appropriate button based on type
  Widget _buildButton(BuildContext context, VoidCallback? effectiveOnPressed) {
    switch (type) {
      case ButtonType.primary:
        return _buildPrimaryButton(context, effectiveOnPressed);
      case ButtonType.secondary:
        return _buildSecondaryButton(context, effectiveOnPressed);
      case ButtonType.outlined:
        return _buildOutlinedButton(context, effectiveOnPressed);
      case ButtonType.text:
        return _buildTextButton(context, effectiveOnPressed);
      case ButtonType.google:
        return _buildGoogleButton(context, effectiveOnPressed);
    }
  }

  /// Build primary button - main action button with primary color
  Widget _buildPrimaryButton(BuildContext context, VoidCallback? effectiveOnPressed) {
    return ElevatedButton(
      onPressed: effectiveOnPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AppColors.primary500,
        foregroundColor: textColor ?? AppColors.textPrimary,
        disabledBackgroundColor: AppColors.primary200,
        disabledForegroundColor: (textColor ?? AppColors.textPrimary).withOpacity(0.6),
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(10),
        ),
        textStyle: AppTextStyles.buttonMedium.copyWith(
          color: textColor ?? AppColors.textPrimary,
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  /// Build secondary button - less emphasized action
  Widget _buildSecondaryButton(BuildContext context, VoidCallback? effectiveOnPressed) {
    return ElevatedButton(
      onPressed: effectiveOnPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AppColors.backgroundSecondary,
        foregroundColor: textColor ?? AppColors.textPrimary,
        disabledBackgroundColor: AppColors.backgroundSecondary.withOpacity(0.6),
        disabledForegroundColor: textColor ?? AppColors.textSecondary,
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(10),
        ),
        textStyle: AppTextStyles.buttonMedium.copyWith(
          color: textColor ?? AppColors.textPrimary,
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  /// Build outlined button - tertiary action with border
  Widget _buildOutlinedButton(BuildContext context, VoidCallback? effectiveOnPressed) {
    return OutlinedButton(
      onPressed: effectiveOnPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: textColor ?? AppColors.primary500,
        disabledForegroundColor: textColor ?? AppColors.textSecondary,
        backgroundColor: backgroundColor ?? Colors.transparent,
        side: BorderSide(
          color: borderColor ?? AppColors.primary500,
          width: 1.5,
        ),
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(10),
        ),
        textStyle: AppTextStyles.buttonMedium.copyWith(
          color: textColor ?? AppColors.primary500,
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  /// Build text button - minimal emphasis
  Widget _buildTextButton(BuildContext context, VoidCallback? effectiveOnPressed) {
    return TextButton(
      onPressed: effectiveOnPressed,
      style: TextButton.styleFrom(
        foregroundColor: textColor ?? AppColors.primary500,
        disabledForegroundColor: textColor ?? AppColors.textSecondary,
        backgroundColor: backgroundColor ?? Colors.transparent,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(10),
        ),
        textStyle: AppTextStyles.buttonMedium.copyWith(
          color: textColor ?? AppColors.primary500,
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  /// Build Google sign-in button with Google branding
  Widget _buildGoogleButton(BuildContext context, VoidCallback? effectiveOnPressed) {
    return OutlinedButton(
      onPressed: effectiveOnPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        disabledForegroundColor: AppColors.textSecondary,
        backgroundColor: Colors.white,
        side: const BorderSide(
          color: AppColors.borderLight,
          width: 1.5,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: AppTextStyles.buttonMedium.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.textSecondary),
              ),
            )
          else ...[
            // Google logo
            Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/icons/google_logo.png'),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              text,
              style: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Build button content with loading state and optional icon
  Widget _buildButtonContent() {
    if (isLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: textColor ?? AppColors.textPrimary,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppTextStyles.buttonMedium.copyWith(
              color: textColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      );
    }

    return Text(
      text,
      style: AppTextStyles.buttonMedium.copyWith(
        color: textColor ?? AppColors.textPrimary,
      ),
    );
  }
}

/// Button type enumeration
enum ButtonType {
  primary,
  secondary,
  outlined,
  text,
  google,
}