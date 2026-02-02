import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/domain/repositories/i_auth_repository.dart';
import '../../features/auth/domain/usecases/change_email_use_case.dart';
import '../../features/auth/domain/usecases/change_phone_use_case.dart';
import '../../features/auth/domain/usecases/login_use_case.dart';
import '../../features/auth/domain/usecases/resend_otp_use_case.dart';
import '../../features/auth/domain/usecases/sign_up_use_case.dart';
import '../../features/auth/domain/usecases/social_login_use_case.dart';
import '../../features/auth/domain/usecases/user_authenticate_use_case.dart';
import '../../features/auth/domain/usecases/verify_otp_use_case.dart';
import '../../features/vehicle/data/datasources/vehicle_remote_data_source.dart';
import '../../features/vehicle/data/repositories/vehicle_repository.dart';
import '../../features/vehicle/domain/repositories/i_vehicle_repository.dart';
import '../../features/vehicle/domain/usecases/get_categories_use_case.dart';
import '../../features/vehicle/domain/usecases/get_item_price_use_case.dart';
import '../../features/vehicle/domain/usecases/book_ride_use_case.dart';
import '../../features/vehicle/domain/usecases/update_ride_status_use_case.dart';
import '../../features/profile/data/datasources/profile_remote_data_source.dart';
import '../../features/profile/data/repositories/profile_repository.dart';
import '../../features/profile/domain/repositories/i_profile_repository.dart';
import '../../features/profile/domain/usecases/edit_profile_use_case.dart';
import '../../features/profile/domain/usecases/delete_account_use_case.dart';
import '../../features/profile/domain/usecases/upload_image_use_case.dart';
import '../../features/profile/domain/usecases/get_static_page_use_case.dart';
import '../../features/sos/data/datasources/sos_remote_data_source.dart';
import '../../features/sos/data/repositories/sos_repository.dart';
import '../../features/sos/domain/repositories/i_sos_repository.dart';
import '../../features/sos/domain/usecases/get_sos_use_case.dart';
import '../../features/profile/domain/usecases/get_general_settings_use_case.dart';
import '../../features/payment/data/datasources/payment_remote_data_source.dart';
import '../../features/payment/data/repositories/payment_repository.dart';
import '../../features/payment/domain/repositories/i_payment_repository.dart';
import '../../features/payment/domain/usecases/update_payment_use_case.dart';
import '../../features/payment/domain/usecases/apply_coupon_use_case.dart';
import '../../features/review/data/datasources/review_remote_data_source.dart';
import '../../features/review/data/repositories/review_repository.dart';
import '../../features/review/domain/repositories/i_review_repository.dart';
import '../../features/review/domain/usecases/submit_review_use_case.dart';
import '../../features/history/data/datasources/history_remote_data_source.dart';
import '../../features/history/data/repositories/history_repository.dart';
import '../../features/history/domain/repositories/i_history_repository.dart';
import '../../features/history/domain/usecases/get_history_use_case.dart';
import '../../features/booking/data/datasources/booking_firebase_data_source.dart';
import '../../features/booking/data/repositories/booking_repository.dart';
import '../../features/booking/domain/repositories/i_booking_repository.dart';
import '../../features/home/data/datasources/home_firebase_data_source.dart';
import '../../features/home/data/datasources/home_remote_data_source.dart';
import '../../features/home/data/repositories/home_repository.dart';
import '../../features/home/domain/repositories/i_home_repository.dart';
import '../../features/map/data/datasources/map_firebase_data_source.dart';
import '../../features/map/data/repositories/map_repository.dart';
import '../../features/map/domain/repositories/i_map_repository.dart';
import '../network/api_client.dart';
import '../network/session_expiry_handler.dart';
import '../network/token_service.dart';
import '../security/device_security_service.dart';
import '../services/dio_client.dart';
import '../session/session_manager.dart';
import '../storage/storage_service.dart';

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
  sl.registerLazySingleton<ApiClient>(
      () => ApiClient(sl<DioClient>(), sl<SessionManager>(), sl<TokenService>()));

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

  // Data source
  sl.registerLazySingleton<VehicleRemoteDataSource>(
      () => VehicleRemoteDataSource(sl<ApiClient>()));

  // Repository
  sl.registerLazySingleton<IVehicleRepository>(
      () => VehicleRepository(sl<VehicleRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(
      () => GetCategoriesUseCase(sl<IVehicleRepository>()));
  sl.registerLazySingleton(
      () => GetItemPriceUseCase(sl<IVehicleRepository>()));
  sl.registerLazySingleton(() => BookRideUseCase(sl<IVehicleRepository>()));
  sl.registerLazySingleton(
      () => UpdateRideStatusUseCase(sl<IVehicleRepository>()));

  // ---------------------------------------------------------------------------
  // Profile feature
  // ---------------------------------------------------------------------------

  // Data source
  sl.registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSource(sl<ApiClient>()));

  // Repository
  sl.registerLazySingleton<IProfileRepository>(
      () => ProfileRepository(sl<ProfileRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(() => EditProfileUseCase(sl<IProfileRepository>()));
  sl.registerLazySingleton(
      () => DeleteAccountUseCase(sl<IProfileRepository>()));
  sl.registerLazySingleton(
      () => UploadImageUseCase(sl<IProfileRepository>()));
  sl.registerLazySingleton(
      () => GetStaticPageUseCase(sl<IProfileRepository>()));
  sl.registerLazySingleton(
      () => GetGeneralSettingsUseCase(sl<IProfileRepository>()));

  // ---------------------------------------------------------------------------
  // SOS feature
  // ---------------------------------------------------------------------------

  // Data source
  sl.registerLazySingleton<SosRemoteDataSource>(
      () => SosRemoteDataSource(sl<ApiClient>()));

  // Repository
  sl.registerLazySingleton<ISosRepository>(
      () => SosRepository(sl<SosRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(() => GetSosUseCase(sl<ISosRepository>()));

  // ---------------------------------------------------------------------------
  // Payment feature
  // ---------------------------------------------------------------------------

  // Data source
  sl.registerLazySingleton<PaymentRemoteDataSource>(
      () => PaymentRemoteDataSource(sl<ApiClient>()));

  // Repository
  sl.registerLazySingleton<IPaymentRepository>(
      () => PaymentRepository(sl<PaymentRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(
      () => UpdatePaymentUseCase(sl<IPaymentRepository>()));
  sl.registerLazySingleton(
      () => ApplyCouponUseCase(sl<IPaymentRepository>()));

  // ---------------------------------------------------------------------------
  // Review feature
  // ---------------------------------------------------------------------------

  // Data source
  sl.registerLazySingleton<ReviewRemoteDataSource>(
      () => ReviewRemoteDataSource(sl<ApiClient>()));

  // Repository
  sl.registerLazySingleton<IReviewRepository>(
      () => ReviewRepository(sl<ReviewRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(
      () => SubmitReviewUseCase(sl<IReviewRepository>()));

  // ---------------------------------------------------------------------------
  // History feature
  // ---------------------------------------------------------------------------

  // Data source
  sl.registerLazySingleton<HistoryRemoteDataSource>(
      () => HistoryRemoteDataSource(sl<ApiClient>()));

  // Repository
  sl.registerLazySingleton<IHistoryRepository>(
      () => HistoryRepository(sl<HistoryRemoteDataSource>()));

  // Use cases
  sl.registerLazySingleton(
      () => GetHistoryUseCase(sl<IHistoryRepository>()));

  // ---------------------------------------------------------------------------
  // Booking feature
  // ---------------------------------------------------------------------------

  // Data source
  sl.registerLazySingleton<BookingFirebaseDataSource>(
      () => BookingFirebaseDataSource());

  // Repository
  sl.registerLazySingleton<IBookingRepository>(
      () => BookingRepository(sl<BookingFirebaseDataSource>()));

  // ---------------------------------------------------------------------------
  // Home feature
  // ---------------------------------------------------------------------------

  // Data sources
  sl.registerLazySingleton<HomeFirebaseDataSource>(
      () => HomeFirebaseDataSource());
  sl.registerLazySingleton<HomeRemoteDataSource>(
      () => HomeRemoteDataSource());

  // Repository
  sl.registerLazySingleton<IHomeRepository>(() => HomeRepository(
        sl<HomeFirebaseDataSource>(),
        sl<HomeRemoteDataSource>(),
      ));

  // ---------------------------------------------------------------------------
  // Map feature
  // ---------------------------------------------------------------------------

  // Data source
  sl.registerLazySingleton<MapFirebaseDataSource>(
      () => MapFirebaseDataSource());

  // Repository
  sl.registerLazySingleton<IMapRepository>(
      () => MapRepository(sl<MapFirebaseDataSource>()));
}

/// Register the [SessionExpiryHandler] implementation.
/// Called from `main.dart` after the navigator key is available.
void registerSessionExpiryHandler(SessionExpiryHandler handler) {
  if (!sl.isRegistered<SessionExpiryHandler>()) {
    sl.registerLazySingleton<SessionExpiryHandler>(() => handler);
  }
}
