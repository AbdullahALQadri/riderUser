import 'dart:math';

import 'package:ride_on/Features/Map/Domain/Entities/driver_data.dart';

/// Mock driver data generator for offline testing.
///
/// Generates fake drivers near a given location with realistic data.
class MockDrivers {
  MockDrivers._();

  static final _random = Random();

  /// Predefined fake drivers with realistic data
  static final List<Map<String, dynamic>> _driverTemplates = [
    {
      'driverName': 'Ahmed Khan',
      'driverNumber': '3001234567',
      'phoneCountry': '+92',
      'vehicleMake': 'Toyota',
      'vehicleModel': 'Corolla',
      'vehicleNumber': 'ABC-123',
      'vehicleColor': 'White',
      'rating': '4.8',
      'totalRides': '1250',
      'yearsExperience': '5',
      'driverPhoto': 'https://randomuser.me/api/portraits/men/32.jpg',
    },
    {
      'driverName': 'Muhammad Ali',
      'driverNumber': '3007654321',
      'phoneCountry': '+92',
      'vehicleMake': 'Honda',
      'vehicleModel': 'City',
      'vehicleNumber': 'XYZ-789',
      'vehicleColor': 'Silver',
      'rating': '4.9',
      'totalRides': '2100',
      'yearsExperience': '7',
      'driverPhoto': 'https://randomuser.me/api/portraits/men/45.jpg',
    },
    {
      'driverName': 'Hassan Raza',
      'driverNumber': '3009876543',
      'phoneCountry': '+92',
      'vehicleMake': 'Suzuki',
      'vehicleModel': 'Swift',
      'vehicleNumber': 'DEF-456',
      'vehicleColor': 'Red',
      'rating': '4.7',
      'totalRides': '890',
      'yearsExperience': '3',
      'driverPhoto': 'https://randomuser.me/api/portraits/men/67.jpg',
    },
    {
      'driverName': 'Bilal Ahmed',
      'driverNumber': '3002345678',
      'phoneCountry': '+92',
      'vehicleMake': 'Toyota',
      'vehicleModel': 'Yaris',
      'vehicleNumber': 'GHI-321',
      'vehicleColor': 'Black',
      'rating': '4.6',
      'totalRides': '650',
      'yearsExperience': '2',
      'driverPhoto': 'https://randomuser.me/api/portraits/men/22.jpg',
    },
    {
      'driverName': 'Usman Sheikh',
      'driverNumber': '3008765432',
      'phoneCountry': '+92',
      'vehicleMake': 'Honda',
      'vehicleModel': 'Civic',
      'vehicleNumber': 'JKL-654',
      'vehicleColor': 'Blue',
      'rating': '4.9',
      'totalRides': '3200',
      'yearsExperience': '8',
      'driverPhoto': 'https://randomuser.me/api/portraits/men/55.jpg',
    },
    {
      'driverName': 'Farhan Malik',
      'driverNumber': '3004567890',
      'phoneCountry': '+92',
      'vehicleMake': 'Kia',
      'vehicleModel': 'Sportage',
      'vehicleNumber': 'MNO-987',
      'vehicleColor': 'Grey',
      'rating': '4.5',
      'totalRides': '420',
      'yearsExperience': '1',
      'driverPhoto': 'https://randomuser.me/api/portraits/men/78.jpg',
    },
    {
      'driverName': 'Kamran Tariq',
      'driverNumber': '3006543210',
      'phoneCountry': '+92',
      'vehicleMake': 'Hyundai',
      'vehicleModel': 'Tucson',
      'vehicleNumber': 'PQR-147',
      'vehicleColor': 'White',
      'rating': '4.8',
      'totalRides': '1800',
      'yearsExperience': '6',
      'driverPhoto': 'https://randomuser.me/api/portraits/men/36.jpg',
    },
    {
      'driverName': 'Imran Abbas',
      'driverNumber': '3003456789',
      'phoneCountry': '+92',
      'vehicleMake': 'Toyota',
      'vehicleModel': 'Fortuner',
      'vehicleNumber': 'STU-258',
      'vehicleColor': 'Black',
      'rating': '4.7',
      'totalRides': '1500',
      'yearsExperience': '4',
      'driverPhoto': 'https://randomuser.me/api/portraits/men/41.jpg',
    },
    {
      'driverName': 'Zain Ul Abideen',
      'driverNumber': '3005678901',
      'phoneCountry': '+92',
      'vehicleMake': 'Suzuki',
      'vehicleModel': 'Alto',
      'vehicleNumber': 'VWX-369',
      'vehicleColor': 'Yellow',
      'rating': '4.4',
      'totalRides': '320',
      'yearsExperience': '1',
      'driverPhoto': 'https://randomuser.me/api/portraits/men/19.jpg',
    },
    {
      'driverName': 'Asad Mehmood',
      'driverNumber': '3007890123',
      'phoneCountry': '+92',
      'vehicleMake': 'Honda',
      'vehicleModel': 'BR-V',
      'vehicleNumber': 'YZA-741',
      'vehicleColor': 'Brown',
      'rating': '4.6',
      'totalRides': '980',
      'yearsExperience': '3',
      'driverPhoto': 'https://randomuser.me/api/portraits/men/62.jpg',
    },
  ];

