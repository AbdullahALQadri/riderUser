import 'dart:async';
import 'dart:math';

import 'package:ride_on/Core/Mock/mock_config.dart';
import 'package:ride_on/Core/Mock/mock_drivers.dart';
import 'package:ride_on/Features/Booking/Domain/Datasources/i_booking_firebase_data_source.dart';

/// Mock implementation of [IBookingFirebaseDataSource] for offline testing.
///
/// Simulates the complete ride booking flow with fake data.
class MockBookingFirebaseDataSource implements IBookingFirebaseDataSource {
  final MockConfig _config;
  final Random _random = Random();

  /// In-memory storage for mock ride requests
  final Map<String, Map<String, dynamic>> _mockRideRequests = {};

  /// In-memory storage for mock driver data
  final Map<String, Map<String, dynamic>> _mockDriverData = {};

  /// Stream controllers for ride status updates
  final Map<String, StreamController<String>> _rideStatusControllers = {};

  /// Stream controllers for payment status updates
  final Map<String, StreamController<Map<String, String>>> _paymentStatusControllers = {};

  /// Stream controllers for driver response updates
  final Map<String, StreamController<String?>> _driverResponseControllers = {};

  /// Stream controllers for driver snapshot updates
  final Map<String, StreamController<Map<String, dynamic>?>> _driverSnapshotControllers = {};

  MockBookingFirebaseDataSource() : _config = MockConfig.instance;

  @override
  Future<Map<String, dynamic>?> getRideStatus(String rideId) async {
    await Future.delayed(_config.getRandomDelay());
    return _mockRideRequests[rideId];
  }

  @override
  Stream<String> watchRideStatus(String rideId) {
    if (!_rideStatusControllers.containsKey(rideId)) {
      _rideStatusControllers[rideId] = StreamController<String>.broadcast();
    }
    return _rideStatusControllers[rideId]!.stream;
  }

  @override
  Stream<Map<String, String>> watchPaymentStatus(String rideId) {
    if (!_paymentStatusControllers.containsKey(rideId)) {
      _paymentStatusControllers[rideId] = StreamController<Map<String, String>>.broadcast();
    }
    return _paymentStatusControllers[rideId]!.stream;
  }

  @override
  Future<void> updateRideParameters({
    required String rideId,
    required Map<String, dynamic> parameters,
  }) async {
    await Future.delayed(_config.getRandomDelay());

    _mockRideRequests[rideId] = {
      ...(_mockRideRequests[rideId] ?? {}),
      ...parameters,
    };

    // Notify status listeners if status changed
    if (parameters.containsKey('status')) {
      _rideStatusControllers[rideId]?.add(parameters['status'].toString());
    }

    // Notify payment listeners if payment info changed
    if (parameters.containsKey('paymentStatus') || parameters.containsKey('paymentMethod')) {
      _paymentStatusControllers[rideId]?.add({
        'paymentStatus': _mockRideRequests[rideId]?['paymentStatus']?.toString() ?? '',
        'paymentMethod': _mockRideRequests[rideId]?['paymentMethod']?.toString() ?? '',
      });
    }
  }

  @override
  Future<void> removeRideRequest(String rideId) async {
    await Future.delayed(_config.getRandomDelay());
    _mockRideRequests.remove(rideId);
    _rideStatusControllers[rideId]?.close();
    _rideStatusControllers.remove(rideId);
    _paymentStatusControllers[rideId]?.close();
    _paymentStatusControllers.remove(rideId);
  }

  @override
  Future<void> createRideRequest({
    required String rideId,
    required Map<String, dynamic> rideData,
  }) async {
    await Future.delayed(_config.getRandomDelay());

    // Create complete ride request with all required fields
    _mockRideRequests[rideId] = {
      ...rideData,
      'rideId': rideId,
      'status': 'pending',
      'rideStatusLabel': 'Searching for drivers',
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'timeStamp': DateTime.now().millisecondsSinceEpoch,
      'paymentStatus': 'pending',
      'distanceRemain': rideData['totalDistance'] ?? '0',
      'timeRemain': rideData['totalTravelTime'] ?? '0',
      'driverConfirmedPayment': 'false',
      'riderConfirmedPayment': 'false',
    };
  }

  @override
  Future<void> sendRideRequestToDriver({
    required String driverId,
    required Map<String, dynamic> rideData,
  }) async {
    await Future.delayed(_config.getRandomDelay());

    // Simulate driver receiving the request
    _mockDriverData[driverId] = {
      ...(_mockDriverData[driverId] ?? {}),
      'ride_request': rideData,
    };

    // Simulate driver accepting after a delay
    _simulateDriverAcceptance(driverId, rideData);
  }

