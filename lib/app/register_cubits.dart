import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/single_child_widget.dart';
import 'package:ride_on/core/di/injection_container.dart';
import 'package:ride_on/core/network/connectivity_cubit.dart';
import 'package:ride_on/core/session/session_manager.dart';
import 'package:ride_on/features/booking/domain/repositories/i_booking_repository.dart';
import 'package:ride_on/features/home/domain/repositories/i_home_repository.dart';
import 'package:ride_on/features/map/domain/repositories/i_map_repository.dart';
import 'package:ride_on/core/storage/storage_service.dart';
import 'package:ride_on/features/auth/domain/usecases/change_email_use_case.dart';
import 'package:ride_on/features/auth/domain/usecases/change_phone_use_case.dart';
import 'package:ride_on/features/auth/domain/usecases/login_use_case.dart';
import 'package:ride_on/features/auth/domain/usecases/resend_otp_use_case.dart';
import 'package:ride_on/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:ride_on/features/auth/domain/usecases/social_login_use_case.dart';
import 'package:ride_on/features/auth/domain/usecases/user_authenticate_use_case.dart';
import 'package:ride_on/features/auth/domain/usecases/verify_otp_use_case.dart';
import 'package:ride_on/features/auth/presentation/cubit/apple_login_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/change_email_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/change_phone_number_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/email_otp_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/google_login_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/login_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/otp_verify_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/resend_otp_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/signup_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/user_authenticate_cubit.dart';
import 'package:ride_on/features/booking/presentation/cubit/book_ride_cubit.dart';
import 'package:ride_on/features/home/presentation/cubit/get_item_price_cubit.dart';
import 'package:ride_on/features/home/presentation/cubit/get_nearby_drivers_cubit.dart';
import 'package:ride_on/features/home/presentation/cubit/user_current_location_cubit.dart';
import 'package:ride_on/features/map/presentation/cubit/set_marker_cubit.dart';
import 'package:ride_on/features/payment/domain/usecases/update_payment_use_case.dart';
import 'package:ride_on/features/payment/domain/usecases/apply_coupon_use_case.dart';
import 'package:ride_on/features/payment/presentation/cubit/coupon_cubit.dart';
import 'package:ride_on/features/profile/domain/usecases/delete_account_use_case.dart';
import 'package:ride_on/features/profile/domain/usecases/edit_profile_use_case.dart';
import 'package:ride_on/features/profile/domain/usecases/upload_image_use_case.dart';
import 'package:ride_on/features/sos/domain/usecases/get_sos_use_case.dart';
import 'package:ride_on/features/profile/domain/usecases/get_static_page_use_case.dart';
import 'package:ride_on/features/profile/domain/usecases/get_general_settings_use_case.dart';
import 'package:ride_on/features/profile/presentation/cubit/static_page.dart';
import 'package:ride_on/features/review/domain/usecases/submit_review_use_case.dart';
import 'package:ride_on/features/sos/presentation/cubit/sos_cubit.dart';
import 'package:ride_on/features/vehicle/domain/usecases/get_categories_use_case.dart';
import 'package:ride_on/features/vehicle/domain/usecases/get_item_price_use_case.dart';
import 'package:ride_on/features/vehicle/domain/usecases/book_ride_use_case.dart';
import 'package:ride_on/features/vehicle/domain/usecases/update_ride_status_use_case.dart';
import 'package:ride_on/features/history/domain/usecases/get_history_use_case.dart';

import '../features/vehicle/presentation/cubit/general_cubit.dart';
import '../features/history/presentation/cubit/history_cubit.dart';
import '../features/onBoarding/presentation/cubit/localizations_cubit.dart';
import '../features/auth/presentation/cubit/logout_cubit.dart';
import '../features/payment/presentation/cubit/payment_cubit.dart';
import '../features/profile/presentation/cubit/delete_account_cubit.dart';
import '../features/profile/presentation/cubit/edit_profile_cubit.dart';
import '../features/booking/presentation/cubit/check_ride_request_cubit.dart';
import '../features/booking/presentation/cubit/get_ride_request_status_cubit.dart';
import '../features/booking/presentation/cubit/ride_request_cubit.dart';
import '../features/booking/presentation/cubit/update_ride_request_parameter.dart';
import '../features/review/presentation/cubit/review_cubit.dart';
import '../features/vehicle/presentation/cubit/get_vehicle_cetgegory_cubit.dart';

