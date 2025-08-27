import 'package:go_router/go_router.dart';
// lib/features/discover/presentation/pages/discover_page.dart - FIXED
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:petropal/features/discover/presentation/pages/ProfileVisitPage.dart';

import '../../../profile/domain/entities/account.dart';
import '../bloc/discover_bloc.dart';
import '../bloc/discover_event.dart';
import '../bloc/discover_state.dart';
import '../../../home/presentation/widgets/custom_bottom_nav.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load featured users when page opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiscoverBloc>().add(GetFeaturedUsersEvent());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // REMOVED: Local BlocProvider - DiscoverBloc is now provided at app level
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Search bar
          _buildSearchBar(),

          // Company list
          Expanded(
            child: BlocBuilder<DiscoverBloc, DiscoverState>(
              builder: (context, state) {
                if (state is DiscoverLoading ||
                    state is DiscoverSearchLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is UsersLoaded) {
                  return _buildUsersList(state.users, state.searchQuery);
                }

                if (state is FeaturedUsersLoaded) {
                  return _buildUsersList(state.featuredUsers, null);
                }

                if (state is DiscoverError) {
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
                            context
                                .read<DiscoverBloc>()
                                .add(GetFeaturedUsersEvent());
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                return const Center(child: Text('No users found'));
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 1, // Discover tab is active
        onTap: (index) {
          if (index != 1) {
            context.pop();
          }
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 80,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // PetroPal Logo
          Image.asset(
            'assets/images/PetroPal_logo.png',
            height: 32,
            fit: BoxFit.contain,
          ),
          // Right side icons
          Row(
            children: [
              // Notification icon
              Container(
                width: 28,
                height: 28,
                child: const Icon(
                  Icons.notifications_outlined,
                  size: 24,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 12),
              // Chat icon with SVG
              Container(
                width: 28,
                height: 28,
                child: SvgPicture.string(
                  '''<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 28 28" fill="none">
                    <path d="M14.0114 2.21631C20.5562 2.21632 25.7926 7.32178 25.7926 13.5181C25.7924 19.7127 20.5439 24.8188 13.9977 24.8188C12.9099 24.8188 11.8765 24.68 10.8815 24.4155C10.7327 24.376 10.5777 24.3702 10.4274 24.397L10.2789 24.4341L6.58655 25.6685L6.77893 23.0386C6.80374 22.6958 6.65941 22.3621 6.39221 22.146C3.82618 20.0705 2.21654 16.978 2.21643 13.5181C2.21643 7.3225 7.45203 2.21631 14.0114 2.21631Z" stroke="black" stroke-width="2.1" stroke-linejoin="round"/>
                    <path d="M11.8414 10.2616C11.9258 10.2738 11.9962 10.2859 12.0806 10.2981C13.3326 10.5658 14.6127 11.7094 15.5975 12.3907C16.1461 12.78 16.6104 12.7435 17.159 12.3786C18.3266 11.5756 19.5364 10.8091 20.7322 10.0183C21.0558 9.79928 21.3934 9.56811 21.7873 9.86011C22.2234 10.1764 21.9561 10.5171 21.731 10.8334C20.5493 12.4637 19.3817 14.094 18.1859 15.7122C17.37 16.8315 16.2165 16.9896 14.9785 16.1988C14.1204 15.6392 13.2341 15.116 12.39 14.532C11.8273 14.1427 11.3631 14.1914 10.8285 14.5563C9.64684 15.3593 8.45109 16.1258 7.25533 16.9166C6.93177 17.1356 6.59415 17.3668 6.20025 17.0626C5.80636 16.7706 6.01737 16.4421 6.22839 16.138C7.45228 14.459 8.6621 12.78 9.88599 11.1011C10.294 10.5293 11.0536 10.1886 11.8414 10.2616Z" fill="black"/>
                  </svg>''',
                  width: 28,
                  height: 28,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        width: 380,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFF012F6B),
            width: 0.4,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (query) {
                  // FIXED: Only search if query is not empty and has at least 2 characters
                  if (query.trim().length >= 2) {
                    context
                        .read<DiscoverBloc>()
                        .add(SearchUsersEvent(query: query.trim()));
                  } else if (query.trim().isEmpty) {
                    // Clear search and show featured users
                    context.read<DiscoverBloc>().add(ClearSearchEvent());
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Search for products, suppliers',
                  hintStyle: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                  prefixIcon: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    child: SvgPicture.string(
                      '''<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
                        <path d="M11 20C15.9706 20 20 15.9706 20 11C20 6.02944 15.9706 2 11 2C6.02944 2 2 6.02944 2 11C2 15.9706 6.02944 20 11 20Z" stroke="#636363" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                        <path d="M18.9299 20.6898C19.4599 22.2898 20.6699 22.4498 21.5999 21.0498C22.4499 19.7698 21.8899 18.7198 20.3499 18.7198C19.2099 18.7098 18.5699 19.5998 18.9299 20.6898Z" stroke="#636363" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                      </svg>''',
                      width: 24,
                      height: 24,
                    ),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersList(List<Account> users, String? searchQuery) {
    if (users.isEmpty) {
      return Center(
        child: Text(
          searchQuery != null
              ? 'No users found for "$searchQuery"'
              : 'No users available',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return _buildUserTile(user);
      },
    );
  }

  Widget _buildUserTile(Account user) {
    final profile = user.profile;
    final companyName = profile?.companyName ?? user.fullName;
    final profilePicture = profile?.profilePicture;

    ImageProvider? imageProvider;
    if (profilePicture != null && profilePicture.isNotEmpty) {
      if (profilePicture.startsWith('http')) {
        imageProvider = NetworkImage(profilePicture);
      } else if (profilePicture.startsWith('/media/')) {
        imageProvider = NetworkImage(
            'http://127.0.0.1:8000$profilePicture'); // <-- Fix is here
      } else {
        imageProvider = AssetImage(profilePicture);
      }
    } else {
      imageProvider = AssetImage('assets/images/default_profile.jpg');
    }

    return GestureDetector(
      onTap: () {
        // Use GoRouter to navigate to the profile visit page for the selected user
        context.push(
    '/profile/${user.accId}',
    extra: user, // Pass the Account object
  );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(55),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(55),
                child: Image(
                  image: imageProvider,
                  width: 55,
                  height: 55,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // If any error (including asset missing), show fallback
                    return _buildAvatarFallback(companyName);
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      companyName,
                      style: const TextStyle(
                        color: Color(0xFF121212),
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (user.isVerified)
                    Container(
                      width: 16,
                      height: 16,
                      margin: const EdgeInsets.only(left: 8),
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarFallback(String name) {
    return Container(
      width: 55,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(55),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0DEF00),
            Color.fromRGBO(19, 133, 19, 1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