  /// Category/vehicle type mappings
  static final Map<String, Map<String, String>> _categoryInfo = {
    '1': {
      'itemTypeName': 'Economy',
      'vehicleImage': 'https://via.placeholder.com/150/0066cc/ffffff?text=Economy',
    },
    '2': {
      'itemTypeName': 'Comfort',
      'vehicleImage': 'https://via.placeholder.com/150/009933/ffffff?text=Comfort',
    },
    '3': {
      'itemTypeName': 'Premium',
      'vehicleImage': 'https://via.placeholder.com/150/cc0000/ffffff?text=Premium',
    },
    '4': {
      'itemTypeName': 'XL',
      'vehicleImage': 'https://via.placeholder.com/150/ff6600/ffffff?text=XL',
    },
  };

  /// Generate random offset in degrees for nearby locations
  /// ~0.001 degree ≈ 100m
  static double _randomOffset({double maxKm = 2.0}) {
    // Convert km to approximate degrees (very rough approximation)
    final maxDegrees = maxKm / 111.0;
    return (_random.nextDouble() * 2 - 1) * maxDegrees;
  }

  /// Generate nearby drivers around a center point
  static List<Driver> generateNearbyDrivers({
    required double centerLat,
    required double centerLng,
    required String itemTypeId,
    int count = 5,
    double radiusKm = 2.0,
  }) {
    final drivers = <Driver>[];
    final categoryData = _categoryInfo[itemTypeId] ?? _categoryInfo['1']!;
    final shuffledTemplates = List.of(_driverTemplates)..shuffle(_random);

    for (var i = 0; i < count && i < shuffledTemplates.length; i++) {
      final template = shuffledTemplates[i];
      final lat = centerLat + _randomOffset(maxKm: radiusKm);
      final lng = centerLng + _randomOffset(maxKm: radiusKm);

      drivers.add(Driver(
        id: 'mock_driver_${itemTypeId}_$i',
        itemTypeName: categoryData['itemTypeName']!,
        vehicleImage: categoryData['vehicleImage']!,
        latitude: lat,
        longitude: lng,
        status: 'active',
        timestamp: DateTime.now().millisecondsSinceEpoch.toString(),
        driverVehicleTypeId: itemTypeId,
        driverName: template['driverName'] as String,
        driverNumber: template['driverNumber'] as String,
        driverPhoneCountryCode: template['phoneCountry'] as String,
      ));
    }

    return drivers;
  }

