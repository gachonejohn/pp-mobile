// lib/features/profile/presentation/widgets/reviews_tab_content.dart
import 'package:flutter/material.dart';
import '../../domain/entities/rating.dart';

class ReviewsTabContent extends StatelessWidget {
  final List<Rating> ratings;
  final double averageRating;
  final Map<int, int> ratingDistribution;

  const ReviewsTabContent({
    super.key,
    required this.ratings,
    required this.averageRating,
    required this.ratingDistribution,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 380,
      height: 434,
      margin: const EdgeInsets.only(left: 20, top: 16),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ratings and Review Header
            Container(
              width: 380,
              height: 18,
              child: const Text(
                'Ratings and review',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  height: 1.232,
                  letterSpacing: -0.15,
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Rating Overview Section
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left side - Rating number and stars
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Large rating number
                    Container(
                      width: 98,
                      height: 80,
                      child: Text(
                        averageRating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontSize: 64,
                          height: 1.25,
                        ),
                      ),
                    ),
                    // Stars
                    Row(
                      children: List.generate(5, (index) {
                        return Container(
                          width: 12,
                          height: 12,
                          margin: const EdgeInsets.only(right: 2),
                          child: Icon(
                            Icons.star,
                            color: index < averageRating.floor() ? Colors.orange : Colors.grey[300],
                            size: 12,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 4),
                    // Reviews count
                    Container(
                      width: 100,
                      height: 13,
                      child: Text(
                        '${ratings.length} reviews',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                          fontSize: 10,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                
                // Right side - Rating bars
                Expanded(
                  child: Container(
                    width: 219,
                    height: 91,
                    child: Column(
                      children: [
                        _buildRatingBar(5, _getPercentage(5)),
                        const SizedBox(height: 4),
                        _buildRatingBar(4, _getPercentage(4)),
                        const SizedBox(height: 4),
                        _buildRatingBar(3, _getPercentage(3)),
                        const SizedBox(height: 4),
                        _buildRatingBar(2, _getPercentage(2)),
                        const SizedBox(height: 4),
                        _buildRatingBar(1, _getPercentage(1)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // Individual Reviews
            if (ratings.isNotEmpty)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: ratings.length,
                itemBuilder: (context, index) {
                  final rating = ratings[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Avatar
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0xFF6366F1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              rating.rater.fullName.substring(0, 1).toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        
                        // Review Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Name
                              Text(
                                rating.rater.fullName,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Color(0xFF121212),
                                ),
                              ),
                              const SizedBox(height: 4),
                              
                              // Stars and Date
                              Row(
                                children: [
                                  // Stars
                                  Row(
                                    children: List.generate(rating.ratingCount, (index) {
                                      return const Icon(
                                        Icons.star,
                                        color: Colors.orange,
                                        size: 12,
                                      );
                                    }),
                                  ),
                                  const SizedBox(width: 8),
                                  // Date
                                  Text(
                                    _formatDate(rating.createdAt),
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 12,
                                      color: Color(0xFF828282),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              
                              // Review Text
                              if (rating.reviewContent != null && rating.reviewContent!.isNotEmpty)
                                Text(
                                  rating.reviewContent!,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 12,
                                    height: 1.4,
                                    color: Color(0xFF121212),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              )
            else
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text(
                    'No reviews yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  double _getPercentage(int rating) {
    final total = ratings.length;
    if (total == 0) return 0.0;
    
    final count = ratingDistribution[rating] ?? 0;
    return count / total;
  }

  Widget _buildRatingBar(int rating, double percentage) {
    return Row(
      children: [
        // Rating number
        Container(
          width: 8,
          height: 15,
          child: Text(
            rating.toString(),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 12,
              height: 1.25,
            ),
          ),
        ),
        const SizedBox(width: 4),
        
        // Rating bar
        Expanded(
          child: Container(
            width: 190,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: const Color(0xFFE8E8E8),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFFFF8C00),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 30) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
