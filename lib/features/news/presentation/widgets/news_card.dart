import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class NewsCard extends StatelessWidget {
  final Map<String, dynamic> article;

  const NewsCard({
    super.key,
    required this.article,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to full article
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9), // Changed from 12 to 9 as shown in inspector
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(9), // Changed from 12 to 9
                ),
                image: DecorationImage(
                  image: AssetImage(article['image'] as String),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  // Category Badge
                  if (article['category'] != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary500,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          article['category'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Content Section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 4.5,
                  right: 1.5,
                  top: 4.5,
                  bottom: 1.5,
                ), // Using exact padding from inspector
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title - Expanded to ensure it gets enough space for 3 lines
                    Expanded(
                      flex: 3, // Give title more space
                      child: Text(
                        article['title'] as String,
                        style: AppTextStyles.h6.copyWith(
                          fontSize: 13,
                          height: 1.2, // Adjust line height for better spacing
                        ),
                        maxLines: 3, // Kept as 3 per your requirement
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    
                    //const SizedBox(height: 1), // Reduced gap from 4 to 1
                    
                    // Logo and Source Row
                    Row(
                      children: [
                        // Logo container with exact styling from inspector
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9D9D9), // Background color from inspector
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Center(
                            child: Text(
                              'Logo', // Placeholder text as shown in inspector
                              style: TextStyle(
                                fontSize: 7, // Slightly reduced to fit better
                                fontWeight: FontWeight.w700, // Increased font weight
                                color: Colors.black87, // Darker for better visibility
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Source text
                        Flexible(
                          child: Text(
                            article['source'] as String,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary500,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 2),
                    
                    // Time
                    Text(
                      article['time'] as String,
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}