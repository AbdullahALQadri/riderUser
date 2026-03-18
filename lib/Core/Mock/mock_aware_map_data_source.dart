import 'package:riden_user_app/Core/Mock/mock_config.dart';
import 'package:riden_user_app/Core/Mock/mock_map_firebase_data_source.dart';
import 'package:riden_user_app/Features/Map/Data/Datasources/map_firebase_data_source.dart';
import 'package:riden_user_app/Features/Map/Domain/Datasources/i_map_firebase_data_source.dart';
import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

/// A wrapper that delegates to either the real or mock MapFirebaseDataSource
/// based on MockConfig settings.
class MockAwareMapDataSource implements IMapFirebaseDataSource {
  final MapFirebaseDataSource _realDataSource;
  final MockMapFirebaseDataSource _mockDataSource;
  final MockConfig _config;

  MockAwareMapDataSource({
    MapFirebaseDataSource? realDataSource,
    MockMapFirebaseDataSource? mockDataSource,
  })  : _realDataSource = realDataSource ?? MapFirebaseDataSource(),
        _mockDataSource = mockDataSource ?? MockMapFirebaseDataSource(),
        _config = MockConfig.instance;

  @override
  Stream<Driver?> watchDriverLocation(String driverId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.watchDriverLocation(driverId);
    }
    return _realDataSource.watchDriverLocation(driverId);
  }

  @override
  Future<Driver?> getDriverDetails(String driverId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.getDriverDetails(driverId);
    }
    return _realDataSource.getDriverDetails(driverId);
  }

  @override
  Future<void> updateRideRequest({
    required String rideId,
    required Map<String, dynamic> data,
  }) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.updateRideRequest(rideId: rideId, data: data);
    }
    return _realDataSource.updateRideRequest(rideId: rideId, data: data);
  }

  @override
  Future<void> removeRideRequest(String rideId) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.removeRideRequest(rideId);
    }
    return _realDataSource.removeRideRequest(rideId);
  }
}
