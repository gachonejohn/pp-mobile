import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:petropal/core/network/dio_client.dart';
import 'package:petropal/core/constants/app_constants.dart';
import 'package:petropal/core/network/network_info.dart';
import 'package:petropal/core/services/auth_interceptor.dart';
import 'package:petropal/core/services/local_storage_service.dart';
import 'package:petropal/core/services/token_service.dart';
import 'package:petropal/features/ad_events/data/datasources/ad_event_remote_data_source.dart';
import 'package:petropal/features/ad_events/data/repositories/ad_event_repository_impl.dart';
import 'package:petropal/features/ad_events/presentation/bloc/ad_event_bloc.dart';
import 'package:petropal/features/ad_events/repositories/ad_event_repository.dart';
import 'package:petropal/features/messages/data/datasources/chat_remote_datasource.dart';
import 'package:petropal/features/messages/data/repositories/chat_repository.dart';
import 'package:petropal/features/messages/data/repositories/chat_repository_impl.dart';
import 'package:petropal/features/messages/domain/usecases/add_reaction.dart';
import 'package:petropal/features/messages/domain/usecases/get_conversation_by_id.dart';
import 'package:petropal/features/messages/domain/usecases/get_conversation_with_user.dart';
import 'package:petropal/features/messages/domain/usecases/get_conversations.dart';
import 'package:petropal/features/messages/domain/usecases/get_messages_in_conversation.dart';
import 'package:petropal/features/messages/domain/usecases/mark_messages_read.dart';
import 'package:petropal/features/messages/domain/usecases/send_message.dart';
import 'package:petropal/features/messages/domain/usecases/set_typing_status.dart';
import 'package:petropal/features/messages/domain/usecases/update_user_status.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_bloc.dart';
import 'package:petropal/features/news/data/datasources/news_remote_datasource.dart';
import 'package:petropal/features/news/data/repositories/news_repository_impl.dart';
import 'package:petropal/features/news/domain/repositories/news_repository.dart';
import 'package:petropal/features/news/domain/usecases/get_article_detail.dart';
import 'package:petropal/features/news/domain/usecases/get_articles.dart';
import 'package:petropal/features/news/domain/usecases/get_featured_articles.dart';
import 'package:petropal/features/news/presentation/bloc/industry_news_bloc.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository_impl.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import 'package:petropal/features/post/domain/usecases/get_categories.dart';
import 'package:petropal/features/post/domain/usecases/interaction/create_comment.dart';
import 'package:petropal/features/post/domain/usecases/interaction/delete_comment.dart';
import 'package:petropal/features/post/domain/usecases/interaction/get_post_analytics.dart';
import 'package:petropal/features/post/domain/usecases/interaction/get_post_comments.dart';
import 'package:petropal/features/post/domain/usecases/interaction/get_post_likes.dart';
import 'package:petropal/features/post/domain/usecases/interaction/get_post_share_analytics.dart';
import 'package:petropal/features/post/domain/usecases/interaction/get_post_stats.dart';
import 'package:petropal/features/post/domain/usecases/interaction/share_post.dart';
import 'package:petropal/features/post/domain/usecases/interaction/toggle_comment_like.dart';
import 'package:petropal/features/post/domain/usecases/interaction/toggle_post_like.dart';
import 'package:petropal/features/post/domain/usecases/interaction/update_comment.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_bloc.dart';
import 'package:petropal/features/profile/domain/usecases/check_follow_status.dart';
import 'package:petropal/features/profile/domain/usecases/upload_profile_assets_web.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

// Features - Auth
import 'package:petropal/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:petropal/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:petropal/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:petropal/features/auth/domain/repositories/auth_repository.dart';
import 'package:petropal/features/auth/domain/usecases/RequestPasswordResetUseCase.dart';
import 'package:petropal/features/auth/domain/usecases/auth_usecases.dart';
import 'package:petropal/features/auth/presentation/bloc/auth_bloc.dart';

