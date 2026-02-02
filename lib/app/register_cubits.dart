import 'package:ride_on/features/auth/data/repositories/auth_repository.dart';
import 'package:ride_on/features/history/data/history_repository.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/single_child_widget.dart';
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
import 'package:ride_on/features/payment/presentation/cubit/coupon_cubit.dart';
import 'package:ride_on/features/profile/presentation/cubit/static_page.dart';
import 'package:ride_on/features/sos/presentation/cubit/sos_cubit.dart';

import '../features/payment/data/payment_repository.dart';
import '../features/profile/data/profile_repository.dart';
import '../features/review/data/review_repository.dart';
import '../features/vehicle/data/vehicle_repository.dart';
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
    BlocProvider(create: (context) => LanguageCubit()),
    BlocProvider(create: (context) => LCodeCubit()),
    BlocProvider(create: (context) => AuthLoginCubit(AuthRepository())),
    BlocProvider(create: (context) => AppleLoginCubit(AuthRepository())),
    BlocProvider(create: (context) => AuthSignUpCubit(AuthRepository())),
    BlocProvider(create: (context) => AuthOtpVerifyCubit(AuthRepository())),
    BlocProvider(create: (context) => AuthResendOtpCubit(AuthRepository())),
    BlocProvider(
        create: (context) => AuthUserAuthenticateCubit(AuthRepository())),
    BlocProvider(create: (context) => GetVehicleDataCubit(VehicleRepository())),
    BlocProvider(create: (context) => DeleteAccountCubit(ProfileRepository())),
    BlocProvider(create: (context) => VehicleDataUpdateCubit()),
    BlocProvider(create: (context) => GoogleLoginCubit(AuthRepository())),
    BlocProvider(create: (context) => SetCountryCubit()),
    BlocProvider(create: (context) => LogoutCubit()),
    BlocProvider(create: (context) => BookRideRealTimeDataBaseCubit()),
    BlocProvider(create: (context) => LocationUserCubit()),
    BlocProvider(create: (context) => UpdateCurrentAddressCubit()),
    BlocProvider(create: (context) => SelectedAddressCubit()),
    BlocProvider(create: (context) => GetSuggestionAddressCubit()),
    BlocProvider(create: (context) => GetCordinatesCubit()),
    BlocProvider(create: (context) => DriverNearByCubit()),
    BlocProvider(create: (context) => DriverMapCubit()),
    BlocProvider(create: (context) => GetPolylineCubit()),
    BlocProvider(create: (context) => SetVehicleCategoryCubit()),
    BlocProvider(create: (context) => MarkerCubit()),
    BlocProvider(create: (context) => GetUpdatedLocationCubit()),
    BlocProvider(create: (context) => GetItemPriceCubit(VehicleRepository())),
    BlocProvider(create: (context) => GetDistanceRouteCubit()),
    BlocProvider(create: (context) => BookRideUserCubit(VehicleRepository())),
    BlocProvider(create: (context) => RideRequestCubit()),
    BlocProvider(create: (context) => GetRideRequestStatusCubit()),
    BlocProvider(create: (context) => ReviewCubit(ReviewRepository())),
    BlocProvider(
        create: (context) => UpdatePaymentByUserCubit(PaymentRepository())),
    BlocProvider(create: (context) => PaymentCubit()),
    BlocProvider(create: (context) => UpdateRideRequestParameterCubit()),
    BlocProvider(create: (context) => HistoryCubit(HistoryRepository())),
    BlocProvider(create: (context) => UpdateProfileCubit(ProfileRepository())),
    BlocProvider(create: (context) => MyImageCubit()),
    BlocProvider(create: (context) => NameCubit()),
    BlocProvider(create: (context) => PhoneCubit()),
    BlocProvider(create: (context) => EmailCubit()),
    BlocProvider(create: (context) => ChangeEmailCubits(AuthRepository())),
    BlocProvider(create: (context) => ChangePhoneCubits(AuthRepository())),
    BlocProvider(create: (context) => EmailOtpCubit(AuthRepository())),
    BlocProvider(create: (context) => UpdateSearchMapAddressCubit()),
    BlocProvider(create: (context) => GeneralCubit(ProfileRepository())),
    BlocProvider(create: (context) => SosCubit(ProfileRepository())),
    BlocProvider(create: (context) => StaticPageCubits(ProfileRepository())),
    BlocProvider(create: (context) => CheckStatusCubit()),
    BlocProvider(create: (context) => GetRideRequestPaymentCubit()),
    BlocProvider(
        create: (context) =>
            UpdateRideStatusInDatabaseCubit(VehicleRepository())),
    BlocProvider(create: (context) => UserMarkerCubit()),
    BlocProvider(create: (context) => LanguageCubit()),
    BlocProvider(create: (context) => FirebaseUpdateIntervalCubit()),
    BlocProvider(create: (context) => LocationAccuracyThresholdCubit()),
    BlocProvider(create: (context) => BackgroundLocationIntervalCubit()),
    BlocProvider(create: (context) => DriverSearchIntervalCubit()),
    BlocProvider(create: (context) => UseGoogleBeforePickupCubit()),
    BlocProvider(create: (context) => UseGoogleAfterPickupCubit()),
    BlocProvider(create: (context) => UseGoogleSourceDestination()),
    BlocProvider(create: (context) => MinimumHitsTimeToUpdateTime()),
    BlocProvider(create: (context) => LastActiveApp()),
    BlocProvider(create: (context) => CouponCubit(PaymentRepository())),
  ];
}
