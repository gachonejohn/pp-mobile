import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/auth_colors.dart';
import '../../../../core/constants/auth_text_styles.dart';
import '../../../../core/constants/auth_constants.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

/// Change Password page for logged-in users
/// Allows users to change their current password without OTP verification
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _oldPasswordFocusNode = FocusNode();
  final _newPasswordFocusNode = FocusNode();

  bool _isOldPasswordVisible = false;
  bool _isNewPasswordVisible = false;

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _oldPasswordFocusNode.dispose();
    _newPasswordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.authBackgroundWhite,
      appBar: AppBar(
        backgroundColor: AuthColors.authBackgroundWhite,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back,
            color: AuthColors.authIconPrimary,
            size: 24,
          ),
        ),
        title: Text(
          'Change Password',
          style: _getSafeTextStyle(AuthTextStyles.authPageTitle).copyWith(
            fontSize: 20,
            color: AuthColors.authTextPrimary,
          ),
        ),
        centerTitle: true,
      ),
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
          } else if (state is AuthSuccess) {
            // Show success message and navigate back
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

            // Navigate back to previous screen after a short delay
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                context.pop();
              }
            });
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),

                // Instructions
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
                          'Enter your current password and choose a new secure password.',
                          style:
                              _getSafeTextStyle(AuthTextStyles.authHelperText)
                                  .copyWith(
                            color: AuthColors.authInfoColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Current password field
                Text(
                  'Current Password',
                  style:
                      _getSafeTextStyle(AuthTextStyles.authLabelText).copyWith(
                    color: AuthColors.authTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  hintText: 'Enter your current password',
                  controller: _oldPasswordController,
                  focusNode: _oldPasswordFocusNode,
                  obscureText: !_isOldPasswordVisible,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _isOldPasswordVisible = !_isOldPasswordVisible;
                      });
                    },
                    icon: Icon(
                      _isOldPasswordVisible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AuthColors.authIconSecondary,
                    ),
                  ),
                  onSubmitted: (_) => _newPasswordFocusNode.requestFocus(),
                  validator: _validateOldPassword,
                ),

                const SizedBox(height: 24),

                // New password field
                Text(
                  'New Password',
                  style:
                      _getSafeTextStyle(AuthTextStyles.authLabelText).copyWith(
                    color: AuthColors.authTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  hintText: 'Enter your new password',
                  controller: _newPasswordController,
                  focusNode: _newPasswordFocusNode,
                  obscureText: !_isNewPasswordVisible,
                  textInputAction: TextInputAction.done,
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
                  onSubmitted: (_) => _handleChangePassword(),
                  validator: _validateNewPassword,
                ),

                const SizedBox(height: 8),

                // Password requirements helper text
                Text(
                  'Password must contain at least 8 characters with uppercase, lowercase, number, and special character',
                  style:
                      _getSafeTextStyle(AuthTextStyles.authHelperText).copyWith(
                    color: AuthColors.authTextSecondary,
                  ),
                ),

                const SizedBox(height: 48),

                // Change password button
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return CustomButton.primary(
                      text: 'Change Password',
                      onPressed: _handleChangePassword,
                      isLoading: state is AuthLoading,
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Security note
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.orange.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.security,
                        color: Colors.orange[700],
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'For security reasons, you may need to log in again after changing your password.',
                          style:
                              _getSafeTextStyle(AuthTextStyles.authHelperText)
                                  .copyWith(
                            color: Colors.orange[700],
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
    );
  }

  /// Safe text style getter with fallback
  TextStyle _getSafeTextStyle(TextStyle? style) {
    return style ??
        const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: Colors.black,
        );
  }

  /// Validate current password input
  String? _validateOldPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your current password';
    }

    if (value.length < AuthConstants.authMinPasswordLength) {
      return 'Password must be at least ${AuthConstants.authMinPasswordLength} characters';
    }

    return null;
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

    // Use auth constants password pattern for validation
    if (!RegExp(AuthConstants.authPasswordResetPattern).hasMatch(value)) {
      return 'Password must contain uppercase, lowercase, number, and special character';
    }

    // Check if new password is different from old password
    if (value == _oldPasswordController.text) {
      return 'New password must be different from current password';
    }

    return null;
  }

  /// Handle password change
  void _handleChangePassword() {
    if (_formKey.currentState?.validate() ?? false) {
      // Get current user's accId from the auth state
      final authBloc = context.read<AuthBloc>();
      final currentState = authBloc.state;

      if (currentState is AuthAuthenticated) {
        authBloc.add(
          AuthChangePasswordRequested(
            accId: currentState.user.accId,
            oldPassword: _oldPasswordController.text,
            newPassword: _newPasswordController.text,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You must be logged in to change password'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
