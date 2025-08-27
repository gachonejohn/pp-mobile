import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/core/utils/auth_navigation_helper.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_bloc.dart';
import 'package:petropal/features/messages/presentation/pages/MessengerPage.dart';
import 'package:petropal/features/profile/presentation/pages/PersonalProfilePage.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../notifications/presentation/pages/notification_page.dart';
import '../../../auth/presentation/pages/ChangePasswordPage.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  bool _isAuthenticated(BuildContext context) {
    return AuthNavigationHelper.isAuthenticated(context);
  }

  void _showLoginRequiredDialog(BuildContext context) {
    AuthNavigationHelper.showLoginRequiredDialog(context);
  }

  void _navigateToPage(BuildContext context, int index) {
    if (currentIndex == index) return;

    bool requiresAuth = false;

    switch (index) {
      case 0: // Home
        onTap(index);
        context.go('/');
        return;
      case 1: // Discover
        requiresAuth = true;
        context.go('/discover');
        return;
      case 2: // My Posts
        requiresAuth = true;
        if (_isAuthenticated(context)) {
          context.go('/myposts');
        } else {
          _showLoginRequiredDialog(context);
        }
        return;
      case 3: // Feed
        requiresAuth = true;
        context.go('/feed');
        return;
      case 4: // Account/Profile
        requiresAuth = true;
        if (_isAuthenticated(context)) {
          _showAccountOptions(context);
        } else {
          _showLoginRequiredDialog(context);
        }
        return;
      default:
        return;
    }
  }

  void _showAccountOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Account',
              style: AppTextStyles.h5,
            ),
            const SizedBox(height: 20),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildAccountOption(
                      context,
                      Icons.person_outline,
                      'My Profile',
                      () {
                        Navigator.pop(context);
                        context.push('/profile');
                      },
                    ),
                    _buildAccountOption(
                      context,
                      Icons.business_outlined,
                      'Business Settings',
                      () {
                        Navigator.pop(context);
                        // Add GoRouter navigation if needed
                      },
                    ),
                    _buildAccountOption(
                      context,
                      Icons.message_outlined,
                      'Messages',
                      () {
                        Navigator.pop(context);
                        context.push('/messages');
                      },
                    ),
                    _buildAccountOption(
                      context,
                      Icons.notifications_outlined,
                      'Notifications',
                      () {
                        Navigator.pop(context);
                        context.push('/notifications');
                      },
                    ),
                    _buildAccountOption(
                      context,
                      Icons.lock_outline,
                      'Change Password',
                      () {
                        Navigator.pop(context);
                        context.push('/change-password');
                      },
                    ),
                    _buildAccountOption(
                      context,
                      Icons.settings_outlined,
                      'Settings',
                      () {
                        Navigator.pop(context);
                        // Add GoRouter navigation if needed
                      },
                    ),
                    _buildAccountOption(
                      context,
                      Icons.help_outline,
                      'Help & Support',
                      () {
                        Navigator.pop(context);
                        // Add GoRouter navigation if needed
                      },
                    ),
                    _buildAccountOption(
                      context,
                      Icons.logout,
                      'Logout',
                      () {
                        Navigator.pop(context);
                        _showLogoutConfirmation(context);
                      },
                    ),
                    const SizedBox(height: 10),
                    SizedBox(height: MediaQuery.of(context).viewPadding.bottom),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    final authBloc = context.read<AuthBloc>();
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
                authBloc.add(const AuthLogoutRequested());
                onTap(0);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildAccountOption(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        color: AppColors.iconPrimary,
        size: 24,
      ),
      title: Text(
        title,
        style: AppTextStyles.h6,
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: AppColors.iconSecondary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'svgActive':
            '''<svg xmlns="http://www.w3.org/2000/svg" width="28" height="29" viewBox="0 0 28 29" fill="none">
        <path d="M23.38 8.3287L16.66 3.62704C14.8283 2.3437 12.0167 2.41371 10.255 3.77871L4.40999 8.34037C3.24332 9.25037 2.32166 11.117 2.32166 12.587V20.637C2.32166 23.612 4.73665 26.0387 7.71166 26.0387H20.2883C23.2633 26.0387 25.6783 23.6237 25.6783 20.6487V12.7387C25.6783 11.1637 24.6633 9.22704 23.38 8.3287ZM14.875 21.372C14.875 21.8504 14.4783 22.247 14 22.247C13.5217 22.247 13.125 21.8504 13.125 21.372V17.872C13.125 17.3937 13.5217 16.997 14 16.997C14.4783 16.997 14.875 17.3937 14.875 17.872V21.372Z" fill="#012F6B"/>
      </svg>''',
        'svgInactive':
            '''<svg xmlns="http://www.w3.org/2000/svg" width="28" height="29" viewBox="0 0 28 29" fill="none">
        <path d="M23.38 8.3287L16.66 3.62704C14.8283 2.3437 12.0167 2.41371 10.255 3.77871L4.40999 8.34037C3.24332 9.25037 2.32166 11.117 2.32166 12.587V20.637C2.32166 23.612 4.73665 26.0387 7.71166 26.0387H20.2883C23.2633 26.0387 25.6783 23.6237 25.6783 20.6487V12.7387C25.6783 11.1637 24.6633 9.22704 23.38 8.3287ZM14.875 21.372C14.875 21.8504 14.4783 22.247 14 22.247C13.5217 22.247 13.125 21.8504 13.125 21.372V17.872C13.125 17.3937 13.5217 16.997 14 16.997C14.4783 16.997 14.875 17.3937 14.875 17.872V21.372Z" fill="#979797"/>
      </svg>''',
        'label': 'Home',
      },
      {
        'svgActive':
            '''<svg xmlns="http://www.w3.org/2000/svg" width="29" height="29" viewBox="0 0 29 29" fill="none">
        <path d="M19.4467 9.42529L17.342 15.7381C17.2275 16.0818 17.0345 16.3941 16.7783 16.6503C16.5221 16.9064 16.2099 17.0994 15.8662 17.214L9.55334 19.3186L11.658 13.0058C11.7726 12.6621 11.9656 12.3498 12.2217 12.0937C12.4779 11.8375 12.7902 11.6445 13.1338 11.53L19.4467 9.42529Z" stroke="#012F6B" stroke-width="2.33333" stroke-linecap="round" stroke-linejoin="round"/>
        <path d="M14.5 26.0389C20.9433 26.0389 26.1667 20.8156 26.1667 14.3722C26.1667 7.92891 20.9433 2.70557 14.5 2.70557C8.05668 2.70557 2.83334 7.92891 2.83334 14.3722C2.83334 20.8156 8.05668 26.0389 14.5 26.0389Z" stroke="#012F6B" stroke-width="2.33333" stroke-linecap="round" stroke-linejoin="round"/>
      </svg>''',
        'svgInactive':
            '''<svg xmlns="http://www.w3.org/2000/svg" width="29" height="29" viewBox="0 0 29 29" fill="none">
        <path d="M19.4467 9.42529L17.342 15.7381C17.2275 16.0818 17.0345 16.3941 16.7783 16.6503C16.5221 16.9064 16.2099 17.0994 15.8662 17.214L9.55334 19.3186L11.658 13.0058C11.7726 12.6621 11.9656 12.3498 12.2217 12.0937C12.4779 11.8375 12.7902 11.6445 13.1338 11.53L19.4467 9.42529Z" stroke="#979797" stroke-width="2.33333" stroke-linecap="round" stroke-linejoin="round"/>
        <path d="M14.5 26.0389C20.9433 26.0389 26.1667 20.8156 26.1667 14.3722C26.1667 7.92891 20.9433 2.70557 14.5 2.70557C8.05668 2.70557 2.83334 7.92891 2.83334 14.3722C2.83334 20.8156 8.05668 26.0389 14.5 26.0389Z" stroke="#979797" stroke-width="2.33333" stroke-linecap="round" stroke-linejoin="round"/>
      </svg>''',
        'label': 'Discover',
      },
      {
        'svgActive':
            '''<svg xmlns="http://www.w3.org/2000/svg" width="28" height="29" viewBox="0 0 28 29" fill="none">
        <rect x="6" y="13" width="16" height="3" rx="1.5" fill="#012F6B"/>
        <rect x="13" y="6" width="3" height="16" rx="1.5" fill="#012F6B"/>
        <rect x="2" y="2" width="24" height="24" rx="12" stroke="#012F6B" stroke-width="2"/>
      </svg>''',
        'svgInactive':
            '''<svg xmlns="http://www.w3.org/2000/svg" width="28" height="29" viewBox="0 0 28 29" fill="none">
        <rect x="6" y="13" width="16" height="3" rx="1.5" fill="#979797"/>
        <rect x="13" y="6" width="3" height="16" rx="1.5" fill="#979797"/>
        <rect x="2" y="2" width="24" height="24" rx="12" stroke="#979797" stroke-width="2"/>
      </svg>''',
        'label': 'Posts',
      },
      {
        'svgActive':
            '''<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 28 28" fill="none">
        <rect x="6" y="8" width="16" height="3" rx="1.5" fill="#012F6B"/>
        <rect x="6" y="13" width="16" height="3" rx="1.5" fill="#012F6B"/>
        <rect x="6" y="18" width="16" height="3" rx="1.5" fill="#012F6B"/>
        <rect x="2" y="2" width="24" height="24" rx="12" stroke="#012F6B" stroke-width="2"/>
      </svg>''',
        'svgInactive':
            '''<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 28 28" fill="none">
        <rect x="6" y="8" width="16" height="3" rx="1.5" fill="#979797"/>
        <rect x="6" y="13" width="16" height="3" rx="1.5" fill="#979797"/>
        <rect x="6" y="18" width="16" height="3" rx="1.5" fill="#979797"/>
        <rect x="2" y="2" width="24" height="24" rx="12" stroke="#979797" stroke-width="2"/>
      </svg>''',
        'label': 'Feed',
      },
      {
        'svgActive':
            '''<svg xmlns="http://www.w3.org/2000/svg" width="29" height="29" viewBox="0 0 29 29" fill="none">
        <circle cx="14.5" cy="14.5" r="12.5" stroke="#012F6B" stroke-width="2"/>
        <circle cx="14.5" cy="12" r="4" stroke="#012F6B" stroke-width="2"/>
        <path d="M7.5 22C8.5 19.5 11.5 18 14.5 18C17.5 18 20.5 19.5 21.5 22" stroke="#012F6B" stroke-width="2"/>
      </svg>''',
        'svgInactive':
            '''<svg xmlns="http://www.w3.org/2000/svg" width="29" height="29" viewBox="0 0 29 29" fill="none">
        <circle cx="14.5" cy="14.5" r="12.5" stroke="#979797" stroke-width="2"/>
        <circle cx="14.5" cy="12" r="4" stroke="#979797" stroke-width="2"/>
        <path d="M7.5 22C8.5 19.5 11.5 18 14.5 18C17.5 18 20.5 19.5 21.5 22" stroke="#979797" stroke-width="2"/>
      </svg>''',
        'label': 'Account',
      },
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isActive = currentIndex == index;

              return GestureDetector(
                onTap: () => _navigateToPage(context, index),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        child: SvgPicture.string(
                          isActive
                              ? item['svgActive'] as String
                              : item['svgInactive'] as String,
                          width: 28,
                          height: 28,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['label'] as String,
                        style: AppTextStyles.navLabel.copyWith(
                          color: isActive
                              ? AppColors.primary500
                              : AppColors.iconSecondary,
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// Widget for navigating and managing posts section
