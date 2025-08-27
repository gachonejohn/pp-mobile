// lib/core/services/auth_service.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';

/// Authentication service to handle auth-related operations across the app
class AuthService {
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

  /// Navigate to login with optional callback
  static void navigateToLogin(BuildContext context, {VoidCallback? onLoginSuccess}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
    ).then((result) {
      // If login was successful and callback provided, execute it
      if (result == true && onLoginSuccess != null) {
        onLoginSuccess();
      }
    });
  }

  /// Show login required dialog
  static void showLoginRequiredDialog(
    BuildContext context, {
    String title = 'Login Required',
    String message = 'You need to log in to access this feature. Would you like to log in now?',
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
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('Login'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                navigateToLogin(context, onLoginSuccess: onLoginSuccess);
              },
            ),
          ],
        );
      },
    );
  }

  /// Logout user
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
                  Navigator.of(dialogContext).pop();
                },
              ),
              TextButton(
                child: const Text('Logout'),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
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
        message: loginMessage ?? 'You need to log in to access this feature. Would you like to log in now?',
        onLoginSuccess: onAuthenticated,
      );
    }
  }

  /// Get user display name or fallback
  static String getUserDisplayName(BuildContext context, {String fallback = 'User'}) {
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