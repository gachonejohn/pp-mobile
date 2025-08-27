import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/auth/presentation/pages/PasswordResetOtpPage.dart';
import '../../../../core/constants/auth_colors.dart';
import '../../../../core/constants/auth_text_styles.dart';
import '../../../../core/constants/auth_constants.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

/// Password reset request page
/// Allows users to request password reset by entering email
/// Matches API: /acc/api/auth/password-reset/request/
class PasswordResetPage extends StatefulWidget {
  const PasswordResetPage({super.key});

  @override
  State<PasswordResetPage> createState() => _PasswordResetPageState();
}

class _PasswordResetPageState extends State<PasswordResetPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _emailFocusNode = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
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
          } else if (state is AuthPasswordResetOtpSent) {
            // Navigate to password reset OTP verification using GoRouter
            context.push(
                '/password-reset-otp?accId=${state.accId}&email=${Uri.encodeComponent(_emailController.text.trim())}&otpExpiryMinutes=${state.otpExpiryMinutes}');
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
                    'Reset Password',
                    style: AuthTextStyles.otpTitle.copyWith(
                      color: AuthColors.authTextPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  // Subtitle/Instructions
                  Text(
                    'Enter your email address and we\'ll send you a verification code to reset your password.',
                    style: AuthTextStyles.otpSubtitle.copyWith(
                      color: AuthColors.authTextSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 48),

                  // Email input field
                  CustomTextField(
                    hintText: 'Enter your email address',
                    controller: _emailController,
                    focusNode: _emailFocusNode,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    autofocus: true,
                    prefixIcon: const Icon(Icons.email_outlined),
                    onSubmitted: (_) => _handleRequestReset(),
                    validator: _validateEmail,
                  ),

                  const SizedBox(height: 32),

                  // Send reset code button
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      return CustomButton.primary(
                        text: 'Send Reset Code',
                        onPressed: _handleRequestReset,
                        isLoading: state is AuthLoading,
                      );
                    },
                  ),

                  const Spacer(),

                  // Back to login link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Remember your password? ',
                        style: AuthTextStyles.authHelperText.copyWith(
                          color: AuthColors.authTextSecondary,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.pop(),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Back to Login',
                          style: AuthTextStyles.authLinkPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Validate email input
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }

    if (value.trim().length > AuthConstants.authMaxEmailLength) {
      return 'Email must be less than ${AuthConstants.authMaxEmailLength} characters';
    }

    // Use auth constants email pattern for validation
    if (!RegExp(AuthConstants.authEmailPattern).hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Handle password reset request
  void _handleRequestReset() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
            AuthPasswordResetRequested(
              email: _emailController.text.trim(),
            ),
          );
    }
  }
}
