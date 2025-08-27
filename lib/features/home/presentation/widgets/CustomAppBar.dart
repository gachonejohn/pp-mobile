import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/core/utils/auth_navigation_helper.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/pages/login_page.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // PetroPal Logo
            Image.asset(
              'assets/images/PetroPal_logo.png',
              height: 32,
              fit: BoxFit.contain,
            ),
            
            // Right side - Auth-aware content
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is AuthAuthenticated) {
                  // Show notification and message icons for authenticated users
                  return Row(
                    children: [
                      // Notification icon
                      GestureDetector(
                        onTap: () {
                          // Navigate to notifications
                        },
                        child: Container(
                          width: 20,
                          height: 16,
                          child: SvgPicture.string(
                            '''<svg xmlns="http://www.w3.org/2000/svg" width="28" height="23" viewBox="0 0 28 23" fill="none">
                              <path d="M14.5833 1.5268C12.6389 1.35306 8.16667 1.94378 5.83333 5.69658C2.91667 10.3876 5.83333 20.2909 1.75 21.3333H14.5833" stroke="black" stroke-width="2.1" stroke-linejoin="round"/>
                              <path d="M13.4167 1.5268C15.3611 1.35306 19.8333 1.94378 22.1667 5.69658C25.0833 10.3876 22.1667 20.2909 26.25 21.3333H13.4167" stroke="black" stroke-width="2.1" stroke-linejoin="round"/>
                            </svg>''',
                            width: 20,
                            height: 16,
                          ),
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      // Chat icon
                      GestureDetector(
                        onTap: () {
                          // Navigate to messages
                        },
                        child: Container(
                          width: 22,
                          height: 22,
                          child: SvgPicture.string(
                            '''<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 28 28" fill="none">
                              <path d="M14.0114 2.21655C20.5562 2.21656 25.7926 7.32203 25.7926 13.5183C25.7924 19.713 20.5439 24.8191 13.9977 24.8191C12.91 24.8191 11.8765 24.6803 10.8815 24.4158C10.7327 24.3762 10.5777 24.3704 10.4274 24.3972L10.279 24.4343L6.58658 25.6687L6.77896 23.0388C6.80377 22.696 6.65944 22.3624 6.39224 22.1462C3.82621 20.0708 2.21657 16.9783 2.21646 13.5183C2.21646 7.32274 7.45206 2.21655 14.0114 2.21655Z" stroke="black" stroke-width="2.1" stroke-linejoin="round"/>
                              <path d="M11.8414 10.2611C11.9258 10.2733 11.9962 10.2854 12.0806 10.2976C13.3326 10.5653 14.6128 11.7089 15.5975 12.3902C16.1462 12.7796 16.6104 12.7431 17.159 12.3781C18.3267 11.5751 19.5365 10.8086 20.7322 10.0178C21.0558 9.79879 21.3934 9.56763 21.7873 9.85962C22.2234 10.1759 21.9561 10.5166 21.731 10.8329C20.5494 12.4632 19.3817 14.0935 18.186 15.7117C17.3701 16.831 16.2165 16.9891 14.9785 16.1983C14.1204 15.6387 13.2341 15.1155 12.3901 14.5315C11.8274 14.1422 11.3631 14.1909 10.8286 14.5559C9.64687 15.3588 8.45112 16.1253 7.25536 16.9161C6.9318 17.1351 6.59418 17.3663 6.20028 17.0621C5.80639 16.7701 6.0174 16.4417 6.22842 16.1375C7.45231 14.4585 8.66213 12.7796 9.88602 11.1006C10.294 10.5288 11.0536 10.1881 11.8414 10.2611Z" fill="black"/>
                            </svg>''',
                            width: 22,
                            height: 22,
                          ),
                        ),
                      ),
                    ],
                  );
                } else {
                  // Show login button for unauthenticated users
                  return TextButton(
                    onPressed: () {
                      AuthNavigationHelper.navigateToLogin(context);
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primary500,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Login',
                      style: AppTextStyles.buttonMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(80);
}