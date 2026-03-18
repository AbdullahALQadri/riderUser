import 'package:riden_user_app/Core/Mock/mock_config.dart';
import 'package:riden_user_app/Core/Mock/mock_home_firebase_data_source.dart';
import 'package:riden_user_app/Features/Home/Data/Datasources/home_firebase_data_source.dart';
import 'package:riden_user_app/Features/Home/Domain/Datasources/i_home_firebase_data_source.dart';
import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

/// A wrapper that delegates to either the real or mock HomeFirebaseDataSource
/// based on MockConfig settings.
class MockAwareHomeDataSource implements IHomeFirebaseDataSource {
  final HomeFirebaseDataSource _realDataSource;
  final MockHomeFirebaseDataSource _mockDataSource;
  final MockConfig _config;

  MockAwareHomeDataSource({
    HomeFirebaseDataSource? realDataSource,
    MockHomeFirebaseDataSource? mockDataSource,
  })  : _realDataSource = realDataSource ?? HomeFirebaseDataSource(),
        _mockDataSource = mockDataSource ?? MockHomeFirebaseDataSource(),
        _config = MockConfig.instance;

  @override
  Future<List<Driver>> getNearbyDrivers({
    required double latitude,
    required double longitude,
    required double radiusKm,
    required String itemTypeId,
    String? rideId,
  }) {
    if (_config.isFirebaseMockEnabled) {
      return _mockDataSource.getNearbyDrivers(
        latitude: latitude,
        longitude: longitude,
        radiusKm: radiusKm,
        itemTypeId: itemTypeId,
        rideId: rideId,
      );
    }
    return _realDataSource.getNearbyDrivers(
      latitude: latitude,
      longitude: longitude,
      radiusKm: radiusKm,
      itemTypeId: itemTypeId,
      rideId: rideId,
    );
  }
}
