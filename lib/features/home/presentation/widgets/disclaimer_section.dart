import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class DisclaimerSection extends StatelessWidget {
  const DisclaimerSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.warning,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Important Notice',
                style: AppTextStyles.h6,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Please note that buyers and sellers should conduct necessary due diligence and verification checks before engaging in any transactions. PetroPal is not responsible for any issues arising from transactions between users.',
            style: AppTextStyles.bodySmall.copyWith(
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}