
// lib/features/discover/presentation/widgets/profile_header_section.dart
import 'package:flutter/material.dart';
import '../../../profile/domain/entities/account.dart';

class ProfileHeaderSection extends StatelessWidget {
  final Account account;

  const ProfileHeaderSection({
    super.key,
    required this.account,
  });

  @override
  Widget build(BuildContext context) {
    final profile = account.profile;
    final backgroundImage = profile?.backgroundPicture ?? 'assets/images/default_background.jpg';
    final profileImage = profile?.profilePicture ?? 'assets/images/default_profile.jpg';

    return Container(
      width: 412,
      height: 239,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
        image: DecorationImage(
          image: backgroundImage.startsWith('http')
              ? NetworkImage(backgroundImage)
              : AssetImage(backgroundImage) as ImageProvider,
          fit: BoxFit.cover,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.black,
                    size: 20,
                  ),
                ),
              ),
              const Spacer(),
              // Company Logo
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: profileImage.startsWith('http')
                        ? NetworkImage(profileImage)
                        : AssetImage(profileImage) as ImageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Share Button
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.share,
                    color: Colors.black,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

