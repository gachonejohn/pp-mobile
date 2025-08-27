import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  // Auth endpoints
  @POST('/auth/login')
  Future<HttpResponse> login(@Body() Map<String, dynamic> loginData);

  @POST('/auth/register')
  Future<HttpResponse> register(@Body() Map<String, dynamic> registerData);

  @POST('/auth/verify-otp')
  Future<HttpResponse> verifyOtp(@Body() Map<String, dynamic> otpData);

  // User endpoints
  @GET('/user/profile')
  Future<HttpResponse> getUserProfile();

  @PUT('/user/profile')
  Future<HttpResponse> updateUserProfile(@Body() Map<String, dynamic> profileData);

  // Search endpoints
  @GET('/search/products')
  Future<HttpResponse> searchProducts({
    @Query('q') String? query,
    @Query('fuel_type') String? fuelType,
    @Query('availability') String? availability,
    @Query('location') String? location,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET('/search/suppliers')
  Future<HttpResponse> searchSuppliers({
    @Query('q') String? query,
    @Query('location') String? location,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  // Feed endpoints
  @GET('/feed')
  Future<HttpResponse> getFeed({
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @POST('/feed/post')
  Future<HttpResponse> createPost(@Body() Map<String, dynamic> postData);

  @POST('/feed/like/{postId}')
  Future<HttpResponse> likePost(@Path('postId') String postId);

  @DELETE('/feed/like/{postId}')
  Future<HttpResponse> unlikePost(@Path('postId') String postId);

  // Suppliers endpoints
  @GET('/suppliers/featured')
  Future<HttpResponse> getFeaturedSuppliers();

  @GET('/suppliers/{supplierId}')
  Future<HttpResponse> getSupplierDetails(@Path('supplierId') String supplierId);

  @POST('/suppliers/{supplierId}/follow')
  Future<HttpResponse> followSupplier(@Path('supplierId') String supplierId);

  @DELETE('/suppliers/{supplierId}/follow')
  Future<HttpResponse> unfollowSupplier(@Path('supplierId') String supplierId);

  // Ratings endpoints
  @POST('/ratings')
  Future<HttpResponse> submitRating(@Body() Map<String, dynamic> ratingData);

  @GET('/ratings/{supplierId}')
  Future<HttpResponse> getSupplierRatings(@Path('supplierId') String supplierId);

  // Messages endpoints
  @GET('/messages')
  Future<HttpResponse> getMessages();

  @POST('/messages')
  Future<HttpResponse> sendMessage(@Body() Map<String, dynamic> messageData);

  @GET('/messages/{conversationId}')
  Future<HttpResponse> getConversation(@Path('conversationId') String conversationId);

  // Notifications endpoints
  @GET('/notifications')
  Future<HttpResponse> getNotifications();

  @PUT('/notifications/{notificationId}/read')
  Future<HttpResponse> markNotificationAsRead(@Path('notificationId') String notificationId);

  // News endpoints
  @GET('/news')
  Future<HttpResponse> getIndustryNews({
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  // Events endpoints
  @GET('/events')
  Future<HttpResponse> getUpcomingEvents();
}