// Features - Profile
import 'package:petropal/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:petropal/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:petropal/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:petropal/features/profile/domain/repositories/profile_repository.dart';
import 'package:petropal/features/profile/domain/usecases/get_profile.dart';
import 'package:petropal/features/profile/domain/usecases/update_profile.dart';
import 'package:petropal/features/profile/domain/usecases/get_profile_stats.dart';
import 'package:petropal/features/profile/domain/usecases/upload_profile_assets.dart';
import 'package:petropal/features/profile/domain/usecases/follow_user.dart';
import 'package:petropal/features/profile/domain/usecases/unfollow_user.dart';
import 'package:petropal/features/profile/domain/usecases/get_followers.dart';
import 'package:petropal/features/profile/domain/usecases/get_following.dart';
import 'package:petropal/features/profile/domain/usecases/get_ratings.dart';
import 'package:petropal/features/profile/domain/usecases/create_rating.dart';
import 'package:petropal/features/profile/domain/usecases/search_users.dart';
import 'package:petropal/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:petropal/features/profile/presentation/bloc/follow_bloc.dart';
import 'package:petropal/features/profile/presentation/bloc/rating_bloc.dart';

// Features - Post (NEW)
import 'package:petropal/features/post/data/datasources/post_remote_datasource.dart';
import 'package:petropal/features/post/data/repositories/post_repository_impl.dart';
import 'package:petropal/features/post/domain/usecases/get_posts.dart';
import 'package:petropal/features/post/domain/usecases/get_post_detail.dart';
import 'package:petropal/features/post/domain/usecases/create_post.dart';
import 'package:petropal/features/post/domain/usecases/update_post.dart';
import 'package:petropal/features/post/domain/usecases/delete_post.dart';
import 'package:petropal/features/post/domain/usecases/upload_images.dart';
import 'package:petropal/features/post/domain/usecases/delete_image.dart';
import 'package:petropal/features/post/domain/usecases/set_primary_image.dart';
import 'package:petropal/features/post/domain/usecases/get_my_posts.dart';
import 'package:petropal/features/post/presentation/bloc/post_bloc.dart';

