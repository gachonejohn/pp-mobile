import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/auth_colors.dart';
import '../../../../core/constants/auth_text_styles.dart';
import '../../../../core/constants/auth_constants.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'login_page.dart';

/// Password reset confirmation page
/// Allows users to set a new password after OTP verification
/// Matches API: /acc/api/auth/password-reset/confirm/
class PasswordResetConfirmPage extends StatefulWidget {
  final String accId;

  const PasswordResetConfirmPage({
    super.key,
    required this.accId,
  });

  @override
  State<PasswordResetConfirmPage> createState() =>
      _PasswordResetConfirmPageState();
}

class _PasswordResetConfirmPageState extends State<PasswordResetConfirmPage> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _newPasswordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _newPasswordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.authBackgroundWhite,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            // Show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AuthColors.authErrorColor,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          } else if (state is AuthPasswordResetSuccess) {
            // Show success message and navigate to login
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );

            // Navigate to login page and remove all previous routes using GoRouter
            context.go('/login');
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Back button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                     onPressed: () => context.pop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AuthColors.authIconPrimary,
                        size: 24,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Title
                  Text(
                    'Set New Password',
                    style: AuthTextStyles.otpTitle.copyWith(
                      color: AuthColors.authTextPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  // Subtitle/Instructions
                  Text(
                    'Create a new password for your account. Make sure it\'s strong and secure.',
                    style: AuthTextStyles.otpSubtitle.copyWith(
                      color: AuthColors.authTextSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 48),

                  // New password field
                  CustomTextField(
                    hintText: 'Enter new password',
                    controller: _newPasswordController,
                    focusNode: _newPasswordFocusNode,
                    obscureText: !_isNewPasswordVisible,
                    textInputAction: TextInputAction.next,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _isNewPasswordVisible = !_isNewPasswordVisible;
                        });
                      },
                      icon: Icon(
                        _isNewPasswordVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AuthColors.authIconSecondary,
                      ),
                    ),
                    onSubmitted: (_) =>
                        _confirmPasswordFocusNode.requestFocus(),
                    validator: _validateNewPassword,
                  ),

                  const SizedBox(height: 16),

                  // Confirm password field
                  CustomTextField(
                    hintText: 'Confirm new password',
                    controller: _confirmPasswordController,
                    focusNode: _confirmPasswordFocusNode,
                    obscureText: !_isConfirmPasswordVisible,
                    textInputAction: TextInputAction.done,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _isConfirmPasswordVisible =
                              !_isConfirmPasswordVisible;
                        });
                      },
                      icon: Icon(
                        _isConfirmPasswordVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AuthColors.authIconSecondary,
                      ),
                    ),
                    onSubmitted: (_) => _handleResetPassword(),
                    validator: _validateConfirmPassword,
                  ),

                  const SizedBox(height: 8),

                  // Password requirements helper text
                  Text(
                    'Password must contain at least 8 characters with uppercase, lowercase, number, and special character',
                    style: AuthTextStyles.authHelperText.copyWith(
                      color: AuthColors.authTextSecondary,
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Reset password button
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      return CustomButton.primary(
                        text: 'Reset Password',
                        onPressed: _handleResetPassword,
                        isLoading: state is AuthLoading,
                      );
                    },
                  ),

                  const Spacer(),

                  // Security note
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AuthColors.authInfoColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AuthColors.authInfoColor.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AuthColors.authInfoColor,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'After resetting your password, you\'ll need to log in again with your new credentials.',
                            style: AuthTextStyles.authHelperText.copyWith(
                              color: AuthColors.authInfoColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Validate new password input
  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a new password';
    }

    if (value.length < AuthConstants.authMinPasswordLength) {
      return 'Password must be at least ${AuthConstants.authMinPasswordLength} characters';
    }

    if (value.length > AuthConstants.authMaxPasswordLength) {
      return 'Password must be less than ${AuthConstants.authMaxPasswordLength} characters';
    }

    // Use auth constants password reset pattern for stronger validation
    if (!RegExp(AuthConstants.authPasswordResetPattern).hasMatch(value)) {
      return 'Password must contain uppercase, lowercase, number, and special character';
    }

    return null;
  }

  /// Validate confirm password input
  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your new password';
    }

    if (value != _newPasswordController.text) {
      return 'Passwords do not match';
    }

    return null;
  }

  /// Handle password reset confirmation
  void _handleResetPassword() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
            AuthPasswordResetConfirmRequested(
              accId: widget.accId,
              newPassword: _newPasswordController.text,
              confirmPassword: _confirmPasswordController.text,
            ),
          );
    }
  }
}
