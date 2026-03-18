import 'dart:convert';

import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';

/// Central source of truth for the current user session.
///
/// All session state is managed here. The legacy globals in `workspace.dart`
/// now delegate to this class via getters/setters, so there is only one
/// source of truth.
class SessionManager {
  final StorageService _storage;

  SessionManager(this._storage);

  // ---------------------------------------------------------------------------
  // In-memory cache (single source of truth after init)
  // ---------------------------------------------------------------------------
  String _userToken = '';
  String _bearerToken = '';
  LoginModel? _loginModel;
  String _myImage = '';
  String _myName = '';
  String _socialEmail = '';
  String _socialFirstName = '';
  String _socialLastName = '';
  String _selectedCountry = '+964';
  String _defaultCountry = 'IQ';
  bool _loginWithSocialMedia = false;
  String _latitudeGlobal = '';
  String _longitudeGlobal = '';
  String _currency = '';
  dynamic _oneSignalPlayerId = '';
  dynamic _oneSignalToken = '';
  dynamic _oneSignalOptedIn = '';
  String? _activeRideRequestId;
  bool _isManuallyCancelled = false;
  String _distanceInKmRide = '';

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------
  String get userToken => _userToken;
  String get bearerToken => _bearerToken;
  LoginModel? get currentUser => _loginModel;
  String get myImage => _myImage;
  String get myName => _myName;
  String get socialEmail => _socialEmail;
  String get socialFirstName => _socialFirstName;
  String get socialLastName => _socialLastName;
  String get selectedCountry => _selectedCountry;
  String get defaultCountry => _defaultCountry;
  bool get loginWithSocialMedia => _loginWithSocialMedia;
  String get latitude => _latitudeGlobal;
  String get longitude => _longitudeGlobal;
  String get currency => _currency;
  dynamic get oneSignalPlayerId => _oneSignalPlayerId;
  dynamic get oneSignalToken => _oneSignalToken;
  dynamic get oneSignalOptedIn => _oneSignalOptedIn;
  String? get activeRideRequestId => _activeRideRequestId;
  bool get isManuallyCancelled => _isManuallyCancelled;
  String get distanceInKmRide => _distanceInKmRide;

  bool get isLoggedIn => _userToken.isNotEmpty;

  // ---------------------------------------------------------------------------
  // Setters (update in-memory + persist where needed)
  // ---------------------------------------------------------------------------
  void setUserToken(String value) {
    _userToken = value;
  }

  void setBearerToken(String value) {
    _bearerToken = value;
    _storage.putString('bearerToken', value);
  }

  void setLoginModel(LoginModel? model) {
    _loginModel = model;
    if (model != null) {
      _storage.putString('UserData', jsonEncode(model.toJson()));
    }
  }

  void setMyImage(String value) {
    _myImage = value;
  }

  void setMyName(String value) {
    _myName = value;
  }

  void setSocialEmail(String value) {
    _socialEmail = value;
  }

  void setSocialFirstName(String value) {
    _socialFirstName = value;
  }

  void setSocialLastName(String value) {
    _socialLastName = value;
  }

  void setSelectedCountry(String value) {
    _selectedCountry = value;
  }

  void setDefaultCountry(String value) {
    _defaultCountry = value;
  }

  void setLoginWithSocialMedia(bool value) {
    _loginWithSocialMedia = value;
  }

  void setLocation({required String latitude, required String longitude}) {
    _latitudeGlobal = latitude;
    _longitudeGlobal = longitude;
  }

  void setCurrency(String value) {
    _currency = value;
  }

  void setOneSignalPlayerId(dynamic value) {
    _oneSignalPlayerId = value;
  }

  void setOneSignalToken(dynamic value) {
    _oneSignalToken = value;
  }

  void setOneSignalOptedIn(dynamic value) {
    _oneSignalOptedIn = value;
  }

  void setActiveRideRequestId(String? value) {
    _activeRideRequestId = value;
  }

  void setIsManuallyCancelled(bool value) {
    _isManuallyCancelled = value;
  }

  void setDistanceInKmRide(String value) {
    _distanceInKmRide = value;
  }

  // ---------------------------------------------------------------------------
  // Session lifecycle
  // ---------------------------------------------------------------------------

  /// Set full session after successful login/signup.
  void setSession({
    required String userToken,
    required String bearerToken,
    required LoginModel user,
  }) {
    setUserToken(userToken);
    setBearerToken(bearerToken);
    setLoginModel(user);

    if (user.data != null) {
      setMyName(user.data!.firstName ?? '');
      setSocialEmail(user.data!.email ?? '');
      final profileImg = user.data!.profileImage;
      if (profileImg != null &&
          profileImg is Map &&
          profileImg['url'] != null &&
          profileImg['url'].toString().isNotEmpty) {
        setMyImage(profileImg['url'].toString());
      }
    }
  }

  /// Load session from encrypted storage on app startup.
  Future<void> loadFromStorage() async {
    _bearerToken = _storage.getString('bearerToken') ?? '';

    final userData = _storage.getString('UserData');
    if (userData != null && userData.isNotEmpty) {
      try {
        final json = jsonDecode(userData);
        _loginModel = LoginModel.fromJson(json);

        if (_loginModel?.data != null) {
          final data = _loginModel!.data!;
          _userToken = data.token ?? '';
          _myName = data.firstName ?? '';
          _socialEmail = data.email ?? '';

          final profileImg = data.profileImage;
          if (profileImg != null &&
              profileImg is Map &&
              profileImg['url'] != null &&
              profileImg['url'].toString().isNotEmpty) {
            _myImage = profileImg['url'].toString();
          }
        }
      } catch (_) {
        // Corrupted data — user will need to re-login.
      }
    }
  }

  /// Clear all session data (logout).
  Future<void> clearSession() async {
    _userToken = '';
    _bearerToken = '';
    _loginModel = null;
    _myImage = '';
    _myName = '';
    _socialEmail = '';
    _socialFirstName = '';
    _socialLastName = '';
    _loginWithSocialMedia = false;
    _activeRideRequestId = null;
    _isManuallyCancelled = false;

    await _storage.clearAll();
  }
}
