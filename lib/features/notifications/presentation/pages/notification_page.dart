import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Color(0xFF323232),
            size: 20,
          ),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Notification',
          style: TextStyle(
            color: Color(0xFF323232),
            fontSize: 20,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            letterSpacing: -0.408,
          ),
        ),
        titleSpacing: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Section
            const Text(
              'Today',
              style: TextStyle(
                color: Color(0xFF323232),
                fontSize: 20,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                letterSpacing: -0.408,
              ),
            ),
            const SizedBox(height: 22),

            // Notification Items
            Expanded(
              child: ListView(
                children: [
                  _buildNotificationItem(
                    title: "Today's special offers",
                    subtitle: "You get a special promo today!",
                  ),
                  const SizedBox(height: 17),
                  _buildNotificationItem(
                    title: "New category services",
                    subtitle: "You get a special promo today!",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000), // rgba(0, 0, 0, 0.06) approximation
            blurRadius: 15,
            offset: Offset(0, 10),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar/Icon
          Container(
            width: 35,
            height: 35,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
            ),
            child: SvgPicture.string(
              '''<svg xmlns="http://www.w3.org/2000/svg" width="35" height="35" viewBox="0 0 35 35" fill="none">
                <path d="M35 17.5C35 27.165 27.165 35 17.5 35C7.83502 35 0 27.165 0 17.5C0 7.83502 7.83502 0 17.5 0C27.165 0 35 7.83502 35 17.5Z" fill="#D9D9D9"/>
              </svg>''',
              width: 35,
              height: 35,
            ),
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF323232),
                    fontSize: 12,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    height: 1.25, // 125% line height = 15px / 12px
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF979797),
                    fontSize: 10,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    height: 1.25, // 125% line height = 12.5px / 10px
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
