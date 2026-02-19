import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';

import 'package:riden_user_app/Core/Mock/mock_aware_booking_data_source.dart';
import 'package:riden_user_app/Core/Mock/mock_aware_home_data_source.dart';
import 'package:riden_user_app/Core/Mock/mock_aware_map_data_source.dart';
import 'package:riden_user_app/Core/Services/location_service.dart';
import 'package:riden_user_app/Core/Services/osm_geocoding_service.dart';
import 'package:riden_user_app/Core/Services/osrm_routing_service.dart';
import 'package:riden_user_app/Features/Auth/Data/Datasources/auth_remote_data_source.dart';
import 'package:riden_user_app/Features/Auth/Data/Repositories/auth_repository.dart';
import 'package:riden_user_app/Features/Auth/Domain/Repositories/i_auth_repository.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/change_email_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/change_phone_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/login_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/resend_otp_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/sign_up_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/social_login_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/user_authenticate_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/verify_otp_use_case.dart';
import 'package:riden_user_app/Features/Vehicle/Data/Datasources/vehicle_remote_data_source.dart';
import 'package:riden_user_app/Features/Vehicle/Data/Repositories/vehicle_repository.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Repositories/i_vehicle_repository.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Usecases/get_categories_use_case.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Usecases/get_item_price_use_case.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Usecases/book_ride_use_case.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Usecases/update_ride_status_use_case.dart';
import 'package:riden_user_app/Features/Profile/Data/Datasources/profile_remote_data_source.dart';
import 'package:riden_user_app/Features/Profile/Data/Repositories/profile_repository.dart';
import 'package:riden_user_app/Features/Profile/Domain/Repositories/i_profile_repository.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/edit_profile_use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/delete_account_use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/upload_image_use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/get_static_page_use_case.dart';
import 'package:riden_user_app/Features/Sos/Data/Datasources/sos_remote_data_source.dart';
import 'package:riden_user_app/Features/Sos/Data/Repositories/sos_repository.dart';
import 'package:riden_user_app/Features/Sos/Domain/Repositories/i_sos_repository.dart';
import 'package:riden_user_app/Features/Sos/Domain/Usecases/get_sos_use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/get_general_settings_use_case.dart';
import 'package:riden_user_app/Features/Payment/Data/Datasources/payment_remote_data_source.dart';
import 'package:riden_user_app/Features/Payment/Data/Repositories/payment_repository.dart';
import 'package:riden_user_app/Features/Payment/Domain/Repositories/i_payment_repository.dart';
import 'package:riden_user_app/Features/Payment/Domain/Usecases/update_payment_use_case.dart';
import 'package:riden_user_app/Features/Payment/Domain/Usecases/apply_coupon_use_case.dart';
import 'package:riden_user_app/Features/Review/Data/Datasources/review_remote_data_source.dart';
import 'package:riden_user_app/Features/Review/Data/Repositories/review_repository.dart';
import 'package:riden_user_app/Features/Review/Domain/Repositories/i_review_repository.dart';
import 'package:riden_user_app/Features/Review/Domain/Usecases/submit_review_use_case.dart';
import 'package:riden_user_app/Features/History/Data/Datasources/history_remote_data_source.dart';
import 'package:riden_user_app/Features/History/Data/Repositories/history_repository.dart';
import 'package:riden_user_app/Features/History/Domain/Repositories/i_history_repository.dart';
import 'package:riden_user_app/Features/History/Domain/Usecases/get_history_use_case.dart';
import 'package:riden_user_app/Features/Notifications/Data/Datasources/notification_remote_data_source.dart';
import 'package:riden_user_app/Features/Notifications/Data/Repositories/notification_repository.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Repositories/i_notification_repository.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Usecases/get_notifications_use_case.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Usecases/mark_notification_read_use_case.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Usecases/mark_all_notifications_read_use_case.dart';
import 'package:riden_user_app/Features/Booking/Data/Repositories/booking_repository.dart';
import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';
import 'package:riden_user_app/Features/Booking/Domain/Usecases/check_ride_status_use_case.dart';
import 'package:riden_user_app/Features/Booking/Domain/Usecases/send_ride_request_use_case.dart';
import 'package:riden_user_app/Features/Booking/Domain/Usecases/update_ride_parameters_use_case.dart';
import 'package:riden_user_app/Features/Booking/Domain/Usecases/watch_ride_status_use_case.dart';
import 'package:riden_user_app/Features/Home/Data/Datasources/home_remote_data_source.dart';
import 'package:riden_user_app/Features/Home/Data/Repositories/home_repository.dart';
import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';
import 'package:riden_user_app/Features/Home/Domain/Usecases/get_nearby_drivers_use_case.dart';
import 'package:riden_user_app/Features/Home/Domain/Usecases/get_route_directions_use_case.dart';
import 'package:riden_user_app/Features/Home/Domain/Usecases/reverse_geocode_use_case.dart';
import 'package:riden_user_app/Features/Map/Data/Repositories/map_repository.dart';
import 'package:riden_user_app/Features/Map/Domain/Repositories/i_map_repository.dart';
import 'package:riden_user_app/Features/Map/Domain/Usecases/get_driver_details_use_case.dart';
import 'package:riden_user_app/Features/Map/Domain/Usecases/update_map_ride_request_use_case.dart';
import 'package:riden_user_app/Features/Map/Domain/Usecases/watch_driver_location_use_case.dart';
import 'package:riden_user_app/Core/Mock/mock_api_client.dart';
import 'package:riden_user_app/Core/Network/api_client.dart';
import 'package:riden_user_app/Core/Network/i_api_client.dart';
import 'package:riden_user_app/Core/Network/session_expiry_handler.dart';
import 'package:riden_user_app/Core/Network/token_service.dart';
import 'package:riden_user_app/Core/Security/device_security_service.dart';
import 'package:riden_user_app/Core/Services/dio_client.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ---------------------------------------------------------------------------
  // Core infrastructure
  // ---------------------------------------------------------------------------

  // Storage — wraps the already-opened Hive boxes.
  sl.registerLazySingleton<StorageService>(() => StorageService(
        appBox: Hive.box('appBox'),
        lanBox: Hive.box('lanBox'),
      ));

  // Session — single source of truth for auth state.
  sl.registerLazySingleton<SessionManager>(
      () => SessionManager(sl<StorageService>()));

  // Token generation (uses http package, intentionally bypasses Dio).
  sl.registerLazySingleton<TokenService>(() => TokenService(
        storage: sl<StorageService>(),
        getUserToken: () => sl<SessionManager>().userToken,
      ));

  // Dio HTTP client.
  sl.registerLazySingleton<DioClient>(() => DioClient());

  // ApiClient — typed HTTP layer replacing global httpPost/httpGet.
  sl.registerLazySingleton<ApiClient>(() =>
      ApiClient(sl<DioClient>(), sl<SessionManager>(), sl<TokenService>()));

  // MockApiClient — wraps ApiClient with partial mocking support.
  // Auth endpoints pass through to real API, others return mock data when enabled.
  sl.registerLazySingleton<MockApiClient>(() => MockApiClient(sl<ApiClient>()));

  // IApiClient — interface used by all non-auth data sources.
  // Points to MockApiClient for partial mocking support.
  sl.registerLazySingleton<IApiClient>(() => sl<MockApiClient>());

  // Security
  sl.registerLazySingleton<DeviceSecurityService>(
      () => DeviceSecurityService());

  // ---------------------------------------------------------------------------
  // Auth feature
  // ---------------------------------------------------------------------------

  // Data source
  sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(sl<ApiClient>()));

  // Repository
  sl.registerLazySingleton<IAuthRepository>(
      () => AuthRepository(sl<AuthRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl<IAuthRepository>()));
  sl.registerLazySingleton(() => SignUpUseCase(sl<IAuthRepository>()));
  sl.registerLazySingleton(() => VerifyOtpUseCase(sl<IAuthRepository>()));
  sl.registerLazySingleton(
      () => UserAuthenticateUseCase(sl<IAuthRepository>()));
  sl.registerLazySingleton(() => SocialLoginUseCase(sl<IAuthRepository>()));
  sl.registerLazySingleton(() => ChangeEmailUseCase(sl<IAuthRepository>()));
  sl.registerLazySingleton(
      () => ConfirmEmailChangeUseCase(sl<IAuthRepository>()));
  sl.registerLazySingleton(() => ResendEmailOtpUseCase(sl<IAuthRepository>()));
  sl.registerLazySingleton(() => ChangePhoneUseCase(sl<IAuthRepository>()));
  sl.registerLazySingleton(
      () => ConfirmPhoneChangeUseCase(sl<IAuthRepository>()));
  sl.registerLazySingleton(() => ResendOtpUseCase(sl<IAuthRepository>()));

  // ---------------------------------------------------------------------------
  // Vehicle feature
  // ---------------------------------------------------------------------------

  // Data source (uses IApiClient for offline testing support)
  sl.registerLazySingleton<VehicleRemoteDataSource>(
      () => VehicleRemoteDataSource(sl<IApiClient>()));

  // Repository
  sl.registerLazySingleton<IVehicleRepository>(
      () => VehicleRepository(sl<VehicleRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(
      () => GetCategoriesUseCase(sl<IVehicleRepository>()));
  sl.registerLazySingleton(() => GetItemPriceUseCase(sl<IVehicleRepository>()));
  sl.registerLazySingleton(() => BookRideUseCase(sl<IVehicleRepository>()));
  sl.registerLazySingleton(
      () => UpdateRideStatusUseCase(sl<IVehicleRepository>()));

  // ---------------------------------------------------------------------------
  // Profile feature
  // ---------------------------------------------------------------------------

  // Data source (uses IApiClient for offline testing support)
  sl.registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSource(sl<IApiClient>()));

  // Repository
  sl.registerLazySingleton<IProfileRepository>(
      () => ProfileRepository(sl<ProfileRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(() => EditProfileUseCase(sl<IProfileRepository>()));
  sl.registerLazySingleton(
      () => DeleteAccountUseCase(sl<IProfileRepository>()));
  sl.registerLazySingleton(() => UploadImageUseCase(sl<IProfileRepository>()));
  sl.registerLazySingleton(
      () => GetStaticPageUseCase(sl<IProfileRepository>()));
  sl.registerLazySingleton(
      () => GetGeneralSettingsUseCase(sl<IProfileRepository>()));

  // ---------------------------------------------------------------------------
  // SOS feature
  // ---------------------------------------------------------------------------

  // Data source (uses IApiClient for offline testing support)
  sl.registerLazySingleton<SosRemoteDataSource>(
      () => SosRemoteDataSource(sl<IApiClient>()));

  // Repository
  sl.registerLazySingleton<ISosRepository>(
      () => SosRepository(sl<SosRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(() => GetSosUseCase(sl<ISosRepository>()));

  // ---------------------------------------------------------------------------
  // Payment feature
  // ---------------------------------------------------------------------------

  // Data source (uses IApiClient for offline testing support)
  sl.registerLazySingleton<PaymentRemoteDataSource>(
      () => PaymentRemoteDataSource(sl<IApiClient>()));

  // Repository
  sl.registerLazySingleton<IPaymentRepository>(
      () => PaymentRepository(sl<PaymentRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(
      () => UpdatePaymentUseCase(sl<IPaymentRepository>()));
  sl.registerLazySingleton(() => ApplyCouponUseCase(sl<IPaymentRepository>()));

  // ---------------------------------------------------------------------------
  // Review feature
  // ---------------------------------------------------------------------------

  // Data source (uses IApiClient for offline testing support)
  sl.registerLazySingleton<ReviewRemoteDataSource>(
      () => ReviewRemoteDataSource(sl<IApiClient>()));

  // Repository
  sl.registerLazySingleton<IReviewRepository>(
      () => ReviewRepository(sl<ReviewRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(() => SubmitReviewUseCase(sl<IReviewRepository>()));

  // ---------------------------------------------------------------------------
  // History feature
  // ---------------------------------------------------------------------------

  // Data source (uses IApiClient for offline testing support)
  sl.registerLazySingleton<HistoryRemoteDataSource>(
      () => HistoryRemoteDataSource(sl<IApiClient>()));

  // Repository
  sl.registerLazySingleton<IHistoryRepository>(
      () => HistoryRepository(sl<HistoryRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(() => GetHistoryUseCase(sl<IHistoryRepository>()));

  // ---------------------------------------------------------------------------
  // Notifications feature
  // ---------------------------------------------------------------------------

  // Data source (uses IApiClient for offline testing support)
  sl.registerLazySingleton<NotificationRemoteDataSource>(
      () => NotificationRemoteDataSource(sl<IApiClient>()));

  // Repository
  sl.registerLazySingleton<INotificationRepository>(
      () => NotificationRepository(sl<NotificationRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(
      () => GetNotificationsUseCase(sl<INotificationRepository>()));
  sl.registerLazySingleton(
      () => MarkNotificationReadUseCase(sl<INotificationRepository>()));
  sl.registerLazySingleton(
      () => MarkAllNotificationsReadUseCase(sl<INotificationRepository>()));

  // ---------------------------------------------------------------------------
  // Booking feature
  // ---------------------------------------------------------------------------

  // Data source - uses MockAwareBookingDataSource for mock/real switching
  sl.registerLazySingleton<MockAwareBookingDataSource>(
      () => MockAwareBookingDataSource());

  // Repository
  sl.registerLazySingleton<IBookingRepository>(
      () => BookingRepository(sl<MockAwareBookingDataSource>()));

  // Use cases
  sl.registerLazySingleton(
      () => SendRideRequestUseCase(sl<IBookingRepository>()));
  sl.registerLazySingleton(
      () => CheckRideStatusUseCase(sl<IBookingRepository>()));
  sl.registerLazySingleton(
      () => WatchRideStatusUseCase(sl<IBookingRepository>()));
  sl.registerLazySingleton(
      () => UpdateRideParametersUseCase(sl<IBookingRepository>()));

  // ---------------------------------------------------------------------------
  // Home feature
  // ---------------------------------------------------------------------------

  // Data sources - uses MockAwareHomeDataSource for mock/real switching
  sl.registerLazySingleton<MockAwareHomeDataSource>(
      () => MockAwareHomeDataSource());
      sl.registerLazySingleton<GeolocatorPlatform>(() => GeolocatorPlatform.instance);
      sl.registerLazySingleton<LocationService>(() => LocationService());
  sl.registerLazySingleton<OsmGeocodingService>(() => OsmGeocodingService());
  sl.registerLazySingleton<OsrmRoutingService>(() => OsrmRoutingService());
  sl.registerLazySingleton<HomeRemoteDataSource>(() => HomeRemoteDataSource());

  sl.registerLazySingleton<IHomeRepository>(
    () => HomeRepositoryImpl(
      geocoding: sl<OsmGeocodingService>(),
      routing: sl<OsrmRoutingService>(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(
      () => GetNearbyDriversUseCase(sl<IHomeRepository>()));
  sl.registerLazySingleton(
      () => GetRouteDirectionsUseCase(sl<IHomeRepository>()));
  sl.registerLazySingleton(() => ReverseGeocodeUseCase(sl<IHomeRepository>()));

  // ---------------------------------------------------------------------------
  // Map feature
  // ---------------------------------------------------------------------------

  // Data source - uses MockAwareMapDataSource for mock/real switching
  sl.registerLazySingleton<MockAwareMapDataSource>(
      () => MockAwareMapDataSource());

  // Repository
  sl.registerLazySingleton<IMapRepository>(
      () => MapRepository(sl<MockAwareMapDataSource>()));

  // Use cases
  sl.registerLazySingleton(() => GetDriverDetailsUseCase(sl<IMapRepository>()));
  sl.registerLazySingleton(
      () => WatchDriverLocationUseCase(sl<IMapRepository>()));
  sl.registerLazySingleton(
      () => UpdateMapRideRequestUseCase(sl<IMapRepository>()));
}

/// Register the [SessionExpiryHandler] implementation.
/// Called from `main.dart` after the navigator key is available.
void registerSessionExpiryHandler(SessionExpiryHandler handler) {
  if (!sl.isRegistered<SessionExpiryHandler>()) {
    sl.registerLazySingleton<SessionExpiryHandler>(() => handler);
  }
}
