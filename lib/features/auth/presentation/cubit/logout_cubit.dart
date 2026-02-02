import 'package:ride_on/core/extensions/workspace.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:ride_on/features/auth/presentation/cubit/google_login_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/login_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/otp_verify_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/resend_otp_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/signup_cubit.dart';
import 'package:ride_on/features/auth/presentation/cubit/user_authenticate_cubit.dart';
import 'package:ride_on/features/booking/presentation/cubit/book_ride_cubit.dart';
import 'package:ride_on/features/home/presentation/cubit/get_nearby_drivers_cubit.dart';
import 'package:ride_on/features/home/presentation/cubit/user_current_location_cubit.dart';
import 'package:ride_on/features/map/presentation/cubit/set_marker_cubit.dart';
import 'package:ride_on/features/payment/presentation/cubit/payment_cubit.dart';
import 'package:ride_on/features/profile/presentation/cubit/edit_profile_cubit.dart';
import 'package:ride_on/features/booking/presentation/cubit/get_ride_request_status_cubit.dart';
import 'package:ride_on/features/booking/presentation/cubit/ride_request_cubit.dart';
import 'package:ride_on/features/booking/presentation/cubit/update_ride_request_parameter.dart';
import 'package:ride_on/features/review/presentation/cubit/review_cubit.dart';
import 'package:ride_on/features/vehicle/presentation/cubit/get_vehicle_cetgegory_cubit.dart';

import '../../../../core/utils/theme/project_color.dart';

abstract class LogoutState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LogoutInitial extends LogoutState {}

class LogoutLoading extends LogoutState {}

class LogoutSuccess extends LogoutState {}

class LogoutFailure extends LogoutState {
  final String error;
  LogoutFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class LogoutCubit extends Cubit<LogoutState> {
  LogoutCubit() : super(LogoutInitial());

  Future<void> logout(BuildContext context) async {
    try {
      emit(LogoutLoading());

      final box = await Hive.openBox('appBox');
      await box.clear();
      clearData(context);

      appLocale = const Locale('en');
      bool defaultDarkMode = false;
      box.put("getDarkValue", defaultDarkMode);
      box.put("driver_status", false);
      notifires.setIsDark = defaultDarkMode;
      token = "";
      loginModel = null;
      latitudeGlobal = "";
      longitudeGlobal = "";

      emit(LogoutSuccess());
    } catch (e) {
      emit(LogoutFailure(e.toString()));
    }
  }
}

Future<void> clearData(BuildContext context) async {
  final box = await Hive.openBox('appBox');
  await box.clear();
  appLocale = const Locale('en');
  bool defaultDarkMode = false;
  box.put("getDarkValue", defaultDarkMode);
  box.put("driver_status", false);
  notifires.setIsDark = defaultDarkMode;
  token = "";
  loginModel = null;
  latitudeGlobal = "";
  longitudeGlobal = "";
  // ignore_for_file: use_build_context_synchronously
  context.read<AuthUserAuthenticateCubit>().resetState();
  context.read<GoogleLoginCubit>().resetState();
  context.read<VehicleDataUpdateCubit>().resetState();
  context.read<BookRideRealTimeDataBaseCubit>().resetState();
  context.read<GetSuggestionAddressCubit>().removeAddress();
  context.read<DriverMapCubit>().resetState();
  context.read<DriverNearByCubit>().resetNearByDriverState();
  context.read<GetPolylineCubit>().resetPolylines();
  context.read<GetCordinatesCubit>().removeCordinates();
  context.read<SetVehicleCategoryCubit>().resetState();
  context.read<SelectedAddressCubit>().resetAllParameter();
  context.read<MarkerCubit>().resetMarker();
  context.read<GetUpdatedLocationCubit>().resetLocation();

  context.read<BookRideUserCubit>().removeBookRideState();
  context.read<RideRequestCubit>().resetState();

  context.read<GetRideRequestStatusCubit>().resetState();

  context.read<ReviewCubit>().resetState();

  context.read<UpdatePaymentByUserCubit>().resetState();
  context.read<UpdateRideRequestParameterCubit>().resetState();
  context.read<AuthLoginCubit>().resetState();
  context.read<AuthOtpVerifyCubit>().resetState();
  context.read<AuthResendOtpCubit>().resetState();
  context.read<AuthSignUpCubit>().resetState();
  context.read<AuthUserAuthenticateCubit>().resetState();
  context.read<SetCountryCubit>().clear();
  context.read<GoogleLoginCubit>().resetState();
  context.read<BookRideRealTimeDataBaseCubit>().resetState();
  context.read<MyImageCubit>().updateMyImage("");
  context.read<NameCubit>().updateName("");
  context.read<EmailCubit>().updateEmail("");
  myImage = "";
}
