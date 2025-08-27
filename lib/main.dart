// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/app.dart';
import 'package:petropal/features/ad_events/presentation/bloc/ad_event_bloc.dart';
import 'package:petropal/features/discover/presentation/bloc/discover_event.dart';
import 'package:petropal/features/news/presentation/bloc/industry_news_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_bloc.dart';
import 'core/di/injection_container.dart' as di;
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/profile/presentation/bloc/rating_bloc.dart';
import 'features/profile/presentation/bloc/follow_bloc.dart';
import 'features/discover/presentation/bloc/discover_bloc.dart';
import 'features/post/presentation/bloc/post_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const PetropalRoot());
}

/// Root app widget with BLoC providers
class PetropalRoot extends StatelessWidget {
  const PetropalRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Authentication BLoC
        BlocProvider<AuthBloc>(
          create: (context) => di.sl<AuthBloc>()..add(const AuthStarted()),
        ),
        // Profile BLoCs - Make them available at app level
        BlocProvider<ProfileBloc>(
          create: (context) => di.sl<ProfileBloc>(),
        ),
        BlocProvider<RatingBloc>(
          create: (context) => di.sl<RatingBloc>(),
        ),
        BlocProvider<FollowBloc>(
          create: (context) => di.sl<FollowBloc>(),
        ),
        // Discover BLoC
        BlocProvider<DiscoverBloc>(
          create: (context) =>
              di.sl<DiscoverBloc>()..add(GetFeaturedUsersEvent()),
        ),
        // Provide PostBloc at root level
        BlocProvider<PostBloc>(
          create: (context) => di.sl<PostBloc>(),
        ),
        BlocProvider<PostInteractionBloc>(
            create: (context) => di.sl<PostInteractionBloc>()),

        BlocProvider<AdEventBloc>(
          create: (_) => di.sl<AdEventBloc>(),
        ),
      ],
      child: const PetropalApp(),
    );
  }
}
