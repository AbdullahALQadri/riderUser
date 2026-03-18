import 'dart:async';

import 'package:riden_user_app/Core/Mock/mock_config.dart';
import 'package:riden_user_app/Core/Mock/mock_drivers.dart';
import 'package:riden_user_app/Features/Map/Domain/Datasources/i_map_firebase_data_source.dart';
import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

/// Mock implementation of [IMapFirebaseDataSource] for offline testing.
///
/// Simulates driver location updates and ride request management.
class MockMapFirebaseDataSource implements IMapFirebaseDataSource {
  final MockConfig _config;

  /// In-memory storage for mock ride requests
  final Map<String, Map<String, dynamic>> _mockRideRequests = {};

  /// Stream controllers for simulating driver location updates
  final Map<String, StreamController<Driver?>> _driverLocationControllers = {};

  MockMapFirebaseDataSource() : _config = MockConfig.instance;

  @override
  Stream<Driver?> watchDriverLocation(String driverId) {
    // Get or create a stream controller for this driver
    if (!_driverLocationControllers.containsKey(driverId)) {
      _driverLocationControllers[driverId] =
          StreamController<Driver?>.broadcast();

      // Start simulating driver movement
      _simulateDriverMovement(driverId);
    }

    return _driverLocationControllers[driverId]!.stream;
  }

  void _simulateDriverMovement(String driverId) {
    Timer.periodic(const Duration(seconds: 3), (timer) {
      final controller = _driverLocationControllers[driverId];
      if (controller == null || controller.isClosed) {
        timer.cancel();
        return;
      }

      // Get the driver and simulate movement
      final driver = MockDrivers.getDriverById(driverId);
      if (driver != null) {
        // Simulate slight position change
        final newPosition = MockDrivers.simulateDriverMovement(
          currentLat: driver.latitude ?? 24.8607,
          currentLng: driver.longitude ?? 67.0011,
          destinationLat: (driver.latitude ?? 24.8607) + 0.001,
          destinationLng: (driver.longitude ?? 67.0011) + 0.001,
        );

        final updatedDriver = Driver(
          id: driver.id,
          itemTypeName: driver.itemTypeName,
          vehicleImage: driver.vehicleImage,
          latitude: newPosition['lat'],
          longitude: newPosition['lng'],
          status: driver.status,
          timestamp: DateTime.now().millisecondsSinceEpoch.toString(),
          driverVehicleTypeId: driver.driverVehicleTypeId,
          driverName: driver.driverName,
          driverNumber: driver.driverNumber,
          driverPhoneCountryCode: driver.driverPhoneCountryCode,
        );

        controller.add(updatedDriver);
      }
    });
  }

  @override
  Future<Driver?> getDriverDetails(String driverId) async {
    // Simulate network delay
    await Future.delayed(_config.getRandomDelay());

    return MockDrivers.getDriverById(driverId);
  }

  @override
  Future<void> updateRideRequest({
    required String rideId,
    required Map<String, dynamic> data,
  }) async {
    // Simulate network delay
    await Future.delayed(_config.getRandomDelay());

    // Update mock ride request
    _mockRideRequests[rideId] = {
      ...(_mockRideRequests[rideId] ?? {}),
      ...data,
    };
  }

  @override
  Future<void> removeRideRequest(String rideId) async {
    // Simulate network delay
    await Future.delayed(_config.getRandomDelay());

    _mockRideRequests.remove(rideId);
  }

  /// Clean up resources
  void dispose() {
    for (final controller in _driverLocationControllers.values) {
      controller.close();
    }
    _driverLocationControllers.clear();
  }
}
