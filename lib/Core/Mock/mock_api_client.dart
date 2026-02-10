import 'dart:math';

import 'package:riden_user_app/Config/Constants/app_config.dart';
import 'package:riden_user_app/Core/Error/app_exception.dart';
import 'package:riden_user_app/Core/Mock/mock_config.dart';
import 'package:riden_user_app/Core/Mock/mock_data.dart';
import 'package:riden_user_app/Core/Network/api_client.dart';
import 'package:riden_user_app/Core/Network/i_api_client.dart';
import 'package:riden_user_app/Core/Types/result.dart';

/// A wrapper around [ApiClient] that provides partial mocking capabilities.
///
/// - Auth endpoints (login, register, OTP, etc.) always go to the real API
/// - All other endpoints return mock data when mock mode is enabled
/// - Supports simulated network delays and error injection
class MockApiClient implements IApiClient {
  final ApiClient _realClient;
  final MockConfig _config;

  MockApiClient(this._realClient) : _config = MockConfig.instance;

  /// Auth endpoints that should always use the real API.
  static const _authEndpoints = {
    Config.sendMobileLoginOtp,
    Config.userMobileLogin,
    Config.registerUser,
    Config.checkEmail,
    Config.changeEmail,
    Config.resendTokenEmailChange,
    Config.otpVerification,
    Config.resendOtp,
    Config.socialLogin,
    Config.checkMobileNumber,
    Config.changeMobileNumber,
  };

  /// Check if an endpoint is an auth endpoint.
  bool _isAuthEndpoint(String path) {
    return _authEndpoints.any((endpoint) => path.contains(endpoint));
  }

  /// POST request with partial mocking.
  @override
  Future<Result<Map<String, dynamic>>> post(
    String path,
    Map<String, dynamic> data,
  ) async {
    // Auth endpoints always use real API
    if (_isAuthEndpoint(path) || !_config.isMockEnabled) {
      return _realClient.post(path, data);
    }

    // Mock mode: simulate network delay and return mock data
    return _simulateMockResponse(() => _getMockPostResponse(path, data));
  }

  /// GET request with partial mocking.
  @override
  Future<Result<Map<String, dynamic>>> get(
    String path,
    Map<String, dynamic> queryParams,
  ) async {
    // Auth endpoints always use real API
    if (_isAuthEndpoint(path) || !_config.isMockEnabled) {
      return _realClient.get(path, queryParams);
    }

    // Mock mode: simulate network delay and return mock data
    return _simulateMockResponse(() => _getMockGetResponse(path, queryParams));
  }

  /// Simulate network delay and potential errors, then return mock response.
  Future<Result<Map<String, dynamic>>> _simulateMockResponse(
    Map<String, dynamic> Function() getMockData,
  ) async {
    // Simulate network delay
    await Future.delayed(_config.getRandomDelay());

    // Check for forced error first
    final forcedError = _config.consumeForcedError();
    if (forcedError != null) {
      return _createErrorResult(forcedError);
    }

    // Check for random error based on probability
    if (_config.shouldTriggerRandomError()) {
      final randomError = _getRandomError();
      return _createErrorResult(randomError);
    }

    // Return mock data
    try {
      final mockData = getMockData();
      return Success(mockData);
    } catch (e) {
      return Failure(UnknownException('Mock data error: $e'));
    }
  }

  /// Convert MockError to Result<Failure>.
  Result<Map<String, dynamic>> _createErrorResult(MockError error) {
    switch (error) {
      case MockError.unauthorized:
        return Failure(ServerException(
          error.message,
          statusCode: error.statusCode,
          data: {'error': error.message},
        ));
      case MockError.notFound:
        return Failure(ServerException(
          error.message,
          statusCode: error.statusCode,
          data: {'error': error.message},
        ));
      case MockError.serverError:
        return Failure(ServerException(
          error.message,
          statusCode: error.statusCode,
          data: {'error': error.message},
        ));
      case MockError.serviceUnavailable:
        return Failure(ServerException(
          error.message,
          statusCode: error.statusCode,
          data: {'error': error.message},
        ));
      case MockError.timeout:
        return Failure(NetworkException(error.message));
      case MockError.noConnection:
        return Failure(NetworkException(error.message));
    }
  }

  /// Get a random error type for error probability simulation.
  MockError _getRandomError() {
    final errors = MockError.values;
    return errors[Random().nextInt(errors.length)];
  }

  /// Get mock response for POST endpoints.
  Map<String, dynamic> _getMockPostResponse(
    String path,
    Map<String, dynamic> data,
  ) {
    // Vehicle endpoints
    if (path.contains(Config.getItemPrices)) {
      return MockData.getItemPrice(
        categoryId: data['category_id']?.toString(),
        distance: data['distance']?.toString(),
        duration: data['duration']?.toString(),
        couponCode: data['coupon_code']?.toString(),
      );
    }
    if (path.contains(Config.bookItem)) {
      return MockData.bookRide();
    }
    if (path.contains(Config.updateBookingStatusByUser)) {
      return MockData.updateRideStatus(
        bookingId: data['booking_id']?.toString() ?? '',
        status: data['status']?.toString() ?? '',
      );
    }

    // Profile endpoints
    if (path.contains(Config.editProfile)) {
      return MockData.editProfile(data);
    }
    if (path.contains(Config.deleteAccount)) {
      return MockData.deleteAccount();
    }
    if (path.contains(Config.uploadProfileImage)) {
      return MockData.uploadProfileImage();
    }

    // Payment endpoints
    if (path.contains(Config.updatePaymentStatusByUser)) {
      return MockData.updatePaymentStatus(
        bookingId: data['booking_id']?.toString() ?? '',
        paymentMethod: data['payment_method']?.toString() ?? '',
      );
    }

    // Review endpoints
    if (path.contains(Config.giveReviewByUser)) {
      return MockData.submitReview(
        bookingId: data['booking_id']?.toString() ?? '',
        rating: data['rating']?.toString() ?? '',
        message: data['message']?.toString() ?? '',
      );
    }

    // History endpoints
    if (path.contains(Config.bookingRecord)) {
      return MockData.getHistory(status: data['status']?.toString());
    }

    // Fallback: generic success
    return MockData.success(message: 'Mock response for $path');
  }

  /// Get mock response for GET endpoints.
  Map<String, dynamic> _getMockGetResponse(
    String path,
    Map<String, dynamic> queryParams,
  ) {
    // Vehicle endpoints
    if (path.contains(Config.getAllCategories)) {
      return MockData.getCategories();
    }

    // Profile endpoints
    if (path.contains(Config.staticPage)) {
      return MockData.getStaticPage(queryParams['id']?.toString() ?? '1');
    }
    if (path.contains(Config.getgeneralSettings)) {
      return MockData.getGeneralSettings();
    }

    // SOS endpoints
    if (path.contains(Config.sos)) {
      return MockData.getSosContacts();
    }

    // Fallback: generic success
    return MockData.success(message: 'Mock response for $path');
  }
}
