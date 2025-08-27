import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:petropal/features/discover/presentation/widgets/ProfileTabNavigation.dart';
import 'package:petropal/features/profile/presentation/pages/who_viewed_myprofile.dart';
import 'package:petropal/features/profile/presentation/widgets/PersonalCompanyDetailsSection.dart';
import 'dart:io';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:petropal/features/post/presentation/post_analytics_page.dart';
import 'package:petropal/features/profile/presentation/widgets/my_profile_posts_tab.dart';

import '../bloc/profile_bloc.dart';
import '../bloc/rating_bloc.dart';
import '../widgets/reviews_tab_content.dart';

class PersonalProfilePage extends StatefulWidget {
  const PersonalProfilePage({super.key});

  @override
  State<PersonalProfilePage> createState() => _PersonalProfilePageState();
}

class _PersonalProfilePageState extends State<PersonalProfilePage> {
  int _selectedTabIndex = 0;
  final ImagePicker _imagePicker = ImagePicker();

  // Petroleum-related services
  static const List<String> availableServices = [
    "Diesel & LPG Distribution",
    "Commercial Solar System Installations",
    "On-time Delivery Across Kenya",
    "Verified Metered Fuel Supply",
    "Fuel Quality Testing & Certification",
    "24/7 Emergency Fuel Delivery"
  ];

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const GetProfileEvent());
    context.read<RatingBloc>().add(const GetRatingsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Profile updated successfully'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is ProfileAssetUploadSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text(state.uploadResult['message'] ?? 'Upload successful'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProfileLoaded) {
            return _buildProfileContent(context, state);
          }

          if (state is ProfileError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${state.message}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProfileBloc>().add(const GetProfileEvent());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, ProfileLoaded state) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildPersonalHeaderSection(context, state),

          // UPDATED: Pass location edit callback to PersonalCompanyDetailsSection
          PersonalCompanyDetailsSection(
            account: state.account,
            stats: state.stats,
            isEditMode: state.isEditMode,
            onEditPressed: () {
              context.read<ProfileBloc>().add(
                    ToggleEditModeEvent(isEditMode: !state.isEditMode),
                  );
            },

            // NEW: Company name edit callback
            onCompanyNameEditPressed: state.isEditMode
                ? () => _showCompanyNameEditDialog(
                    context,
                    state.account.profile?.companyName ??
                        state.account.fullName)
                : null,
            // NEW: Add location edit callback
            onLocationEditPressed: state.isEditMode
                ? () => _showLocationEditDialog(
                    context, state.account.profile?.location ?? '')
                : null,
          ),

          const SizedBox(height: 16),

          ProfileTabNavigation(
            selectedTabIndex: _selectedTabIndex,
            onTabSelected: (index) {
              setState(() {
                _selectedTabIndex = index;
              });
            },
          ),

          const SizedBox(height: 20),

          if (_selectedTabIndex == 0) _buildEditableAboutTab(context, state),
          if (_selectedTabIndex == 1) const MyProfilePostsTab(),
          if (_selectedTabIndex == 2) _buildReviewsTab(context),
        ],
      ),
    );
  }

  Widget _buildPersonalHeaderSection(
      BuildContext context, ProfileLoaded state) {
    final profile = state.account.profile;
    final backgroundImage =
        profile?.backgroundPicture ?? 'images/default_background.jpg';
    final profileImage =
        profile?.profilePicture ?? 'images/default_profile.jpg';

    return Container(
      width: 412,
      height: 239,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
        color: const Color(0xFF012F6B),
        image: profile?.backgroundPicture != null
            ? DecorationImage(
                image: _getImageProvider(backgroundImage),
                fit: BoxFit.cover,
                onError: (exception, stackTrace) {
                },
              )
            : null,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.pop(),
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
              Row(
                children: [
                  GestureDetector(
                    onTap: state.isEditMode
                        ? () => _showImagePickerBottomSheet(context, true)
                        : null,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey[300],
                      ),
                      child: ClipOval(
                        child: profile?.profilePicture != null
                            ? Image.network(
                                profile!.profilePicture!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return _buildDefaultProfileIcon();
                                },
                              )
                            : _buildDefaultProfileIcon(),
                      ),
                    ),
                  ),
                  if (state.isEditMode) ...[
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => _showImagePickerBottomSheet(context, false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Change Background',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.bottomRight,
                child: GestureDetector(
                  onTap: () {
                    // Navigate to settings
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: const Icon(
                      Icons.settings_outlined,
                      size: 22,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultProfileIcon() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF6366F1),
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Icon(
          Icons.person,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }

  ImageProvider _getImageProvider(String imagePath) {
    if (imagePath.startsWith('http')) {
      return NetworkImage(imagePath);
    } else {
      return AssetImage('assets/$imagePath');
    }
  }

  Widget _buildEditableAboutTab(BuildContext context, ProfileLoaded state) {
    final profile = state.account.profile;

    return Container(
      width: 380,
      margin: const EdgeInsets.only(left: 20, top: 16),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // About Section with Edit Icon
            _buildEditableSection(
              context,
              title: 'About',
              content: profile?.aboutBio ?? 'Add your company description...',
              isEditMode: state.isEditMode,
              onEdit: () => _showEditDialog(
                context,
                'About',
                profile?.aboutBio ?? '',
                fieldKey: 'about_bio',
                isMultiline: true,
              ),
            ),

            const SizedBox(height: 24),

            // Services Provided with Edit Icon
            _buildEditableSection(
              context,
              title: 'Services Provided',
              content: _buildServicesList(profile?.interests ?? []),
              isEditMode: state.isEditMode,
              onEdit: () =>
                  _showServicesEditDialog(context, profile?.interests ?? []),
            ),

            const SizedBox(height: 24),

            // Analytics Section
            _buildAnalyticsSection(context, state),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableSection(
    BuildContext context, {
    required String title,
    required String content,
    required bool isEditMode,
    required VoidCallback onEdit,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                fontSize: 15,
                height: 1.232,
                letterSpacing: -0.15,
              ),
            ),
            if (isEditMode)
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 24,
                  height: 24,
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 24,
                    color: Color(0xFF828282),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          child: Text(
            content,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
              fontSize: 12,
              height: 1.54,
              letterSpacing: -0.12,
            ),
          ),
        ),
      ],
    );
  }

  String _buildServicesList(List<String> services) {
    if (services.isEmpty) {
      return 'Add your services...';
    }
    return services.map((service) => '• $service').join('\n');
  }

  Widget _buildAnalyticsSection(BuildContext context, ProfileLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Analytics header with "Private to you" text
        Row(
          children: [
            const Text(
              'Analytics',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                Icon(
                  Icons.visibility_outlined,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  'Private to you',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Profile Visits Item - Clickable
        GestureDetector(
          onTap: () {
            // Navigate to ProfileVisitorsPage using GoRouter
            context.push('/profile/visitors');
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[100],
                  ),
                  child: Icon(
                    Icons.person_outline,
                    size: 20,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.stats != null
                            ? '${state.stats!.followersCount + state.stats!.followingCount} Profile Visits'
                            : '50 Profile Visits',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Track how many users have viewed your profile.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6E6E6E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Post Analytics Item
        // Update the Post Analytics item in your _buildAnalyticsSection method
// Post Analytics Item
        GestureDetector(
          onTap: () {
            // Navigate to PostAnalyticsPage when clicked using GoRouter
            context.push('/posts/analytics');
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[100],
                  ),
                  child: Icon(
                    Icons.insert_chart_outlined,
                    size: 20,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Post Analytics',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Overview of engagement with your content',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6E6E6E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Search Appearances Item
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[100],
                ),
                child: Icon(
                  Icons.search,
                  size: 20,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Search Appearances',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Number of times your profile or listings appeared in search results.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6E6E6E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPostsTab() {
    return Container(
      width: 380,
      height: 434,
      margin: const EdgeInsets.only(left: 20, top: 16),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: const Center(
        child: Text(
          'Posts will be displayed here',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildReviewsTab(BuildContext context) {
    return BlocBuilder<RatingBloc, RatingState>(
      builder: (context, state) {
        if (state is RatingLoading) {
          return Container(
            width: 380,
            height: 434,
            margin: const EdgeInsets.only(left: 20, top: 16),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (state is RatingsLoaded) {
          return ReviewsTabContent(
            ratings: state.ratings,
            averageRating: state.averageRating,
            ratingDistribution: state.ratingDistribution,
          );
        }

        if (state is RatingError) {
          return Container(
            width: 380,
            height: 434,
            margin: const EdgeInsets.only(left: 20, top: 16),
            child: Center(
              child: Text(
                'Error: ${state.message}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        return Container(
          width: 380,
          height: 434,
          margin: const EdgeInsets.only(left: 20, top: 16),
          child: const Center(child: Text('No reviews yet')),
        );
      },
    );
  }

  void _showImagePickerBottomSheet(
      BuildContext context, bool isProfilePicture) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  context.pop();
                  _pickImage(ImageSource.gallery, isProfilePicture);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () {
                  context.pop();
                  _pickImage(ImageSource.camera, isProfilePicture);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source, bool isProfilePicture) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        if (kIsWeb) {
          final Uint8List imageBytes = await image.readAsBytes();
          final String imageName = image.name;

          if (isProfilePicture) {
            context.read<ProfileBloc>().add(
                  UploadProfileAssetsWebEvent(
                    profilePictureBytes: imageBytes,
                    profilePictureName: imageName,
                  ),
                );
          } else {
            context.read<ProfileBloc>().add(
                  UploadProfileAssetsWebEvent(
                    backgroundPictureBytes: imageBytes,
                    backgroundPictureName: imageName,
                  ),
                );
          }
        } else {
          final File imageFile = File(image.path);

          context.read<ProfileBloc>().add(
                UploadProfileAssetsEvent(
                  profilePicture: isProfilePicture ? imageFile : null,
                  backgroundPicture: !isProfilePicture ? imageFile : null,
                ),
              );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // UPDATED: Generic edit dialog for both About and Location
  void _showEditDialog(
    BuildContext context,
    String title,
    String currentValue, {
    required String fieldKey,
    bool isMultiline = false,
  }) {
    final TextEditingController controller =
        TextEditingController(text: currentValue);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Edit $title'),
          content: TextField(
            controller: controller,
            maxLines: isMultiline ? 5 : 1,
            decoration: InputDecoration(
              hintText: 'Enter $title',
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<ProfileBloc>().add(
                      UpdateProfileEvent(profileData: {
                        fieldKey: controller.text.trim(),
                      }),
                    );
                context.pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // NEW: Dedicated location edit dialog
  void _showLocationEditDialog(BuildContext context, String currentLocation) {
    final TextEditingController controller =
        TextEditingController(text: currentLocation);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Location'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'e.g., Nairobi, Kenya',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_on, size: 20),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<ProfileBloc>().add(
                      UpdateProfileEvent(profileData: {
                        'location': controller.text.trim(),
                      }),
                    );
                context.pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showServicesEditDialog(
      BuildContext context, List<String> currentServices) {
    List<String> selectedServices = List.from(currentServices);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(
                'Select Services',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 300,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: availableServices.map((service) {
                      final isSelected = selectedServices.contains(service);
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF012F6B)
                                : Colors.grey[300]!,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          color: isSelected
                              ? const Color(0xFF012F6B).withOpacity(0.1)
                              : Colors.white,
                        ),
                        child: CheckboxListTile(
                          title: Text(
                            service,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                              color: isSelected
                                  ? const Color(0xFF012F6B)
                                  : Colors.black87,
                            ),
                          ),
                          value: isSelected,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                selectedServices.add(service);
                              } else {
                                selectedServices.remove(service);
                              }
                            });
                          },
                          dense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 8),
                          activeColor: const Color(0xFF012F6B),
                          checkColor: Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              actionsPadding: const EdgeInsets.all(16),
              actions: [
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    context.read<ProfileBloc>().add(
                          UpdateProfileEvent(profileData: {
                            'interest': selectedServices,
                          }),
                        );
                    context.pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF012F6B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  child: Text(
                    'Save (${selectedServices.length})',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// 2. ADD this new method to your PersonalProfilePage class:

void _showCompanyNameEditDialog(
    BuildContext context, String currentCompanyName) {
  final TextEditingController controller =
      TextEditingController(text: currentCompanyName);

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Edit Company Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'e.g., PetroPal Solutions Ltd',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.business, size: 20),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ProfileBloc>().add(
                    UpdateProfileEvent(profileData: {
                      'company_name': controller.text.trim(),
                    }),
                  );
              context.pop();
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}
