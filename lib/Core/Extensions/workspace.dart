import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Services/location_service.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';

/// Locale options available in the app.
final List locale = [
  {'name': 'English', 'locale': 'en'},
  {'name': 'Arabic', 'locale': 'ar'}
];

/// Global navigator key used by route helpers and session expiry navigation.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Current app locale (managed by LocalizationsCubit, not session data).
Locale appLocale = const Locale('ar');

/// Tracks whether the iOS numeric keyboard "Done" button should be shown.
/// This is UI-only state, not session data.
bool isNumeric = false;

// ---------------------------------------------------------------------------
// Session-data facade
//
// All session-related getters/setters delegate to [SessionManager] so that
// existing code that reads/writes these symbols keeps working while the
// single source of truth remains [SessionManager].
// ---------------------------------------------------------------------------
SessionManager get _session => sl<SessionManager>();

String get token => _session.userToken;
set token(String v) => _session.setUserToken(v);

LoginModel? get loginModel => _session.currentUser;
set loginModel(LoginModel? v) => _session.setLoginModel(v);

String get selectedCountry => _session.selectedCountry;
set selectedCountry(String v) => _session.setSelectedCountry(v);

String get defaultCountry => _session.defaultCountry;
set defaultCountry(String v) => _session.setDefaultCountry(v);

bool get loginWithSocialMedia => _session.loginWithSocialMedia;
set loginWithSocialMedia(bool v) => _session.setLoginWithSocialMedia(v);

String get bearerToken => _session.bearerToken;
set bearerToken(String v) => _session.setBearerToken(v);

String get myImage => _session.myImage;
set myImage(String v) => _session.setMyImage(v);

String get myName => _session.myName;
set myName(String v) => _session.setMyName(v);

String get socialEmail => _session.socialEmail;
set socialEmail(String v) => _session.setSocialEmail(v);

String get socialFirstName => _session.socialFirstName;
set socialFirstName(String v) => _session.setSocialFirstName(v);

String get socialLastName => _session.socialLastName;
set socialLastName(String v) => _session.setSocialLastName(v);

String get latitudeGlobal => _session.latitude;
set latitudeGlobal(String v) =>
    _session.setLocation(latitude: v, longitude: _session.longitude);

String get longitudeGlobal => _session.longitude;
set longitudeGlobal(String v) =>
    _session.setLocation(latitude: _session.latitude, longitude: v);

dynamic get oneSignalPlayerId => _session.oneSignalPlayerId;
set oneSignalPlayerId(dynamic v) => _session.setOneSignalPlayerId(v);

dynamic get oneSignalToken => _session.oneSignalToken;
set oneSignalToken(dynamic v) => _session.setOneSignalToken(v);

dynamic get oneSignalOptedIn => _session.oneSignalOptedIn;
set oneSignalOptedIn(dynamic v) => _session.setOneSignalOptedIn(v);

bool get isManuallyCancelled => _session.isManuallyCancelled;
set isManuallyCancelled(bool v) => _session.setIsManuallyCancelled(v);

String? get activeRideRequestId => _session.activeRideRequestId;
set activeRideRequestId(String? v) => _session.setActiveRideRequestId(v);

String get distanceInKmRide => _session.distanceInKmRide;
set distanceInKmRide(String v) => _session.setDistanceInKmRide(v);

String get currency => _session.currency;
set currency(String v) => _session.setCurrency(v);

// ---------------------------------------------------------------------------
// Legacy helper functions
//
// These previously lived here with direct Hive/global access. They now
// delegate to [SessionManager] for data but still update cubits that depend
// on user details being pushed into BLoC state on startup.
// ---------------------------------------------------------------------------

/// Fetches the device location and stores it in [SessionManager].
Future<void> getUserLocation() async {
  try {
    await Future.delayed(const Duration(seconds: 3));

    final permission = await LocationService().checkAndRequestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
      ),
    );
    _session.setLocation(
      latitude: position.latitude.toString(),
      longitude: position.longitude.toString(),
    );
  } catch (_) {
    // Location unavailable — silently ignored.
  }
}

/// Reads persisted user data and pushes it into relevant cubits.
void getUserDataLocallyToHandleTheState(BuildContext context) {
  final session = _session;
  final user = session.currentUser;

  if (user?.data != null) {
    final data = user!.data!;
    if (data.profileImage != null &&
        data.profileImage['url'] != null &&
        data.profileImage['url'].toString().isNotEmpty) {
      final imageUrl = data.profileImage['url'].toString();
      session.setMyImage(imageUrl);
      context
          .read<BookRideRealTimeDataBaseCubit>()
          .updateUserImageUrl(userImageUrl: imageUrl);
    }

    context.read<BookRideRealTimeDataBaseCubit>().updateUserDetails(
        userName: data.firstName,
        userPhoneNumber: '${data.phoneCountry} ${data.phone}',
        userId: data.id!.toInt());
  }
}
