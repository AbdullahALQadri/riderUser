import 'package:riden_user_app/Core/Mock/mock_booking_firebase_data_source.dart';
import 'package:riden_user_app/Core/Mock/mock_config.dart';
import 'package:riden_user_app/Features/Booking/Data/Datasources/booking_firebase_data_source.dart';
import 'package:riden_user_app/Features/Booking/Domain/Datasources/i_booking_firebase_data_source.dart';

/// A wrapper that delegates to either the real or mock BookingFirebaseDataSource
/// based on MockConfig settings.
class MockAwareBookingDataSource implements IBookingFirebaseDataSource {
  final BookingFirebaseDataSource _realDataSource;
  final MockBookingFirebaseDataSource _mockDataSource;
  final MockConfig _config;

  MockAwareBookingDataSource({
    BookingFirebaseDataSource? realDataSource,
    MockBookingFirebaseDataSource? mockDataSource,
  })  : _realDataSource = realDataSource ?? BookingFirebaseDataSource(),
        _mockDataSource = mockDataSource ?? MockBookingFirebaseDataSource(),
        _config = MockConfig.instance;

  @override
  Future<Map<String, dynamic>?> getRideStatus(String rideId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.getRideStatus(rideId);
    }
    return _realDataSource.getRideStatus(rideId);
  }

  @override
  Stream<String> watchRideStatus(String rideId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.watchRideStatus(rideId);
    }
    return _realDataSource.watchRideStatus(rideId);
  }

  @override
  Stream<Map<String, String>> watchPaymentStatus(String rideId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.watchPaymentStatus(rideId);
    }
    return _realDataSource.watchPaymentStatus(rideId);
  }

  @override
  Future<void> updateRideParameters({
    required String rideId,
    required Map<String, dynamic> parameters,
  }) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.updateRideParameters(
        rideId: rideId,
        parameters: parameters,
      );
    }
    return _realDataSource.updateRideParameters(
      rideId: rideId,
      parameters: parameters,
    );
  }

  @override
  Future<void> removeRideRequest(String rideId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.removeRideRequest(rideId);
    }
    return _realDataSource.removeRideRequest(rideId);
  }

  @override
  Future<void> createRideRequest({
    required String rideId,
    required Map<String, dynamic> rideData,
  }) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.createRideRequest(
          rideId: rideId, rideData: rideData);
    }
    return _realDataSource.createRideRequest(
        rideId: rideId, rideData: rideData);
  }

  @override
  Future<void> sendRideRequestToDriver({
    required String driverId,
    required Map<String, dynamic> rideData,
  }) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.sendRideRequestToDriver(
        driverId: driverId,
        rideData: rideData,
      );
    }
    return _realDataSource.sendRideRequestToDriver(
      driverId: driverId,
      rideData: rideData,
    );
  }

  @override
  Stream<String?> watchDriverResponse(String driverId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.watchDriverResponse(driverId);
    }
    return _realDataSource.watchDriverResponse(driverId);
  }

  @override
  Future<void> clearDriverRideRequest(String driverId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.clearDriverRideRequest(driverId);
    }
    return _realDataSource.clearDriverRideRequest(driverId);
  }

  @override
  String generateRideId() {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.generateRideId();
    }
    return _realDataSource.generateRideId();
  }

  @override
  Future<Map<String, dynamic>?> getDriverDetails(String driverId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.getDriverDetails(driverId);
    }
    return _realDataSource.getDriverDetails(driverId);
  }

  @override
  Future<void> updateDriverFields(
      String driverId, Map<String, dynamic> fields) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.updateDriverFields(driverId, fields);
    }
    return _realDataSource.updateDriverFields(driverId, fields);
  }

  @override
  Stream<Map<String, dynamic>?> watchDriverSnapshot(String driverId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.watchDriverSnapshot(driverId);
    }
    return _realDataSource.watchDriverSnapshot(driverId);
  }

  @override
  Future<List<String>> queryDriversByRideId(String rideId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.queryDriversByRideId(rideId);
    }
    return _realDataSource.queryDriversByRideId(rideId);
  }

  @override
  Future<Map<String, double>?> getDriverLocation(String rideId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.getDriverLocation(rideId);
    }
    return _realDataSource.getDriverLocation(rideId);
  }

  @override
  Future<dynamic> getRideRequestField(String rideId, String field) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.getRideRequestField(rideId, field);
    }
    return _realDataSource.getRideRequestField(rideId, field);
  }

  @override
  Future<void> setRideRequest({
    required String rideId,
    required Map<String, dynamic> rideData,
  }) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.setRideRequest(rideId: rideId, rideData: rideData);
    }
    return _realDataSource.setRideRequest(rideId: rideId, rideData: rideData);
  }
}
