import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/features/home/presentation/widgets/CustomAppBar.dart';
import 'package:petropal/features/home/presentation/widgets/active_ads_events_widget.dart';
import 'package:petropal/features/post/presentation/bloc/post_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/post_event.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/special_offers_section.dart';
import '../widgets/featured_sellers_section.dart';
import '../widgets/latest_listings_section.dart';
import '../widgets/industry_news_section.dart';
import '../widgets/disclaimer_section.dart';
import '../widgets/custom_bottom_nav.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  bool _fetchedPosts = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ensure we only dispatch the event once after the BlocProvider is in the tree
    if (!_fetchedPosts) {
      final postBloc = BlocProvider.of<PostBloc>(context, listen: false);
      postBloc.add(const FetchPosts());
      _fetchedPosts = true;
    }
  }

  Future<void> _onRefresh() async {
    // Dispatch the fetch event again
    context.read<PostBloc>().add(const FetchPosts());
    // You can add a delay if you want the indicator to show for a minimum time
    // await Future.delayed(Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomAppBar(),
      body: Container(
        color: Colors.white,
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: const SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                SearchBarWidget(),
                SizedBox(height: 24),

                // Special Offers
                SpecialOffersSection(),
                SizedBox(height: 24),

                // Featured Sellers
                FeaturedSellersSection(),
                SizedBox(height: 24),

                // Latest Listings
                LatestListingsSection(),
                SizedBox(height: 16),

                // Special Offers Section moved here instead of Ad Placement
                SpecialOffersSection(),
                SizedBox(height: 24),

                // Industry News
                IndustryNewsSection(),
                SizedBox(height: 24),

                // Upcoming Events
                const ActiveAdsEventsWidget(),

                SizedBox(height: 24),

                // Disclaimer
                DisclaimerSection(),
                SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 3) {
            context.go('/feed');
          }
          if (index == 0) {
            context.go('/');
          }
        },
      ),
    );
  }

}