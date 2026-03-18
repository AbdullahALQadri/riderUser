import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/google_login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/login_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/otp_verify_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/resend_otp_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/signup_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/user_authenticate_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/get_ride_request_status_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/ride_request_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/update_ride_request_parameter.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/get_nearby_drivers_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/user_current_location_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/set_marker_cubit.dart';
import 'package:riden_user_app/Features/Payment/Presentation/Cubit/payment_cubit.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Cubit/edit_profile_cubit.dart';
import 'package:riden_user_app/Features/Review/Presentation/Cubit/review_cubit.dart';
import 'package:riden_user_app/Features/Vehicle/Presentation/Cubit/get_vehicle_category_cubit.dart';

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
  final SessionManager _sessionManager;
  final StorageService _storage;

  LogoutCubit(this._sessionManager, this._storage) : super(LogoutInitial());

  Future<void> logout(BuildContext context) async {
    try {
      emit(LogoutLoading());

      await _sessionManager.clearSession();

      appLocale = const Locale('en');
      await _storage.putBool('getDarkValue', false);
      await _storage.putBool('driver_status', false);
      notifires.setIsDark = false;

      // Reset all cubit states.
      // TODO(Phase 4): Once cubits are scoped to routes, this manual reset
      // will be unnecessary — cubits auto-dispose when their route pops.
      if (context.mounted) {
        _resetAllCubits(context);
      }

      emit(LogoutSuccess());
    } catch (e) {
      emit(LogoutFailure(e.toString()));
    }
  }

  void _resetAllCubits(BuildContext context) {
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
    context.read<SetCountryCubit>().clear();
    context.read<MyImageCubit>().updateMyImage('');
    context.read<NameCubit>().updateName('');
    context.read<EmailCubit>().updateEmail('');
  }
}
