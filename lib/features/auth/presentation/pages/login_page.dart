import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/core/constants/auth_colors.dart';
import 'package:petropal/core/constants/auth_constants.dart';
import 'package:petropal/core/constants/auth_text_styles.dart';

import '../bloc/auth_bloc.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'package:go_router/go_router.dart'; 

/// Login page allowing users to sign in with email/phone and password
/// Uses BlocConsumer for more reliable state handling
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _rememberMe = false;
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  /// Handle login success with OTP requirement
  void _handleLoginSuccessWithOtp(String accId, String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Login Successful'),
          content: Text(
            message.isNotEmpty
                ? message
                : 'Credentials verified. OTP sent to your registered email.',
            style: const TextStyle(fontSize: 16),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('CONTINUE'),
              onPressed: () {
                context.pop();
                context.push('/otp-verification', extra: {
                  'accId': accId,
                  'purpose': 'login',
                  'message': message.isNotEmpty
                      ? message
                      : 'Please enter the verification code sent to your email.',
                  'expiryMinutes': AuthConstants.otpExpiryMinutes,
                });
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AuthColors.authPrimaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopSection(),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AuthColors.authBackgroundWhite,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: _buildFormSection(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(
              Icons.arrow_back,
              color: AuthColors.authTextOnPrimary,
              size: 24,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(height: 32),
          const Text(
            'Sign in to your\nAccount',
            style: AuthTextStyles.authPageTitle,
          ),
          const SizedBox(height: 8),
          Text(
            'Enter your email and password to log in',
            style: AuthTextStyles.authPageSubtitle.copyWith(
              color: AuthColors.authTextOnPrimary.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: _handleGoogleSignIn,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Colors.grey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Continue with Google',
                  style: TextStyle(color: Colors.black87),
                ),
              ),
            ),

            const SizedBox(height: 24),

            _buildOrDivider(),

            const SizedBox(height: 24),

            CustomTextField(
              hintText: 'Enter your phone number or email address',
              controller: _usernameController,
              focusNode: _usernameFocusNode,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _passwordFocusNode.requestFocus(),
              validator: _validateUsername,
            ),

            const SizedBox(height: 16),

            // Password field with working visibility toggle and matching height
            CustomTextField(
              hintText: 'Password',
              controller: _passwordController,
              focusNode: _passwordFocusNode,
              keyboardType: TextInputType.visiblePassword,
              obscureText: !_isPasswordVisible,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _handleLogin(),
              validator: _validatePassword,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
                icon: Icon(
                  _isPasswordVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AuthColors.authIconSecondary,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Transform.scale(
                  scale: 0.8,
                  child: Checkbox(
                    value: _rememberMe,
                    onChanged: (value) {
                      setState(() {
                        _rememberMe = value ?? false;
                      });
                    },
                    activeColor: AuthColors.authPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Text(
                  'Remember me',
                  style: AuthTextStyles.authHelperText.copyWith(
                    color: AuthColors.authTextSecondary,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _handleForgotPassword,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Forgot Password ?',
                    style: AuthTextStyles.authLinkPrimary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            BlocConsumer<AuthBloc, AuthState>(
              listenWhen: (previous, current) => previous != current,
              buildWhen: (previous, current) => previous != current,
              listener: (context, state) {
                if (state is AuthError) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: AuthColors.authErrorColor,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        action: SnackBarAction(
                          label: 'OK',
                          textColor: Colors.white,
                          onPressed: () => ScaffoldMessenger.of(context)
                              .hideCurrentSnackBar(),
                        ),
                      ),
                    );
                  }
                } else if (state is AuthOtpRequired) {
                  if (state.accId.isNotEmpty) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        _handleLoginSuccessWithOtp(state.accId, state.message);
                      }
                    });
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Error: Missing account ID. Please try again.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                } else if (state is AuthAuthenticated) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Login successful!'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 1),
                      ),
                    );
                    Future.delayed(const Duration(seconds: 1), () {
                      if (mounted) {
                        context.go('/home');
                      }
                    });
                  }
                }
              },
              builder: (context, state) {
                final isLoading = state is AuthLoading;
                return CustomButton.primary(
                  text: isLoading ? 'Signing in...' : 'Log In',
                  textColor: Colors.white, // <-- Only this for white text!
                  onPressed: isLoading ? null : _handleLogin,
                  isLoading: isLoading,
                );
              },
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Don't have an account? ",
                  style: AuthTextStyles.authHelperText.copyWith(
                    color: AuthColors.authTextSecondary,
                  ),
                ),
                TextButton(
                  onPressed: _navigateToSignUp,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Sign Up',
                    style: AuthTextStyles.authLinkPrimary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildOrDivider() {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: AuthColors.authBorderLight,
            thickness: 1,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Or login with',
            style: AuthTextStyles.authDividerText.copyWith(
              color: AuthColors.authTextSecondary,
            ),
          ),
        ),
        const Expanded(
          child: Divider(
            color: AuthColors.authBorderLight,
            thickness: 1,
          ),
        ),
      ],
    );
  }

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email or phone number';
    }
    if (value.contains('@')) {
      if (!RegExp(AuthConstants.authEmailPattern).hasMatch(value)) {
        return 'Please enter a valid email address';
      }
    } else {
      if (!RegExp(AuthConstants.authPhonePattern)
          .hasMatch(value.replaceAll(RegExp(r'\s+'), ''))) {
        return 'Please enter a valid phone number';
      }
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < AuthConstants.authMinPasswordLength) {
      return 'Password must be at least ${AuthConstants.authMinPasswordLength} characters';
    }
    return null;
  }

  void _handleLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      final authBloc = context.read<AuthBloc>();
      final loginEvent = AuthLoginRequested(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
      authBloc.add(loginEvent);
    }
  }

  void _handleGoogleSignIn() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Google sign-in not implemented yet'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleForgotPassword() {
    context.push('/password-reset');
  }

  void _navigateToSignUp() {
    context.push('/register');
  }
}