// Features - Discover
import 'package:petropal/features/discover/data/repositories/discover_repository_impl.dart';
import 'package:petropal/features/discover/data/datasources/discover_local_datasource.dart';
import 'package:petropal/features/discover/domain/repositories/discover_repository.dart';
import 'package:petropal/features/discover/presentation/bloc/discover_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ===========================
  // Core Services and Network
  // ===========================

  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  sl.registerLazySingleton(() => const FlutterSecureStorage(
        aOptions: AndroidOptions(
          encryptedSharedPreferences: true,
        ),
        iOptions: IOSOptions(
          accessibility: KeychainAccessibility.first_unlock_this_device,
        ),
      ));

  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => Dio());

  // Services
  sl.registerLazySingleton<LocalStorageService>(
    () => LocalStorageServiceImpl(
      sharedPreferences: sl(),
      secureStorage: sl(),
    ),
  );

  sl.registerLazySingleton<TokenService>(
    () => TokenServiceImpl(localStorageService: sl()),
  );

  sl.registerLazySingleton<AuthInterceptor>(
    () => AuthInterceptor(tokenService: sl()),
  );

  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl()),
  );

  // Network - Create separate DioClient instances for different base URLs
  // Auth DioClient (uses /acc/api base URL)
  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      authInterceptor: sl(),
      baseUrl: AppConstants.authBaseUrl,
    ),
    instanceName: 'authDioClient',
  );

  // Profile DioClient (uses /acc base URL)
  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      authInterceptor: sl(),
      baseUrl: AppConstants.profilesBaseUrl,
    ),
    instanceName: 'profileDioClient',
  );

  // Post DioClient (uses /api/v1.0 base URL)   <<<< ADD THIS!
  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      authInterceptor: sl(),
      baseUrl: AppConstants.postsBaseUrl,
    ),
    instanceName: 'postDioClient',
  );

  // Default DioClient (for backwards compatibility)
  sl.registerLazySingleton<DioClient>(() => DioClient(authInterceptor: sl()));

  // ===========================
  // Features - Post (NEW)
  // ===========================

  // Data Source
  sl.registerLazySingleton<PostRemoteDataSource>(
    () => PostRemoteDataSourceImpl(
        dioClient: sl<DioClient>(instanceName: 'postDioClient')),
  );

  // Repository
  sl.registerLazySingleton<PostRepository>(
    () => PostRepositoryImpl(remoteDataSource: sl<PostRemoteDataSource>()),
  );

  // Use Cases
  sl.registerLazySingleton<GetPosts>(() => GetPosts(sl<PostRepository>()));
  sl.registerLazySingleton<GetPostDetail>(
      () => GetPostDetail(sl<PostRepository>()));
  sl.registerLazySingleton<CreatePost>(() => CreatePost(sl<PostRepository>()));
  sl.registerLazySingleton<UpdatePost>(() => UpdatePost(sl<PostRepository>()));
  sl.registerLazySingleton<DeletePost>(() => DeletePost(sl<PostRepository>()));
  sl.registerLazySingleton<UploadImages>(
      () => UploadImages(sl<PostRepository>()));
  sl.registerLazySingleton<DeleteImage>(
      () => DeleteImage(sl<PostRepository>()));
  sl.registerLazySingleton<SetPrimaryImage>(
      () => SetPrimaryImage(sl<PostRepository>()));
  sl.registerLazySingleton<GetCategories>(
      () => GetCategories(sl<PostRepository>()));
  sl.registerLazySingleton<GetMyPosts>(() => GetMyPosts(sl<PostRepository>()));

  // BLoC
  sl.registerFactory<PostBloc>(
    () => PostBloc(
      getPosts: sl<GetPosts>(),
      getPostDetail: sl<GetPostDetail>(),
      createPost: sl<CreatePost>(),
      updatePost: sl<UpdatePost>(),
      deletePost: sl<DeletePost>(),
      uploadImages: sl<UploadImages>(),
      deleteImage: sl<DeleteImage>(),
      setPrimaryImage: sl<SetPrimaryImage>(),
      getCategories: sl<GetCategories>(),
      getMyPosts: sl(),
      sharePost: sl<SharePost>(),
    ),
  );

  // ===========================
  // Features - Chat
  // ===========================

  // Chat DioClient (uses /api/v1.1 base URL)
  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      authInterceptor: sl(),
      baseUrl: AppConstants.chatBaseUrl,
    ),
    instanceName: 'chatDioClient',
  );

  // Data Source: Use the Dio from the chatDioClient!
  sl.registerLazySingleton<ChatRemoteDataSource>(() => ChatRemoteDataSourceImpl(
      sl<DioClient>(instanceName: 'chatDioClient').dio));

  // Repository: Register by TYPE!
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(remote: sl()),
  );

  // Use cases
  sl.registerLazySingleton<GetConversationById>(
    () => GetConversationById(sl()), // ChatRepository must be registered!
  );
  sl.registerLazySingleton(() => GetConversations(sl<ChatRepository>()));
  sl.registerLazySingleton(() => GetConversationWithUser(sl<ChatRepository>()));
  sl.registerLazySingleton(
      () => GetMessagesInConversation(sl<ChatRepository>()));
  sl.registerLazySingleton(() => SendMessage(sl<ChatRepository>()));
  sl.registerLazySingleton(() => MarkMessagesRead(sl<ChatRepository>()));
  sl.registerLazySingleton(() => AddReaction(sl<ChatRepository>()));
  sl.registerLazySingleton(() => SetTypingStatus(sl<ChatRepository>()));
  sl.registerLazySingleton(() => UpdateUserStatus(sl<ChatRepository>()));

  // Bloc: Register by TYPE!
  sl.registerFactory<MessengerBloc>(() => MessengerBloc(
        getConversationByIdUseCase: sl<GetConversationById>(), // <-- add this

        getConversationsUseCase: sl(),
        getConversationWithUserUseCase: sl(),
        getMessagesInConversationUseCase: sl(),
        sendMessageUseCase: sl(),
        markMessagesReadUseCase: sl(),
        addReactionUseCase: sl(),
        setTypingStatusUseCase: sl(),
        updateUserStatusUseCase: sl(),
      ));

  // News feature
  sl.registerLazySingleton<NewsRemoteDataSource>(() => NewsRemoteDataSourceImpl(
        dio: Dio(BaseOptions(baseUrl: AppConstants.newsBaseUrl)),
      ));

  sl.registerLazySingleton<NewsRepository>(
      () => NewsRepositoryImpl(sl<NewsRemoteDataSource>()));

  sl.registerLazySingleton<GetFeaturedArticles>(
      () => GetFeaturedArticles(sl<NewsRepository>()));
  sl.registerLazySingleton<GetArticles>(
      () => GetArticles(sl<NewsRepository>()));
  sl.registerLazySingleton<GetArticleDetail>(
      () => GetArticleDetail(sl<NewsRepository>()));

  sl.registerFactory<IndustryNewsBloc>(() => IndustryNewsBloc(
        getFeaturedArticles: sl<GetFeaturedArticles>(),
        getArticles: sl<GetArticles>(),
        getArticleDetail: sl<GetArticleDetail>(),
      ));