class RegisterCubits {
  List<SingleChildWidget> providers = [
    // Connectivity
    BlocProvider(create: (context) => ConnectivityCubit()),

    // Language
    BlocProvider(create: (context) => LanguageCubit()),
    BlocProvider(create: (context) => LCodeCubit()),

    // Auth — use cases + services from get_it
    BlocProvider(
        create: (context) => AuthLoginCubit(
              sl<LoginUseCase>(),
              sl<SessionManager>(),
            )),
    BlocProvider(
        create: (context) => AuthSignUpCubit(
              sl<SignUpUseCase>(),
              sl<SessionManager>(),
            )),
    BlocProvider(
        create: (context) => AuthOtpVerifyCubit(
              sl<VerifyOtpUseCase>(),
              sl<ConfirmPhoneChangeUseCase>(),
              sl<SessionManager>(),
              sl<StorageService>(),
            )),
    BlocProvider(
        create: (context) => AuthResendOtpCubit(sl<ResendOtpUseCase>())),
    BlocProvider(
        create: (context) => AuthUserAuthenticateCubit(
              sl<UserAuthenticateUseCase>(),
              sl<SessionManager>(),
              sl<StorageService>(),
            )),
    BlocProvider(
        create: (context) => GoogleLoginCubit(
              sl<SocialLoginUseCase>(),
              sl<ChangePhoneUseCase>(),
              sl<SessionManager>(),
              sl<StorageService>(),
            )),
    BlocProvider(
        create: (context) => AppleLoginCubit(
              sl<SocialLoginUseCase>(),
              sl<ChangePhoneUseCase>(),
              sl<SessionManager>(),
              sl<StorageService>(),
            )),
    BlocProvider(
        create: (context) => ChangeEmailCubits(sl<ChangeEmailUseCase>())),
    BlocProvider(
        create: (context) => ChangePhoneCubits(sl<ChangePhoneUseCase>())),
    BlocProvider(
        create: (context) => EmailOtpCubit(
              sl<ConfirmEmailChangeUseCase>(),
              sl<ResendEmailOtpUseCase>(),
              sl<SessionManager>(),
            )),

    // Vehicle — use cases from get_it
    BlocProvider(
        create: (context) => GetVehicleDataCubit(sl<GetCategoriesUseCase>())),
    BlocProvider(
        create: (context) => GetItemPriceCubit(sl<GetItemPriceUseCase>())),
    BlocProvider(
        create: (context) => BookRideUserCubit(
              sl<BookRideUseCase>(),
              sl<StorageService>(),
            )),
    BlocProvider(
        create: (context) =>
            UpdateRideStatusInDatabaseCubit(sl<UpdateRideStatusUseCase>())),

    // Profile — use cases from get_it
    BlocProvider(
        create: (context) => DeleteAccountCubit(sl<DeleteAccountUseCase>())),
    BlocProvider(
        create: (context) => UpdateProfileCubit(
              sl<EditProfileUseCase>(),
              sl<UploadImageUseCase>(),
            )),
    BlocProvider(
        create: (context) => GeneralCubit(
              sl<GetGeneralSettingsUseCase>(),
              sl<SessionManager>(),
              sl<StorageService>(),
            )),
    BlocProvider(create: (context) => SosCubit(sl<GetSosUseCase>())),
    BlocProvider(
        create: (context) => StaticPageCubits(sl<GetStaticPageUseCase>())),

    // Payment — use cases from get_it
    BlocProvider(
        create: (context) =>
            UpdatePaymentByUserCubit(sl<UpdatePaymentUseCase>())),
    BlocProvider(create: (context) => CouponCubit(sl<ApplyCouponUseCase>())),

    // Review — use case from get_it
    BlocProvider(create: (context) => ReviewCubit(sl<SubmitReviewUseCase>())),

    // History — use case from get_it
    BlocProvider(create: (context) => HistoryCubit(sl<GetHistoryUseCase>())),

    // Cubits without repository dependencies
    BlocProvider(create: (context) => VehicleDataUpdateCubit()),
    BlocProvider(create: (context) => SetCountryCubit()),
    BlocProvider(
        create: (context) => LogoutCubit(
              sl<SessionManager>(),
              sl<StorageService>(),
            )),
    BlocProvider(create: (context) => BookRideRealTimeDataBaseCubit()),
    BlocProvider(create: (context) => LocationUserCubit()),
    BlocProvider(create: (context) => UpdateCurrentAddressCubit(sl<IHomeRepository>())),
    BlocProvider(create: (context) => SelectedAddressCubit()),
    BlocProvider(create: (context) => GetSuggestionAddressCubit(sl<IHomeRepository>())),
    BlocProvider(create: (context) => GetCordinatesCubit(sl<IHomeRepository>())),
    BlocProvider(create: (context) => DriverNearByCubit(sl<IHomeRepository>(), sl<StorageService>())),
    BlocProvider(create: (context) => DriverMapCubit()),
    BlocProvider(create: (context) => GetPolylineCubit(sl<IHomeRepository>())),
    BlocProvider(create: (context) => SetVehicleCategoryCubit()),
    BlocProvider(create: (context) => MarkerCubit()),
    BlocProvider(create: (context) => GetUpdatedLocationCubit(sl<IMapRepository>())),
    BlocProvider(create: (context) => GetDistanceRouteCubit(sl<IHomeRepository>())),
    BlocProvider(create: (context) => RideRequestCubit(sl<IBookingRepository>(), sl<StorageService>())),
    BlocProvider(create: (context) => GetRideRequestStatusCubit(sl<IBookingRepository>())),
    BlocProvider(create: (context) => PaymentCubit()),
    BlocProvider(create: (context) => UpdateRideRequestParameterCubit(sl<IBookingRepository>())),
    BlocProvider(create: (context) => MyImageCubit()),
    BlocProvider(create: (context) => NameCubit()),
    BlocProvider(create: (context) => PhoneCubit()),
    BlocProvider(create: (context) => EmailCubit()),
    BlocProvider(create: (context) => UpdateSearchMapAddressCubit(sl<IHomeRepository>())),
    BlocProvider(create: (context) => CheckStatusCubit(sl<IBookingRepository>())),
    BlocProvider(create: (context) => GetRideRequestPaymentCubit(sl<IBookingRepository>())),
    BlocProvider(create: (context) => UserMarkerCubit()),
    BlocProvider(create: (context) => FirebaseUpdateIntervalCubit()),
    BlocProvider(create: (context) => LocationAccuracyThresholdCubit()),
    BlocProvider(create: (context) => BackgroundLocationIntervalCubit()),
    BlocProvider(create: (context) => DriverSearchIntervalCubit()),
    BlocProvider(create: (context) => UseGoogleBeforePickupCubit()),
    BlocProvider(create: (context) => UseGoogleAfterPickupCubit()),
    BlocProvider(create: (context) => UseGoogleSourceDestination()),
    BlocProvider(create: (context) => MinimumHitsTimeToUpdateTime()),
    BlocProvider(create: (context) => LastActiveApp()),
  ];
}
