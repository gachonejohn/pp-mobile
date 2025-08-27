import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:petropal/features/feed/presentation/pages/feed_page.dart';
import 'package:petropal/features/ad_events/presentation/pages/ad_event_detail_page.dart';
import 'package:petropal/features/ad_events/presentation/pages/upcoming_events_page.dart';
import 'package:petropal/features/messages/presentation/pages/MessengerPage.dart';
import 'package:petropal/features/news/presentation/pages/industry_news_detail_page.dart';
import 'package:petropal/features/post/presentation/pages/post_detail_page.dart';
import 'package:petropal/features/home/presentation/pages/home_page.dart';
import 'package:petropal/features/auth/presentation/pages/login_page.dart';
import 'package:petropal/features/discover/presentation/pages/DiscoverPage.dart';
import 'package:petropal/features/discover/presentation/pages/ProfileVisitPage.dart';
import 'package:petropal/features/news/presentation/pages/industry_news_page.dart';
import 'package:petropal/features/messages/presentation/pages/IndividualChatPage.dart';
import 'package:petropal/features/post/presentation/pages/edit_post_page.dart';
import 'package:petropal/features/post/presentation/pages/post_image_manager_page.dart';
import 'package:petropal/features/profile/domain/entities/account.dart';
import 'package:petropal/features/profile/presentation/pages/PersonalProfilePage.dart';
import 'package:petropal/features/profile/presentation/pages/who_viewed_myprofile.dart';
import 'package:petropal/features/post/presentation/post_analytics_page.dart';
import 'package:petropal/features/post/presentation/post_detail_analytics_page.dart';
import 'package:petropal/features/post/presentation/pages/my_posts_page.dart';

import 'package:petropal/features/auth/presentation/pages/register_page.dart';
import 'package:petropal/features/auth/presentation/pages/PasswordResetPage.dart';

import 'package:petropal/features/notifications/presentation/pages/notification_page.dart';
import 'package:petropal/features/auth/presentation/pages/ChangePasswordPage.dart';

// Import MessengerBloc and DI
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_bloc.dart';
import 'package:petropal/core/di/injection_container.dart' as di;

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/profile',
      builder: (context, state) => const PersonalProfilePage(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/password-reset',
      builder: (context, state) => const PasswordResetPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/feed',
      builder: (context, state) => const FeedPage(),
    ),
    GoRoute(
      path: '/discover',
      builder: (context, state) => const DiscoverPage(),
    ),
    GoRoute(
      path: '/profile/:accId',
      builder: (context, state) {
        final accId = state.pathParameters['accId']!;
        final account = state.extra;
        if (account != null && account is Account) {
          // If Account is passed, use it
          return ProfileVisitPage(account: account, accId: accId);
        } else {
          // Only accId provided, let ProfileVisitPage fetch by accId
          return ProfileVisitPage(account: null, accId: accId);
        }
      },
    ),
    GoRoute(
      path: '/industry-news',
      builder: (context, state) => const IndustryNewsPage(),
    ),
    GoRoute(
      path: '/messages/chat',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return BlocProvider<MessengerBloc>(
          create: (_) => di.sl<MessengerBloc>(),
          child: IndividualChatPage(
            conversation: extra?['conversation'],
          ),
        );
      },
    ),
    GoRoute(
      path: '/messages',
      builder: (context, state) => BlocProvider<MessengerBloc>(
        create: (_) => di.sl<MessengerBloc>(),
        child: MessengerPage(),
      ),
    ),
    GoRoute(
      path: '/posts/edit',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return EditPostPage(post: extra?['post']);
      },
    ),
    GoRoute(
      path: '/posts/images',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return PostImageManagerPage(
          postId: extra?['postId'],
          currentImages: extra?['currentImages'],
        );
      },
    ),
    GoRoute(
      path: '/profile/visitors',
      builder: (context, state) => const ProfileVisitorsPage(),
    ),
    GoRoute(
      path: '/posts/analytics',
      builder: (context, state) => const PostAnalyticsPage(),
    ),
    GoRoute(
      path: '/posts/analytics/detail',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return PostDetailAnalyticsPage(
          postId: extra?['postId'] ?? '',
          title: extra?['title'] ?? '',
          imageUrl: extra?['imageUrl'] ?? '',
          views: extra?['views'] ?? 0,
          engagements: extra?['engagements'] ?? 0,
        );
      },
    ),
    GoRoute(
      path: '/edit-post/set-title',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return SimpleFieldPage(
          label: extra?['label'] ?? '',
          hintText: extra?['hintText'] ?? '',
          value: extra?['value'] ?? '',
          applyColor: extra?['applyColor'],
        );
      },
    ),
    GoRoute(
      path: '/edit-post/set-location',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return SimpleFieldPage(
          label: extra?['label'] ?? '',
          hintText: extra?['hintText'] ?? '',
          value: extra?['value'] ?? '',
          applyColor: extra?['applyColor'],
        );
      },
    ),
    GoRoute(
      path: '/edit-post/set-price',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return SetPricePage(
          price: extra?['price'] ?? '',
          currency: extra?['currency'] ?? 'KES',
          currencyList:
              (extra?['currencyList'] as List<String>?) ?? const ['KES'],
        );
      },
    ),
    GoRoute(
      path: '/edit-post/set-category',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return SetCategoryPage(
          categories: extra?['categories'] ?? [],
          selected: extra?['selected'],
        );
      },
    ),
    GoRoute(
      path: '/myposts',
      builder: (context, state) => const MyPostsPage(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationPage(),
    ),
    GoRoute(
      path: '/change-password',
      builder: (context, state) => const ChangePasswordPage(),
    ),
    GoRoute(
      path: '/posts/:postId',
      builder: (context, state) {
        final postId = state.pathParameters['postId']!;
        return PostDetailPage(postId: postId);
      },
    ),
    GoRoute(
      path: '/industry-news',
      builder: (context, state) => const IndustryNewsPage(),
    ),
    GoRoute(
      path: '/industry-news/:articleId',
      builder: (context, state) {
        final articleId = state.pathParameters['articleId']!;
        return IndustryNewsDetailPage(articleId: articleId);
      },
    ),


     GoRoute(
      path: '/events',
      builder: (context, state) => const UpcomingEventsPage(),
    ),
    GoRoute(
      path: '/ad_event/:id',
      builder: (context, state) => AdEventDetailPage(
        adEventId: state.pathParameters['id']!,
      ),
    ),
  ],
  observers: [
    routeObserver, // Register the RouteObserver here!
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Error')),
    body: const Center(child: Text('Page not found')),
  ),
);