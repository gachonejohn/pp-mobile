import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/features/auth/presentation/pages/PasswordResetConfirmPage.dart';
import '../../../../core/constants/auth_colors.dart';
import '../../../../core/constants/auth_text_styles.dart';
import '../../../../core/constants/auth_constants.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/custom_button.dart';

/// Password reset OTP verification page
/// Handles OTP verification specifically for password reset
/// Matches API: /acc/api/auth/password-reset/verify-otp/
class PasswordResetOtpPage extends StatefulWidget {
  final String accId;
  final String email;
  final int otpExpiryMinutes;

  const PasswordResetOtpPage({
    super.key,
    required this.accId,
    required this.email,
    required this.otpExpiryMinutes,
  });

  @override
  State<PasswordResetOtpPage> createState() => _PasswordResetOtpPageState();
}

class _PasswordResetOtpPageState extends State<PasswordResetOtpPage> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Timer? _timer;
  int _secondsRemaining = 600; // Default 10 minutes
  bool _canResend = false;
  bool _isVerifying = false;
  bool _hasAutoVerified = false;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.otpExpiryMinutes * 60;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  /// Start countdown timer for OTP expiry
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
          } else {
            _canResend = true;
            timer.cancel();
          }
        });
      }
    });
  }

  /// Format remaining time as MM:SS
  String get _formattedTime {
    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.authBackgroundWhite,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            setState(() {
              _isVerifying = false;
              _hasAutoVerified = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AuthColors.authErrorColor,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state is AuthSuccess) {
            setState(() {
              _isVerifying = false;
            });

            // Show success message for resend OTP
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );

            // Reset timer for new OTP
            setState(() {
              _secondsRemaining = widget.otpExpiryMinutes * 60;
              _canResend = false;
              _hasAutoVerified = false;
            });
            _startTimer();
          } else if (state is AuthPasswordResetOtpVerified) {
            setState(() {
              _isVerifying = false;
            });

            // Navigate to password reset confirmation page using GoRouter
            context.go('/password-reset-confirm?accId=${widget.accId}');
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
                      onPressed: _isVerifying ? null : () => context.pop(),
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
                    'Verify Reset Code',
                    style: AuthTextStyles.otpTitle.copyWith(
                      color: AuthColors.authTextPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  // Subtitle with email
                  Text(
                    'We\'ve sent a verification code to ${widget.email}. Enter the code below to proceed.',
                    style: AuthTextStyles.otpSubtitle.copyWith(
                      color: AuthColors.authTextSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 48),

                  // OTP Input Field
                  TextFormField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: AuthTextStyles.otpDigitText.copyWith(
                      letterSpacing: 8.0,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLength: AuthConstants.otpCodeLength,
                    autofocus: true,
                    enabled: !_isVerifying,
                    decoration: InputDecoration(
                      hintText: '000000',
                      hintStyle: AuthTextStyles.otpDigitText.copyWith(
                        color: AuthColors.authTextHint,
                        letterSpacing: 8.0,
                      ),
                      counterText: '',
                      filled: true,
                      fillColor: _isVerifying
                          ? Colors.grey[100]
                          : AuthColors.otpBoxBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            AuthConstants.otpBoxBorderRadius),
                        borderSide: const BorderSide(
                          color: AuthColors.otpBoxBorder,
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            AuthConstants.otpBoxBorderRadius),
                        borderSide: const BorderSide(
                          color: AuthColors.otpBoxBorder,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            AuthConstants.otpBoxBorderRadius),
                        borderSide: const BorderSide(
                          color: AuthColors.otpBoxFocused,
                          width: 2.0,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 16,
                      ),
                    ),
                    onChanged: (value) {
                      // Auto-verify when 6 digits are entered
                      if (value.length == AuthConstants.otpCodeLength &&
                          !_hasAutoVerified &&
                          !_isVerifying) {
                        _hasAutoVerified = true;
                        _handleVerifyOtp();
                      }
                    },
                    validator: _validateOtp,
                  ),

                  const SizedBox(height: 24),

                  // Timer and resend section
                  _buildTimerSection(),

                  const SizedBox(height: 32),

                  // Verify button
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      return CustomButton.primary(
                        text: _isVerifying ? 'Verifying...' : 'Verify Code',
                        onPressed: _isVerifying ? null : _handleVerifyOtp,
                        isLoading: state is AuthLoading || _isVerifying,
                      );
                    },
                  ),

                  // Loading indicator when verifying
                  if (_isVerifying) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Please wait while we verify your code...',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const Spacer(),

                  // Help section
                  _buildHelpSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build timer and resend section
  Widget _buildTimerSection() {
    return Column(
      children: [
        if (!_canResend) ...[
          Text(
            'Code expires in $_formattedTime',
            style: AuthTextStyles.otpTimer.copyWith(
              color: AuthColors.authTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ] else ...[
          Text(
            'Didn\'t receive the code?',
            style: AuthTextStyles.otpTimer.copyWith(
              color: AuthColors.authTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],

        const SizedBox(height: 8),

        // Resend button
        BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            return TextButton(
              onPressed: (_canResend && !isLoading && !_isVerifying)
                  ? _handleResendOtp
                  : null,
              child: Text(
                isLoading ? 'Sending...' : 'Resend Code',
                style: AuthTextStyles.authLinkPrimary.copyWith(
                  color: (_canResend && !isLoading && !_isVerifying)
                      ? AuthColors.authPrimary
                      : AuthColors.authTextSecondary,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  /// Build help section at bottom
  Widget _buildHelpSection() {
    return Column(
      children: [
        Text(
          'Having trouble?',
          style: AuthTextStyles.authHelperText.copyWith(
            color: AuthColors.authTextSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _isVerifying ? null : _handleContactSupport,
          child: Text(
            'Contact Support',
            style: AuthTextStyles.authLinkPrimary.copyWith(
              color: _isVerifying ? AuthColors.authTextSecondary : null,
            ),
          ),
        ),
      ],
    );
  }

  /// Validate OTP input
  String? _validateOtp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the verification code';
    }

    if (value.length != AuthConstants.otpCodeLength) {
      return 'Verification code must be ${AuthConstants.otpCodeLength} digits';
    }

    // Use auth constants OTP pattern for validation
    if (!RegExp(AuthConstants.authOtpPattern).hasMatch(value)) {
      return 'Verification code must contain only numbers';
    }

    return null;
  }

  /// Handle OTP verification for password reset
  void _handleVerifyOtp() {
    if (_isVerifying) return; // Prevent double submission

    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isVerifying = true;
      });

      // Dispatch password reset OTP verification event
      context.read<AuthBloc>().add(
            AuthPasswordResetOtpVerificationRequested(
              accId: widget.accId,
              otpCode: _otpController.text.trim(),
            ),
          );
    }
  }

  /// Handle resend OTP for password reset
  void _handleResendOtp() {
    if (_isVerifying) return;

    setState(() {
      _hasAutoVerified = false; // Reset auto-verification flag when resending
    });

    // Dispatch password reset OTP resend event
    context.read<AuthBloc>().add(
          AuthPasswordResetOtpResendRequested(
            accId: widget.accId,
          ),
        );
  }

  /// Handle contact support
  void _handleContactSupport() {
    if (_isVerifying) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Text(
          'For assistance with password reset, please contact our support team:\n\n'
          'Email: support@petropal.com\n'
          'Phone: +254 700 000 000\n\n'
          'We\'re here to help!',
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