  void _simulateDriverAcceptance(String driverId, Map<String, dynamic> rideData) {
    // Simulate driver response after 2-5 seconds
    final delay = Duration(seconds: 2 + _random.nextInt(3));

    Future.delayed(delay, () {
      final rideId = rideData['rideId']?.toString();
      if (rideId == null) return;

      // 90% chance driver accepts (higher for better testing experience)
      final accepted = _random.nextDouble() < 0.9;

      if (accepted) {
        final driverDetails = MockDrivers.getDriverDetailsMap(driverId);
        final otp = '${1000 + _random.nextInt(9000)}'; // 4-digit OTP

        // Update ride status to accepted with complete driver info
        _mockRideRequests[rideId] = {
          ...(_mockRideRequests[rideId] ?? {}),
          'status': 'accepted',
          'rideStatusLabel': 'Driver is on the way',
          'driverId': driverId,
          'OTP': otp,
          'driver': {
            'driverName': driverDetails['driverName'],
            'driverPhone': driverDetails['driverPhone'],
            'driverPhoto': driverDetails['driverPhoto'],
            'driverRating': driverDetails['driverRating'],
            'driverConfirmedPayment': 'false',
            'driverPayment': '0',
          },
          'vehicleDetails': {
            'itemId': driverDetails['itemTypeId'],
            'itemTypeName': driverDetails['itemTypeName'],
            'vehicleNumber': driverDetails['vehicleNumber'],
            'vehicleMake': driverDetails['vehicleMake'],
            'vehicleModel': driverDetails['vehicleModel'],
          },
          'distanceRemain': _mockRideRequests[rideId]?['totalDistance'] ?? '5.0',
          'timeRemain': '8',
        };

        _rideStatusControllers[rideId]?.add('accepted');
        _driverResponseControllers[driverId]?.add('accepted');

        // Simulate driver arriving after more delay
        _simulateDriverArrival(rideId, driverId);
      } else {
        _driverResponseControllers[driverId]?.add('rejected');
      }
    });
  }

  void _simulateDriverArrival(String rideId, String driverId) {
    // Simulate driver arriving after 8-15 seconds
    final delay = Duration(seconds: 8 + _random.nextInt(7));

    Future.delayed(delay, () {
      if (!_mockRideRequests.containsKey(rideId)) return;

      _mockRideRequests[rideId] = {
        ...(_mockRideRequests[rideId] ?? {}),
        'status': 'arrived',
        'rideStatusLabel': 'Driver has arrived',
        'distanceRemain': '0',
        'timeRemain': '0',
      };

      _rideStatusControllers[rideId]?.add('arrived');
    });
  }

  /// Simulate starting the ride (call this after OTP verification)
  void simulateRideStart(String rideId) {
    if (!_mockRideRequests.containsKey(rideId)) return;

    _mockRideRequests[rideId] = {
      ...(_mockRideRequests[rideId] ?? {}),
      'status': 'started',
      'rideStatusLabel': 'Ride in progress',
      'distanceRemain': _mockRideRequests[rideId]?['totalDistance'] ?? '5.0',
      'timeRemain': _mockRideRequests[rideId]?['totalTravelTime'] ?? '15',
    };

    _rideStatusControllers[rideId]?.add('started');

    // Simulate ride completion after travel time
    _simulateRideCompletion(rideId);
  }

  void _simulateRideCompletion(String rideId) {
    // Simulate ride completion after 15-25 seconds
    final delay = Duration(seconds: 15 + _random.nextInt(10));

    Future.delayed(delay, () {
      if (!_mockRideRequests.containsKey(rideId)) return;
      if (_mockRideRequests[rideId]?['status'] != 'started') return;

      _mockRideRequests[rideId] = {
        ...(_mockRideRequests[rideId] ?? {}),
        'status': 'completed',
        'rideStatusLabel': 'Ride completed',
        'distanceRemain': '0',
        'timeRemain': '0',
        'paymentStatus': 'pending',
      };

      _rideStatusControllers[rideId]?.add('completed');
    });
  }

