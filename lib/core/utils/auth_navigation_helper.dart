import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:petropal/features/auth/presentation/pages/login_page.dart';

/// Comprehensive navigation and authentication helper
class AuthNavigationHelper {
  /// Check if user is currently authenticated
  static bool isAuthenticated(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    return authState is AuthAuthenticated;
  }

  /// Get current authenticated user
  static AuthAuthenticated? getCurrentUser(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      return authState;
    }
    return null;
  }

  /// Navigate to OTP verification page
  static void navigateToOtpVerification(
    BuildContext context, {
    required String accId,
    required String purpose,
    required String message,
    int? expiryMinutes,
  }) {
    context.go('/otp-verification', extra: {
      'accId': accId,
      'purpose': purpose,
      'message': message,
      'expiryMinutes': expiryMinutes,
    });
  }

  /// Navigate to home page after successful authentication
  static void navigateToHome(BuildContext context) {
    context.go('/home');
  }

  /// Navigate to login page
  static void navigateToLogin(BuildContext context,
      {VoidCallback? onLoginSuccess}) {
    context.push('/login').then((result) {
      // If login was successful and callback provided, execute it
      if (result == true && onLoginSuccess != null) {
        onLoginSuccess();
      }
    });
  }

  /// Navigate to login and clear stack
  static void navigateToLoginAndClearStack(BuildContext context) {
    context.go('/login');
  }

  /// Show login required dialog
  static void showLoginRequiredDialog(
    BuildContext context, {
    String title = 'Login Required',
    String message =
        'You need to log in to access this feature. Would you like to log in now?',
    VoidCallback? onLoginSuccess,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                context.pop();
              },
            ),
            TextButton(
              child: const Text('Login'),
              onPressed: () {
                context.pop();
                navigateToLogin(context, onLoginSuccess: onLoginSuccess);
              },
            ),
          ],
        );
      },
    );
  }

  /// Logout user with confirmation
  static void logout(BuildContext context, {bool showConfirmation = true}) {
    if (showConfirmation) {
      showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('Logout'),
            content: const Text('Are you sure you want to logout?'),
            actions: [
              TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  context.pop();
                },
              ),
              TextButton(
                child: const Text('Logout'),
                onPressed: () {
                  context.pop();
                  _performLogout(context);
                },
              ),
            ],
          );
        },
      );
    } else {
      _performLogout(context);
    }
  }

  /// Perform the actual logout
  static void _performLogout(BuildContext context) {
    context.read<AuthBloc>().add(const AuthLogoutRequested());

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Logged out successfully'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  /// Check authentication and execute callback or show login dialog
  static void requireAuth(
    BuildContext context, {
    required VoidCallback onAuthenticated,
    String? loginMessage,
  }) {
    if (isAuthenticated(context)) {
      onAuthenticated();
    } else {
      showLoginRequiredDialog(
        context,
        message: loginMessage ??
            'You need to log in to access this feature. Would you like to log in now?',
        onLoginSuccess: onAuthenticated,
      );
    }
  }

  /// Handle auth state changes for automatic navigation
  static void handleAuthStateNavigation(
    BuildContext context,
    AuthState state,
  ) {
    if (state is AuthOtpRequired) {
      navigateToOtpVerification(
        context,
        accId: state.accId,
        purpose: state.purpose,
        message: state.message,
        expiryMinutes: state.expiryMinutes,
      );
    } else if (state is AuthAuthenticated) {
      navigateToHome(context);
    } else if (state is AuthUnauthenticated) {
      navigateToLoginAndClearStack(context);
    }
  }

  /// Show error dialog for critical errors
  static void showErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onRetry,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          if (onRetry != null)
            TextButton(
              onPressed: () {
                context.pop();
                onRetry();
              },
              child: const Text('Retry'),
            ),
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Get user display name or fallback
  static String getUserDisplayName(BuildContext context,
      {String fallback = 'User'}) {
    final user = getCurrentUser(context);
    if (user != null) {
      final fullName = user.user.fullName;
      return (fullName != null && fullName.isNotEmpty) ? fullName : fallback;
    }
    return fallback;
  }

  /// Get user email or fallback
  static String getUserEmail(BuildContext context, {String fallback = ''}) {
    final user = getCurrentUser(context);
    if (user != null) {
      return user.user.email;
    }
    return fallback;
  }

  /// Listen to auth state changes
  static Widget buildAuthListener({
    required Widget child,
    VoidCallback? onAuthenticated,
    VoidCallback? onUnauthenticated,
  }) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated && onAuthenticated != null) {
          onAuthenticated();
        } else if (state is AuthUnauthenticated && onUnauthenticated != null) {
          onUnauthenticated();
        }
      },
      child: child,
    );
  }
}

/// Extension on BuildContext for easier navigation and auth operations
extension AuthNavigationExtension on BuildContext {
  /// Check if user is authenticated
  bool get isAuthenticated => AuthNavigationHelper.isAuthenticated(this);

  /// Get current user
  AuthAuthenticated? get currentUser =>
      AuthNavigationHelper.getCurrentUser(this);

  /// Navigate to OTP verification
  void goToOtpVerification({
    required String accId,
    required String purpose,
    required String message,
    int? expiryMinutes,
  }) {
    AuthNavigationHelper.navigateToOtpVerification(
      this,
      accId: accId,
      purpose: purpose,
      message: message,
      expiryMinutes: expiryMinutes,
    );
  }

  /// Navigate to home
  void goToHome() {
    AuthNavigationHelper.navigateToHome(this);
  }

  /// Navigate to login
  void goToLogin({VoidCallback? onLoginSuccess}) {
    AuthNavigationHelper.navigateToLogin(this, onLoginSuccess: onLoginSuccess);
  }

  /// Show login required dialog
  void showLoginRequired({
    String? title,
    String? message,
    VoidCallback? onLoginSuccess,
  }) {
    AuthNavigationHelper.showLoginRequiredDialog(
      this,
      title: title ?? 'Login Required',
      message: message ??
          'You need to log in to access this feature. Would you like to log in now?',
      onLoginSuccess: onLoginSuccess,
    );
  }

  /// Logout user
  void logout({bool showConfirmation = true}) {
    AuthNavigationHelper.logout(this, showConfirmation: showConfirmation);
  }

  /// Require authentication for an action
  void requireAuth({
    required VoidCallback onAuthenticated,
    String? loginMessage,
  }) {
    AuthNavigationHelper.requireAuth(
      this,
      onAuthenticated: onAuthenticated,
      loginMessage: loginMessage,
    );
  }

  /// Show auth error dialog
  void showAuthError({
    required String title,
    required String message,
    VoidCallback? onRetry,
  }) {
    AuthNavigationHelper.showErrorDialog(
      this,
      title: title,
      message: message,
      onRetry: onRetry,
    );
  }

  /// Get user display name
  String getUserDisplayName({String fallback = 'User'}) {
    return AuthNavigationHelper.getUserDisplayName(this, fallback: fallback);
  }

  /// Get user email
  String getUserEmail({String fallback = ''}) {
    return AuthNavigationHelper.getUserEmail(this, fallback: fallback);
  }
}
