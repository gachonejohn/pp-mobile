import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/features/home/presentation/widgets/CustomAppBar.dart';
import 'package:petropal/features/home/presentation/widgets/custom_bottom_nav.dart';
import 'package:petropal/features/post/presentation/bloc/post_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/post_event.dart';
import 'package:petropal/features/post/presentation/bloc/post_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../widgets/feed_post.dart';

// Import the global RouteObserver
import 'package:petropal/app.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> with RouteAware {
  bool _hasLoadedOnce = false;

  @override
  void initState() {
    super.initState();
    //debugPrint('FeedPage: initState');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasLoadedOnce) {
        //debugPrint('FeedPage: initState - FetchPosts dispatched');
        BlocProvider.of<PostBloc>(context).add(const FetchPosts());
        _hasLoadedOnce = true;
      }
    });
  }

  @override
void didChangeDependencies() {
  super.didChangeDependencies();
  //debugPrint('FeedPage: didChangeDependencies');
  routeObserver.subscribe(this, ModalRoute.of(context)! as PageRoute);

  // Fix: If coming back from detail and stuck in PostDetailLoaded, reset
  final state = BlocProvider.of<PostBloc>(context).state;
  if (state is PostDetailLoaded) {
   // debugPrint('FeedPage: didChangeDependencies - Fix: Was PostDetailLoaded, dispatching FetchPosts');
    BlocProvider.of<PostBloc>(context).add(const FetchPosts());
  }
}

  @override
  void dispose() {
    //debugPrint('FeedPage: dispose');
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
   // debugPrint('FeedPage: didPopNext fired - will dispatch FetchPosts');
    BlocProvider.of<PostBloc>(context).add(const FetchPosts());
    super.didPopNext();
  }

  @override
  Widget build(BuildContext context) {
   // debugPrint('FeedPage: build');
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: const CustomAppBar(),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<PostBloc, PostState>(
              builder: (context, state) {
                //debugPrint('FeedPage: BlocBuilder state = ${state.runtimeType}');
                if (state is PostLoading) {
                  //debugPrint('FeedPage: BlocBuilder - PostLoading');
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is PostListLoaded) {
                  //debugPrint('FeedPage: BlocBuilder - PostListLoaded (${state.posts.length})');
                  final posts = state.posts;
                  if (posts.isEmpty) {
                    return const Center(
                      child: Text(
                        'No posts available.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: posts.length,
                    itemBuilder: (context, index) {
                      return FeedPost(post: posts[index]);
                    },
                  );
                }
                if (state is PostOperationFailure) {
                  return Center(
                      child: Text(state.error,
                          style: const TextStyle(color: Colors.red)));
                }
                // Fallback for debugging
                return Center(
                  child: Text(
                    'No data loaded (state: ${state.runtimeType})',
                    style: const TextStyle(color: Colors.orange),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
  currentIndex: 3,
  onTap: (_) {},
),
    );
  }
}