  /// Simulate payment confirmation
  void simulatePaymentConfirmation(String rideId) {
    if (!_mockRideRequests.containsKey(rideId)) return;

    final driverPayment = _mockRideRequests[rideId]?['travelCharges'] ?? '300';

    _mockRideRequests[rideId] = {
      ...(_mockRideRequests[rideId] ?? {}),
      'paymentStatus': 'paid',
      'riderConfirmedPayment': 'true',
      'driver': {
        ...(_mockRideRequests[rideId]?['driver'] ?? {}),
        'driverConfirmedPayment': 'true',
        'driverPayment': driverPayment,
      },
    };

    _paymentStatusControllers[rideId]?.add({
      'paymentStatus': 'paid',
      'paymentMethod': _mockRideRequests[rideId]?['paymentMethod'] ?? 'cash',
    });
  }

  @override
  Stream<String?> watchDriverResponse(String driverId) {
    if (!_driverResponseControllers.containsKey(driverId)) {
      _driverResponseControllers[driverId] = StreamController<String?>.broadcast();
    }
    return _driverResponseControllers[driverId]!.stream;
  }

  @override
  Future<void> clearDriverRideRequest(String driverId) async {
    await Future.delayed(_config.getRandomDelay());
    _mockDriverData[driverId]?.remove('ride_request');
  }

  @override
  String generateRideId() {
    return 'mock_ride_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(10000)}';
  }

  @override
  Future<Map<String, dynamic>?> getDriverDetails(String driverId) async {
    await Future.delayed(_config.getRandomDelay());
    return MockDrivers.getDriverDetailsMap(driverId);
  }

  @override
  Future<void> updateDriverFields(String driverId, Map<String, dynamic> fields) async {
    await Future.delayed(_config.getRandomDelay());
    _mockDriverData[driverId] = {
      ...(_mockDriverData[driverId] ?? {}),
      ...fields,
    };

    _driverSnapshotControllers[driverId]?.add(_mockDriverData[driverId]);
  }

  @override
  Stream<Map<String, dynamic>?> watchDriverSnapshot(String driverId) {
    if (!_driverSnapshotControllers.containsKey(driverId)) {
      _driverSnapshotControllers[driverId] = StreamController<Map<String, dynamic>?>.broadcast();
    }
    return _driverSnapshotControllers[driverId]!.stream;
  }

  @override
  Future<List<String>> queryDriversByRideId(String rideId) async {
    await Future.delayed(_config.getRandomDelay());

    final drivers = <String>[];
    for (final entry in _mockDriverData.entries) {
      final driverRideId = entry.value['ride_request']?['rideId'];
      if (driverRideId == rideId) {
        drivers.add(entry.key);
      }
    }
    return drivers;
  }

  @override
  Future<Map<String, double>?> getDriverLocation(String rideId) async {
    await Future.delayed(_config.getRandomDelay());

    final rideData = _mockRideRequests[rideId];
    if (rideData == null) return null;

    final driverLocation = rideData['driverLocation'];
    if (driverLocation is Map) {
      return {
        'lat': (driverLocation['lat'] as num?)?.toDouble() ?? 24.8607,
        'lng': (driverLocation['lng'] as num?)?.toDouble() ?? 67.0011,
      };
    }

    // Return a simulated driver location near Karachi
    return {
      'lat': 24.8607 + (_random.nextDouble() - 0.5) * 0.01,
      'lng': 67.0011 + (_random.nextDouble() - 0.5) * 0.01,
    };
  }

  @override
  Future<dynamic> getRideRequestField(String rideId, String field) async {
    await Future.delayed(_config.getRandomDelay());
    return _mockRideRequests[rideId]?[field];
  }

  @override
  Future<void> setRideRequest({
    required String rideId,
    required Map<String, dynamic> rideData,
  }) async {
    await Future.delayed(_config.getRandomDelay());
    _mockRideRequests[rideId] = rideData;
  }

  /// Manually trigger a status change (for testing)
  void triggerStatusChange(String rideId, String status) {
    _mockRideRequests[rideId] = {
      ...(_mockRideRequests[rideId] ?? {}),
      'status': status,
    };
    _rideStatusControllers[rideId]?.add(status);
  }

  /// Clean up resources
  void dispose() {
    for (final controller in _rideStatusControllers.values) {
      controller.close();
    }
    for (final controller in _paymentStatusControllers.values) {
      controller.close();
    }
    for (final controller in _driverResponseControllers.values) {
      controller.close();
    }
    for (final controller in _driverSnapshotControllers.values) {
      controller.close();
    }
    _rideStatusControllers.clear();
    _paymentStatusControllers.clear();
    _driverResponseControllers.clear();
    _driverSnapshotControllers.clear();
  }
}
