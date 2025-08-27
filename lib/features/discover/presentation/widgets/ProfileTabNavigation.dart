// lib/features/profile/presentation/widgets/profile_tab_navigation.dart
import 'package:flutter/material.dart';

class ProfileTabNavigation extends StatelessWidget {
  final int selectedTabIndex;
  final Function(int) onTabSelected;

  const ProfileTabNavigation({
    super.key,
    required this.selectedTabIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 412,
      child: Column(
        children: [
          // Tab buttons
          Container(
            height: 48, // Increased height for better spacing
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTabButton('About', 0),
                _buildTabButton('Posts', 1),
                _buildTabButton('Reviews', 2),
              ],
            ),
          ),
          
          // Main line below all tabs
          Container(
            width: 412,
            height: 0.5,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey[300]!,
                  width: 0.5,
                ),
              ),
            ),
          ),
          
          // Selected tab indicator line
          Stack(
            children: [
              Container(
                width: 412,
                height: 3,
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                left: _getIndicatorPosition(),
                child: Container(
                  width: 59,
                  height: 3,
                  decoration: const BoxDecoration(
                    color: Color(0xFF012F6B),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _getIndicatorPosition() {
    // Calculate position based on selected tab
    // Each tab takes roughly 137px (412/3)
    const double tabWidth = 412.0 / 3;
    const double indicatorWidth = 59.0;
    const double offset = (tabWidth - indicatorWidth) / 2;
    
    return (selectedTabIndex * tabWidth) + offset;
  }

  Widget _buildTabButton(String title, int index) {
    final isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () => onTabSelected(index),
      child: Container(
        width: 59,
        height: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                fontSize: 14,
                color: isSelected ? const Color(0xFF012F6B) : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}