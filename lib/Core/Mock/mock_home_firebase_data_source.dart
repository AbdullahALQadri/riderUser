import 'package:riden_user_app/Core/Mock/mock_config.dart';
import 'package:riden_user_app/Core/Mock/mock_drivers.dart';
import 'package:riden_user_app/Features/Home/Domain/Datasources/i_home_firebase_data_source.dart';
import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

/// Mock implementation of [IHomeFirebaseDataSource] for offline testing.
///
/// Returns fake driver data generated around the user's location.
class MockHomeFirebaseDataSource implements IHomeFirebaseDataSource {
  final MockConfig _config;

  MockHomeFirebaseDataSource() : _config = MockConfig.instance;

  @override
  Future<List<Driver>> getNearbyDrivers({
    required double latitude,
    required double longitude,
    required double radiusKm,
    required String itemTypeId,
    String? rideId,
  }) async {
    // Simulate network delay
    await Future.delayed(_config.getRandomDelay());

    // Check for forced errors
    final forcedError = _config.consumeForcedError();
    if (forcedError != null) {
      throw Exception(forcedError.message);
    }

    // Check for random error based on probability
    if (_config.shouldTriggerRandomError()) {
      throw Exception('Mock network error');
    }

    // Generate fake drivers near the specified location
    return MockDrivers.generateNearbyDrivers(
      centerLat: latitude,
      centerLng: longitude,
      itemTypeId: itemTypeId,
      count: 5,
      radiusKm: radiusKm,
    );
  }
}
