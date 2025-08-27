// lib/features/profile/presentation/widgets/personal_company_details_section.dart - UPDATED FOR COMPANY NAME

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/profile_stats.dart';

class PersonalCompanyDetailsSection extends StatelessWidget {
  final Account account;
  final ProfileStats? stats;
  final bool isEditMode;
  final VoidCallback? onEditPressed;
  final VoidCallback? onLocationEditPressed;
  final VoidCallback? onCompanyNameEditPressed; // NEW: Company name edit callback

  const PersonalCompanyDetailsSection({
    super.key,
    required this.account,
    this.stats,
    this.isEditMode = false,
    this.onEditPressed,
    this.onLocationEditPressed,
    this.onCompanyNameEditPressed, // NEW: Add company name edit callback
  });

  @override
  Widget build(BuildContext context) {
    final profile = account.profile;
    // CHANGED: Now uses company_name as primary, fallback to full_name
    final companyName = profile?.companyName ?? account.fullName;
    final location = profile?.location ?? 'Location not set';
    final averageRating = stats?.averageRating ?? account.averageRating;
    final ratingsCount = stats?.ratingsCount ?? account.ratingsCount;

    return Container(
      width: 380,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side - Company info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Company name with verification badge and edit functionality
                GestureDetector(
                  onTap: isEditMode && onCompanyNameEditPressed != null
                      ? onCompanyNameEditPressed
                      : null,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          companyName,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 18,
                            height: 1.027,
                            letterSpacing: -0.18,
                            // UPDATED: Change color when editable
                            color: isEditMode && onCompanyNameEditPressed != null
                                ? const Color(0xFF012F6B)
                                : Colors.black,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // NEW: Show edit icon when in edit mode for company name
                      if (isEditMode && onCompanyNameEditPressed != null) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: Color(0xFF012F6B),
                        ),
                      ],
                      if (account.isVerified) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: const Color(0xFF012F6B),
                          ),
                          child: Container(
                            width: 11.2,
                            height: 11.2,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 10,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 4),

                // Location with optional edit functionality
                GestureDetector(
                  onTap: isEditMode && onLocationEditPressed != null
                      ? onLocationEditPressed
                      : null,
                  child: Row(
                    children: [
                      SvgPicture.string(
                        '''<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 18 18" fill="none">
                          <path d="M9.41984 15.615C9.29743 15.7029 9.15053 15.7502 8.99984 15.7502C8.84914 15.7502 8.70224 15.7029 8.57983 15.615C4.95809 13.0335 1.11434 7.7235 5.00009 3.8865C6.06684 2.83714 7.50346 2.24934 8.99984 2.25C10.4998 2.25 11.9391 2.83875 12.9996 3.88575C16.8853 7.72275 13.0416 13.032 9.41984 15.615Z" stroke="#012F6B" stroke-width="1.125" stroke-linecap="round" stroke-linejoin="round"/>
                          <path d="M8.99959 9C9.39741 9 9.77894 8.84196 10.0602 8.56066C10.3416 8.27936 10.4996 7.89782 10.4996 7.5C10.4996 7.10218 10.3416 6.72064 10.0602 6.43934C9.77894 6.15804 9.39741 6 8.99959 6C8.60176 6 8.22023 6.15804 7.93893 6.43934C7.65762 6.72064 7.49959 7.10218 7.49959 7.5C7.49959 7.89782 7.65762 8.27936 7.93893 8.56066C8.22023 8.84196 8.60176 9 8.99959 9Z" stroke="#012F6B" stroke-width="1.125" stroke-linecap="round" stroke-linejoin="round"/>
                        </svg>''',
                        width: 18,
                        height: 18,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w400,
                            fontSize: 10,
                            height: 1.37,
                            color: isEditMode && onLocationEditPressed != null
                                ? const Color(0xFF012F6B)
                                : Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isEditMode && onLocationEditPressed != null) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.edit_outlined,
                          size: 12,
                          color: Color(0xFF012F6B),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 4),

                // Rating and Reviews
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.orange,
                      size: 12,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${averageRating.toStringAsFixed(1)} ($ratingsCount Reviews)',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Right side - Edit icon only
          if (onEditPressed != null)
            GestureDetector(
              onTap: onEditPressed,
              child: Container(
                width: 24,
                height: 24,
                child: Icon(
                  isEditMode ? Icons.close : Icons.edit_outlined,
                  size: 24,
                  color: const Color(0xFF828282),
                ),
              ),
            ),
        ],
      ),
    );
  }
}