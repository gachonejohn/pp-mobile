// lib/features/profile/presentation/pages/profile_visitors_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class ProfileVisitorsPage extends StatelessWidget {
  const ProfileVisitorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          Expanded(
            child: _buildVisitorsList(),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 50,
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: const Icon(
          Icons.arrow_back_ios,
          color: Colors.black,
          size: 20,
        ),
      ),
      title: const Text(
        "Who's viewed your profile",
        style: TextStyle(
          color: Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "50 Profile Visits",
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Profile viewers in the past 30 days",
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitorsList() {
    // Static data for profile visitors
    final List<Map<String, dynamic>> visitors = [
      {
        'name': 'GreenTech Innovations Inc',
        'logoPath': 'assets/images/greentech_logo.png',
        'isVerified': false
      },
      {
        'name': 'ExxonMobil',
        'logoPath': 'assets/images/exxon_logo.png',
        'isVerified': true
      },
      {
        'name': 'GreenTech Innovations Inc',
        'logoPath': 'assets/images/greentech_logo.png',
        'isVerified': false
      },
      {
        'name': 'Chevron',
        'logoPath': 'assets/images/chevron_logo.png',
        'isVerified': true
      },
      {
        'name': 'ExxonMobil',
        'logoPath': 'assets/images/exxon_logo.png',
        'isVerified': true
      },
      {
        'name': 'Chevron',
        'logoPath': 'assets/images/chevron_logo.png',
        'isVerified': true
      },
      {
        'name': 'Chevron',
        'logoPath': 'assets/images/chevron_logo.png',
        'isVerified': true
      },
      {
        'name': 'Chevron',
        'logoPath': 'assets/images/chevron_logo.png',
        'isVerified': true
      },
      {
        'name': 'Chevron',
        'logoPath': 'assets/images/chevron_logo.png',
        'isVerified': true
      },
      {
        'name': 'Chevron',
        'logoPath': 'assets/images/chevron_logo.png',
        'isVerified': true
      },
    ];

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: visitors.length,
      separatorBuilder: (context, index) => const Divider(
        height: 1,
        thickness: 0.5,
        color: Color(0xFFE0E0E0),
      ),
      itemBuilder: (context, index) {
        final visitor = visitors[index];
        return _buildVisitorTile(
          name: visitor['name'],
          logoPath: visitor['logoPath'],
          isVerified: visitor['isVerified'],
        );
      },
    );
  }

  Widget _buildVisitorTile({
    required String name,
    required String logoPath,
    required bool isVerified,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // Company Logo
          _buildCompanyLogo(logoPath, name),
          const SizedBox(width: 12),

          // Company Name and Verification Badge
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isVerified)
                  Container(
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: const Color(0xFF012F6B),
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 10,
                    ),
                  ),
              ],
            ),
          ),

          // View Profile Button
          Container(
            margin: const EdgeInsets.only(left: 8),
            child: _buildViewProfileButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyLogo(String logoPath, String companyName) {
    // This function would normally load the company logo from assets
    // But for simplicity, we'll create colored containers with initials

    // Create a map of company names to colors
    final Map<String, Color> companyColors = {
      'GreenTech Innovations Inc': Colors.green,
      'ExxonMobil': Colors.red,
      'Chevron': Colors.blue,
    };

    if (companyName == 'GreenTech Innovations Inc') {
      return _buildGreenTechLogo();
    } else if (companyName == 'ExxonMobil') {
      return _buildExxonLogo();
    } else if (companyName == 'Chevron') {
      return _buildChevronLogo();
    }

    // Fallback for any other company
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: companyColors[companyName] ?? Colors.grey,
      ),
      child: Center(
        child: Text(
          companyName[0],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildGreenTechLogo() {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22.5),
        child: Stack(
          children: [
            Container(
              color: Colors.white,
            ),
            Center(
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF138513),
                ),
                child: const Center(
                  child: Icon(
                    Icons.eco,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExxonLogo() {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22.5),
        child: Stack(
          children: [
            Container(
              color: Colors.white,
            ),
            Center(
              child: Text(
                "X",
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChevronLogo() {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22.5),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(color: Colors.white),
            Container(
              width: 40,
              height: 30,
              child: CustomPaint(
                painter: ChevronLogoPainter(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewProfileButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFF9800), width: 1),
      ),
      child: const Text(
        'View Profile',
        style: TextStyle(
          color: Color(0xFFFF9800),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// Custom painter for Chevron logo
class ChevronLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final redPaint = Paint()..color = Colors.red;
    final bluePaint = Paint()..color = Colors.blue;

    // Draw blue chevron
    final bluePath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width * 0.7, size.height / 2)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(size.width * 0.3, size.height / 2)
      ..close();

    canvas.drawPath(bluePath, bluePaint);

    // Draw red chevron
    final redPath = Path()
      ..moveTo(size.width * 0.3, size.height / 2)
      ..lineTo(0, size.height)
      ..lineTo(size.width * 0.3, size.height)
      ..lineTo(size.width * 0.6, size.height / 2)
      ..lineTo(size.width * 0.3, 0)
      ..lineTo(0, 0)
      ..close();

    canvas.drawPath(redPath, redPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
