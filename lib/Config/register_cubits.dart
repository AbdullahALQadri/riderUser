import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/single_child_widget.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Features/Connectivity/Presentation/Cubit/connectivity_cubit.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';
import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';
import 'package:riden_user_app/Features/Map/Domain/Repositories/i_map_repository.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/change_email_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/change_phone_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/login_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/resend_otp_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/sign_up_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/social_login_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/user_authenticate_use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/verify_otp_use_case.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/apple_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/change_email_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/change_phone_number_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/email_otp_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/google_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/otp_verify_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/resend_otp_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/signup_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/user_authenticate_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/get_item_price_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/get_nearby_drivers_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/user_current_location_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/set_marker_cubit.dart';
import 'package:riden_user_app/Features/Payment/Domain/Usecases/update_payment_use_case.dart';
import 'package:riden_user_app/Features/Payment/Domain/Usecases/apply_coupon_use_case.dart';
import 'package:riden_user_app/Features/Payment/Presentation/Cubit/coupon_cubit.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/delete_account_use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/edit_profile_use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/upload_image_use_case.dart';
import 'package:riden_user_app/Features/Sos/Domain/Usecases/get_sos_use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/get_static_page_use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/get_general_settings_use_case.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Cubit/static_page_cubit.dart';
import 'package:riden_user_app/Features/Review/Domain/Usecases/submit_review_use_case.dart';
import 'package:riden_user_app/Features/Sos/Presentation/Cubit/sos_cubit.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Usecases/get_categories_use_case.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Usecases/get_item_price_use_case.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Usecases/book_ride_use_case.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Usecases/update_ride_status_use_case.dart';
import 'package:riden_user_app/Features/History/Domain/Usecases/get_history_use_case.dart';

import 'package:riden_user_app/Features/Vehicle/Presentation/Cubit/general_cubit.dart';
import 'package:riden_user_app/Features/History/Presentation/Cubit/history_cubit.dart';
// TODO: Uncomment when notification API is ready
// import 'package:riden_user_app/Features/Notifications/Presentation/Cubit/notification_cubit.dart';
// import 'package:riden_user_app/Features/Notifications/Domain/Usecases/get_notifications_use_case.dart';
// import 'package:riden_user_app/Features/Notifications/Domain/Usecases/mark_notification_read_use_case.dart';
// import 'package:riden_user_app/Features/Notifications/Domain/Usecases/mark_all_notifications_read_use_case.dart';
import 'package:riden_user_app/Features/Onboarding/Presentation/Cubit/localizations_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/logout_cubit.dart';
import 'package:riden_user_app/Features/Payment/Presentation/Cubit/payment_cubit.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Cubit/delete_account_cubit.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Cubit/edit_profile_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/check_ride_request_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/get_ride_request_status_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/ride_request_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/update_ride_request_parameter.dart';
import 'package:riden_user_app/Features/Review/Presentation/Cubit/review_cubit.dart';
import 'package:riden_user_app/Features/Vehicle/Presentation/Cubit/get_vehicle_category_cubit.dart';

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

    // TODO: Uncomment when notification API is ready
    // BlocProvider(
    //     create: (context) => NotificationCubit(
    //           sl<GetNotificationsUseCase>(),
    //           sl<MarkNotificationReadUseCase>(),
    //           sl<MarkAllNotificationsReadUseCase>(),
    //         )),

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
    BlocProvider(
        create: (context) => UpdateCurrentAddressCubit(sl<IHomeRepository>())),
    BlocProvider(create: (context) => SelectedAddressCubit()),
    BlocProvider(
        create: (context) => GetSuggestionAddressCubit(sl<IHomeRepository>())),
    BlocProvider(
        create: (context) => GetCordinatesCubit(sl<IHomeRepository>())),
    BlocProvider(
        create: (context) =>
            DriverNearByCubit(sl<IHomeRepository>(), sl<StorageService>())),
    BlocProvider(create: (context) => DriverMapCubit()),
    BlocProvider(create: (context) => GetPolylineCubit(sl<IHomeRepository>())),
    BlocProvider(create: (context) => SetVehicleCategoryCubit()),
    BlocProvider(create: (context) => MarkerCubit()),
    BlocProvider(
        create: (context) => GetUpdatedLocationCubit(sl<IMapRepository>())),
    BlocProvider(
        create: (context) => GetDistanceRouteCubit(sl<IHomeRepository>())),
    BlocProvider(
        create: (context) =>
            RideRequestCubit(sl<IBookingRepository>(), sl<StorageService>())),
    BlocProvider(
        create: (context) =>
            GetRideRequestStatusCubit(sl<IBookingRepository>())),
    BlocProvider(create: (context) => PaymentCubit()),
    BlocProvider(
        create: (context) =>
            UpdateRideRequestParameterCubit(sl<IBookingRepository>())),
    BlocProvider(create: (context) => MyImageCubit()),
    BlocProvider(create: (context) => NameCubit()),
    BlocProvider(create: (context) => PhoneCubit()),
    BlocProvider(create: (context) => EmailCubit()),
    BlocProvider(
        create: (context) =>
            UpdateSearchMapAddressCubit(sl<IHomeRepository>())),
    BlocProvider(
        create: (context) => CheckStatusCubit(sl<IBookingRepository>())),
    BlocProvider(
        create: (context) =>
            GetRideRequestPaymentCubit(sl<IBookingRepository>())),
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
