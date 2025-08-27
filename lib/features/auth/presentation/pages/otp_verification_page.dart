import 'package:go_router/go_router.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/auth_colors.dart';
import '../../../../core/constants/auth_text_styles.dart';
import '../../../../core/constants/auth_constants.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

/// OTP verification page for confirming registration, login, or password reset
/// Provides a clean interface for entering 6-digit verification codes
class OtpVerificationPage extends StatefulWidget {
  final String accId;
  final String purpose; // 'registration', 'login', 'password_reset'
  final String message;
  final int? expiryMinutes;

  const OtpVerificationPage({
    super.key,
    required this.accId,
    required this.purpose,
    required this.message,
    this.expiryMinutes,
  });

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Timer? _timer;
  int _secondsRemaining = 600; // 10 minutes default
  bool _canResend = false;
  String _otpError = '';
  bool _isVerifying = false; // State management to prevent double submission
  bool _hasAutoVerified =
      false; // Track if auto-verification has been triggered
  bool _isResending = false; // NEW: Track resend OTP state

  @override
  void initState() {
    super.initState();
    _secondsRemaining =
        (widget.expiryMinutes ?? AuthConstants.otpExpiryMinutes) * 60;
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

  /// Get appropriate title based on purpose
  String get _title {
    switch (widget.purpose) {
      case 'registration':
        return 'Verify Your Email';
      case 'login':
        return 'Verify Login';
      case 'password_reset':
        return 'Reset Password';
      default:
        return 'Verify Code';
    }
  }

  /// Get appropriate subtitle based on purpose
  String get _subtitle {
    switch (widget.purpose) {
      case 'registration':
        return 'We\'ve sent a verification code to your email address. Please enter it below to activate your account.';
      case 'login':
        return 'For your security, we\'ve sent a verification code to your email. Please enter it to complete your login.';
      case 'password_reset':
        return 'We\'ve sent a password reset code to your email. Enter it below to proceed with resetting your password.';
      default:
        return 'Please enter the verification code sent to your email.';
    }
  }

  /// Show error message in snackbar
  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () =>
                ScaffoldMessenger.of(context).hideCurrentSnackBar(),
          ),
        ),
      );
    }
  }

  /// Show success message in snackbar
  void _showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.authBackgroundWhite,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            setState(() {
              _otpError = state.message;
              _isVerifying = false;
              _isResending = false; // NEW: Reset resending state on error
              _hasAutoVerified = false; // Reset auto-verification flag on error
            });

            // Show important errors in snackbar
            _showErrorSnackBar(state.message);
          } else if (state is AuthSuccess) {
            setState(() {
              _isVerifying = false;
              _isResending = false; // NEW: Reset resending state on success
            });

            // Show success message for resend OTP
            _showSuccessSnackBar(state.message);

            // Reset timer for new OTP
            setState(() {
              _secondsRemaining =
                  (widget.expiryMinutes ?? AuthConstants.otpExpiryMinutes) * 60;
              _canResend = false;
              _otpError = '';
              _hasAutoVerified = false; // Reset auto-verification flag
            });
            _startTimer();
          } else if (state is AuthAuthenticated) {
            setState(() {
              _isVerifying = false;
              _isResending = false; // NEW: Reset resending state
            });

            // Show success message
            _showSuccessSnackBar(
                'Verification successful! Redirecting to home...');

            // Navigate to home page on successful verification with delay for better UX
            Future.delayed(const Duration(milliseconds: 1500), () {
              if (mounted) {
                context.go('/home');
              }
            });
          } else if (state is AuthOtpRequired &&
              state.purpose == 'password_reset') {
            setState(() {
              _isVerifying = false;
              _isResending = false; // NEW: Reset resending state
            });

            // For password reset, show success and navigate to set new password
            _showSuccessSnackBar(
                'OTP verified! You can now set a new password.');
            // TODO: Navigate to password reset confirmation page
          } else if (state is AuthPasswordResetOtpVerified) {
            setState(() {
              _isVerifying = false;
              _isResending = false; // NEW: Reset resending state
            });

            _showSuccessSnackBar(state.message);
            // TODO: Navigate to password reset confirmation page
          } else if (state is AuthLoading) {
            // NEW: Track if we're in a resend operation
            // We can determine this by checking if we're not verifying but the state is loading
            if (!_isVerifying) {
              setState(() {
                _isResending = true;
              });
            }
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
                      onPressed: (_isVerifying || _isResending)
                          ? null
                          : () => context.pop(),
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
                    _title,
                    style: AuthTextStyles.otpTitle.copyWith(
                      color: AuthColors.authTextPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  // Subtitle/Instructions
                  Text(
                    _subtitle,
                    style: AuthTextStyles.otpSubtitle.copyWith(
                      color: AuthColors.authTextSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 48),

                  // OTP Input Field
                  _buildOtpInput(),

                  const SizedBox(height: 24),

                  // Timer and resend section
                  _buildTimerSection(),

                  const SizedBox(height: 48),

                  // Verify button
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      final isLoading = state is AuthLoading || _isVerifying;
                      return CustomButton.primary(
                        text: _isVerifying ? 'Verifying...' : 'Verify Code',
                        onPressed: (_isVerifying || _isResending)
                            ? null
                            : _handleVerifyOtp,
                        isLoading: isLoading &&
                            _isVerifying, // Only show loading for verification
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

                  // NEW: Loading indicator when resending
                  if (_isResending) ...[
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
                          'Sending new verification code...',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const Spacer(),

                  // Help text
                  _buildHelpSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build OTP input field with 6 digits
  Widget _buildOtpInput() {
    return Column(
      children: [
        // Single text field that accepts 6 digits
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
          enabled: !_isVerifying &&
              !_isResending, // NEW: Disable input when verifying or resending
          decoration: InputDecoration(
            hintText: '000000',
            hintStyle: AuthTextStyles.otpDigitText.copyWith(
              color: AuthColors.authTextHint,
              letterSpacing: 8.0,
            ),
            counterText: '',
            filled: true,
            fillColor: (_isVerifying || _isResending)
                ? Colors.grey[100]
                : AuthColors.otpBoxBackground,
            border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(AuthConstants.otpBoxBorderRadius),
              borderSide: BorderSide(
                color: _otpError.isNotEmpty
                    ? AuthColors.otpBoxError
                    : AuthColors.otpBoxBorder,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(AuthConstants.otpBoxBorderRadius),
              borderSide: BorderSide(
                color: _otpError.isNotEmpty
                    ? AuthColors.otpBoxError
                    : AuthColors.otpBoxBorder,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(AuthConstants.otpBoxBorderRadius),
              borderSide: BorderSide(
                color: _otpError.isNotEmpty
                    ? AuthColors.otpBoxError
                    : AuthColors.otpBoxFocused,
                width: 2.0,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(AuthConstants.otpBoxBorderRadius),
              borderSide: const BorderSide(
                color: AuthColors.otpBoxError,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(AuthConstants.otpBoxBorderRadius),
              borderSide: const BorderSide(
                color: AuthColors.otpBoxError,
                width: 2.0,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 20,
              horizontal: 16,
            ),
          ),
          onChanged: (value) {
            setState(() {
              _otpError = '';
            });

            // Auto-verify when 6 digits are entered (only once and when not already verifying or resending)
            if (value.length == AuthConstants.otpCodeLength &&
                !_hasAutoVerified &&
                !_isVerifying &&
                !_isResending) {
              // NEW: Also check resending state
              _hasAutoVerified =
                  true; // Set flag to prevent multiple auto-verifications
              _handleVerifyOtp();
            }
          },
          validator: _validateOtp,
        ),

        // Error message
        if (_otpError.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            _otpError,
            style: AuthTextStyles.authErrorMessage,
            textAlign: TextAlign.center,
          ),
        ],
      ],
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

        // NEW: Enhanced Resend button with improved state management
        BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            // Check if resend button should be enabled
            final canResendNow = _canResend && !_isVerifying && !_isResending;

            return TextButton(
              onPressed: canResendNow ? _handleResendOtp : null,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // NEW: Show loading indicator when resending
                  if (_isResending) ...[
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 1.5),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    _isResending ? 'Sending...' : 'Resend Code',
                    style: AuthTextStyles.authLinkPrimary.copyWith(
                      color: canResendNow
                          ? AuthColors.authPrimary
                          : AuthColors.authTextSecondary,
                    ),
                  ),
                ],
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
          onPressed:
              (_isVerifying || _isResending) ? null : _handleContactSupport,
          child: Text(
            'Contact Support',
            style: AuthTextStyles.authLinkPrimary.copyWith(
              color: (_isVerifying || _isResending)
                  ? AuthColors.authTextSecondary
                  : null,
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

  /// Handle OTP verification
  void _handleVerifyOtp() {
    if (_isVerifying || _isResending)
      return; // NEW: Prevent submission during resend

    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isVerifying = true;
        _otpError = '';
      });

      // Add delay to show loading state
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          context.read<AuthBloc>().add(
                AuthOtpVerificationRequested(
                  accId: widget.accId,
                  otpCode: _otpController.text.trim(),
                ),
              );
        }
      });
    }
  }

  /// NEW: Enhanced resend OTP handler
  void _handleResendOtp() {
    if (_isVerifying || _isResending)
      return; // Prevent multiple resend requests

    setState(() {
      _hasAutoVerified = false; // Reset auto-verification flag when resending
      _isResending = true; // Set resending state immediately for UI feedback
    });

    // Clear any existing OTP input
    _otpController.clear();
    setState(() {
      _otpError = '';
    });

    context.read<AuthBloc>().add(
          AuthOtpResendRequested(
            accId: widget.accId,
          ),
        );
  }

  /// Handle contact support
  void _handleContactSupport() {
    if (_isVerifying || _isResending) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Text(
          'For assistance, please contact our support team:\n\n'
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