  /// Get a specific mock driver by ID
  static Driver? getDriverById(String driverId) {
    // Parse the driver ID to reconstruct the driver
    final parts = driverId.split('_');
    if (parts.length < 4 || parts[0] != 'mock' || parts[1] != 'driver') {
      return null;
    }

    final categoryId = parts[2];
    final index = int.tryParse(parts[3]) ?? 0;

    if (index >= _driverTemplates.length) return null;

    final template = _driverTemplates[index];
    final categoryData = _categoryInfo[categoryId] ?? _categoryInfo['1']!;

    return Driver(
      id: driverId,
      itemTypeName: categoryData['itemTypeName']!,
      vehicleImage: categoryData['vehicleImage']!,
      latitude: 24.8607 + _randomOffset(maxKm: 1.0), // Default to Karachi
      longitude: 67.0011 + _randomOffset(maxKm: 1.0),
      status: 'active',
      timestamp: DateTime.now().millisecondsSinceEpoch.toString(),
      driverVehicleTypeId: categoryId,
      driverName: template['driverName'] as String,
      driverNumber: template['driverNumber'] as String,
      driverPhoneCountryCode: template['phoneCountry'] as String,
    );
  }

  /// Get full driver details as a map (for booking/ride info)
  static Map<String, dynamic> getDriverDetailsMap(String driverId) {
    final parts = driverId.split('_');
    final categoryId = parts.length >= 3 ? parts[2] : '1';
    final index = parts.length >= 4 ? (int.tryParse(parts[3]) ?? 0) : 0;

    final template = _driverTemplates[index % _driverTemplates.length];
    final categoryData = _categoryInfo[categoryId] ?? _categoryInfo['1']!;

    return {
      'id': driverId,
      'driverName': template['driverName'],
      'driverNumber': template['driverNumber'],
      'driverPhone': '${template['phoneCountry']}${template['driverNumber']}',
      'driverPhoneCountryCode': template['phoneCountry'],
      'driverPhoto': template['driverPhoto'],
      'driverRating': template['rating'],
      'totalRides': template['totalRides'],
      'yearsExperience': template['yearsExperience'],
      'vehicleMake': template['vehicleMake'],
      'vehicleModel': template['vehicleModel'],
      'vehicleNumber': template['vehicleNumber'],
      'vehicleColor': template['vehicleColor'],
      'rating': template['rating'],
      'itemTypeName': categoryData['itemTypeName'],
      'vehicleImage': categoryData['vehicleImage'],
      'itemTypeId': categoryId,
      'driverStatus': 'active',
      'rideStatus': 'available',
      'docApprovedStatus': 'approved',
    };
  }

  /// Get a random driver template (for history records)
  static Map<String, dynamic> getRandomDriverTemplate() {
    final template = _driverTemplates[_random.nextInt(_driverTemplates.length)];
    return Map<String, dynamic>.from(template);
  }

  /// Get driver template by index
  static Map<String, dynamic> getDriverTemplateByIndex(int index) {
    return Map<String, dynamic>.from(
        _driverTemplates[index % _driverTemplates.length]);
  }

  /// Simulate driver moving towards a destination
  static Map<String, double> simulateDriverMovement({
    required double currentLat,
    required double currentLng,
    required double destinationLat,
    required double destinationLng,
    double speedKmPerUpdate = 0.1,
  }) {
    final dLat = destinationLat - currentLat;
    final dLng = destinationLng - currentLng;
    final distance = sqrt(dLat * dLat + dLng * dLng);

    if (distance < 0.0001) {
      // Arrived at destination
      return {'lat': destinationLat, 'lng': destinationLng};
    }

    // Move towards destination
    final stepDegrees = speedKmPerUpdate / 111.0;
    final ratio = stepDegrees / distance;

    return {
      'lat': currentLat + dLat * ratio.clamp(0, 1),
      'lng': currentLng + dLng * ratio.clamp(0, 1),
    };
  }
}