//upcoming events

  // Register Dio for Ad Events
  sl.registerLazySingleton<AdEventRemoteDataSource>(() =>
      AdEventRemoteDataSourceImpl(sl<Dio>(), AppConstants.adEventBaseUrl));
  sl.registerLazySingleton<AdEventRepository>(
      () => AdEventRepositoryImpl(sl<AdEventRemoteDataSource>()));
  sl.registerFactory(() => AdEventBloc(sl<AdEventRepository>()));

  // ===========================
  // Features - Post Interactions
  // ===========================

  // Repository
  sl.registerLazySingleton<PostInteractionRepository>(
    () => PostInteractionRepositoryImpl(
      remote: sl<PostRemoteDataSource>(),
      dioClient: sl<DioClient>(instanceName: 'postDioClient'),
      remoteDataSource: sl<PostRemoteDataSource>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<TogglePostLike>(
      () => TogglePostLike(sl<PostInteractionRepository>()));
  sl.registerLazySingleton<GetPostLikes>(
      () => GetPostLikes(sl<PostInteractionRepository>()));
  sl.registerLazySingleton<GetPostComments>(
      () => GetPostComments(sl<PostInteractionRepository>()));
  sl.registerLazySingleton<CreateComment>(
      () => CreateComment(sl<PostInteractionRepository>()));
  sl.registerLazySingleton<ToggleCommentLike>(
      () => ToggleCommentLike(sl<PostInteractionRepository>()));
  sl.registerLazySingleton<UpdateComment>(
      () => UpdateComment(sl<PostInteractionRepository>()));
  sl.registerLazySingleton<DeleteComment>(
      () => DeleteComment(sl<PostInteractionRepository>()));
  sl.registerLazySingleton<GetPostStats>(
      () => GetPostStats(sl<PostInteractionRepository>()));
  sl.registerLazySingleton<GetPostAnalytics>(
      () => GetPostAnalytics(sl<PostInteractionRepository>()));
  sl.registerLazySingleton<SharePost>(
      () => SharePost(sl<PostInteractionRepository>()));
  // After other use case registrations
  sl.registerLazySingleton<GetPostShareAnalytics>(
    () => GetPostShareAnalytics(sl<PostInteractionRepository>()),
  );

  // BLoC
  sl.registerFactory<PostInteractionBloc>(
    () => PostInteractionBloc(
      togglePostLike: sl<TogglePostLike>(),
      getPostLikes: sl<GetPostLikes>(),
      getPostComments: sl<GetPostComments>(),
      createComment: sl<CreateComment>(),
      toggleCommentLike: sl<ToggleCommentLike>(),
      updateComment: sl<UpdateComment>(),
      deleteComment: sl<DeleteComment>(),
      getPostStats: sl<GetPostStats>(),
      getPostAnalytics: sl<GetPostAnalytics>(),
      sharePost: sl<SharePost>(),
      getPostShareAnalytics:
          sl(), // Add this line to provide the required argument
    ),
  );

  // ===========================
  // Features - Profile
  // ===========================

  // Data Sources
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(
        dioClient: sl<DioClient>(instanceName: 'profileDioClient')),
  );

  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(localStorageService: sl()),
  );

  // Repository
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: sl<ProfileRemoteDataSource>(),
      localDataSource: sl<ProfileLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<GetProfile>(
      () => GetProfile(sl<ProfileRepository>()));
  sl.registerLazySingleton<UpdateProfile>(
      () => UpdateProfile(sl<ProfileRepository>()));
  sl.registerLazySingleton<GetProfileStats>(
      () => GetProfileStats(sl<ProfileRepository>()));
  sl.registerLazySingleton<UploadProfileAssets>(
      () => UploadProfileAssets(sl<ProfileRepository>()));
  sl.registerLazySingleton<UploadProfileAssetsWeb>(
      () => UploadProfileAssetsWeb(sl<ProfileRepository>()));
  sl.registerLazySingleton<CheckFollowStatus>(
      () => CheckFollowStatus(sl<ProfileRepository>()));
  sl.registerLazySingleton<FollowUser>(
      () => FollowUser(sl<ProfileRepository>()));
  sl.registerLazySingleton<UnfollowUser>(
      () => UnfollowUser(sl<ProfileRepository>()));
  sl.registerLazySingleton<GetFollowers>(
      () => GetFollowers(sl<ProfileRepository>()));
  sl.registerLazySingleton<GetFollowing>(
      () => GetFollowing(sl<ProfileRepository>()));
  sl.registerLazySingleton<GetRatings>(
      () => GetRatings(sl<ProfileRepository>()));
  sl.registerLazySingleton<CreateRating>(
      () => CreateRating(sl<ProfileRepository>()));
  sl.registerLazySingleton<SearchUsers>(
      () => SearchUsers(sl<ProfileRepository>()));

  // BLoCs
  sl.registerFactory<ProfileBloc>(
    () => ProfileBloc(
      uploadProfileAssetsWeb: sl<UploadProfileAssetsWeb>(),
      getProfile: sl<GetProfile>(),
      updateProfile: sl<UpdateProfile>(),
      getProfileStats: sl<GetProfileStats>(),
      uploadProfileAssets: sl<UploadProfileAssets>(),
    ),
  );

  sl.registerFactory<FollowBloc>(
    () => FollowBloc(
      followUser: sl<FollowUser>(),
      unfollowUser: sl<UnfollowUser>(),
      getFollowers: sl<GetFollowers>(),
      getFollowing: sl<GetFollowing>(),
      checkFollowStatus: sl<CheckFollowStatus>(),
    ),
  );

  sl.registerFactory<RatingBloc>(
    () => RatingBloc(
      getRatings: sl<GetRatings>(),
      createRating: sl<CreateRating>(),
    ),
  );

  // ===========================
  // Features - Discover
  // ===========================

  // Data Sources
  sl.registerLazySingleton<DiscoverLocalDataSource>(
    () => DiscoverLocalDataSourceImpl(localStorageService: sl()),
  );

  // Repository
  sl.registerLazySingleton<DiscoverRepository>(
    () => DiscoverRepositoryImpl(
      remoteDataSource: sl<ProfileRemoteDataSource>(),
      localDataSource: sl<DiscoverLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  // BLoC
  sl.registerFactory<DiscoverBloc>(
    () => DiscoverBloc(
      discoverRepository: sl<DiscoverRepository>(),
      searchUsers: sl<SearchUsers>(),
    ),
  );

  // ===========================
  // Features - Authentication
  // ===========================

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
        dioClient: sl<DioClient>(instanceName: 'authDioClient')),
  );

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      localStorageService: sl<LocalStorageService>(),
      tokenService: sl<TokenService>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      localDataSource: sl<AuthLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<LoginUseCase>(
      () => LoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<RegisterUseCase>(
      () => RegisterUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<VerifyOtpUseCase>(
      () => VerifyOtpUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<ResendOtpUseCase>(
      () => ResendOtpUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<LogoutUseCase>(
      () => LogoutUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<CheckAuthStatusUseCase>(
      () => CheckAuthStatusUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<AutoLoginUseCase>(
      () => AutoLoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<RefreshTokenUseCase>(
      () => RefreshTokenUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<ChangePasswordUseCase>(
      () => ChangePasswordUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<RequestPasswordResetUseCase>(
      () => RequestPasswordResetUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<VerifyPasswordResetOtpUseCase>(
      () => VerifyPasswordResetOtpUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<ConfirmPasswordResetUseCase>(
      () => ConfirmPasswordResetUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<ResendPasswordResetOtpUseCase>(
      () => ResendPasswordResetOtpUseCase(sl<AuthRepository>()));

  // BLoC
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: sl<LoginUseCase>(),
      registerUseCase: sl<RegisterUseCase>(),
      verifyOtpUseCase: sl<VerifyOtpUseCase>(),
      resendOtpUseCase: sl<ResendOtpUseCase>(),
      logoutUseCase: sl<LogoutUseCase>(),
      checkAuthStatusUseCase: sl<CheckAuthStatusUseCase>(),
      autoLoginUseCase: sl<AutoLoginUseCase>(),
      refreshTokenUseCase: sl<RefreshTokenUseCase>(),
      changePasswordUseCase: sl<ChangePasswordUseCase>(),
      requestPasswordResetUseCase: sl<RequestPasswordResetUseCase>(),
      verifyPasswordResetOtpUseCase: sl<VerifyPasswordResetOtpUseCase>(),
      confirmPasswordResetUseCase: sl<ConfirmPasswordResetUseCase>(),
      resendPasswordResetOtpUseCase: sl<ResendPasswordResetOtpUseCase>(),
    ),
  );
}
