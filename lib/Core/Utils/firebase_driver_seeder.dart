import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Utility to seed fake drivers into Firebase for testing.
///
/// This allows testing the full ride request flow with real Firebase
/// but using fake driver data.
class FirebaseDriverSeeder {
  final FirebaseFirestore _firestore;
  final Random _random = Random();

  FirebaseDriverSeeder({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Predefined fake drivers with realistic data
  static final List<Map<String, dynamic>> _driverTemplates = [
    {
      'driverName': 'Ahmed Khan',
      'driverNumber': '3001234567',
      'driverPhoneCountryCode': '+92',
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
      'driverPhoneCountryCode': '+92',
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
      'driverPhoneCountryCode': '+92',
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
      'driverPhoneCountryCode': '+92',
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
      'driverPhoneCountryCode': '+92',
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
      'driverPhoneCountryCode': '+92',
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
      'driverPhoneCountryCode': '+92',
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
      'driverPhoneCountryCode': '+92',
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
      'driverPhoneCountryCode': '+92',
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
      'driverPhoneCountryCode': '+92',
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
  static const Map<String, Map<String, String>> _categoryInfo = {
    '1': {
      'itemTypeName': 'Economy',
      'vehicleImage':
          'https://via.placeholder.com/150/0066cc/ffffff?text=Economy',
    },
    '2': {
      'itemTypeName': 'Comfort',
      'vehicleImage':
          'https://via.placeholder.com/150/009933/ffffff?text=Comfort',
    },
    '3': {
      'itemTypeName': 'Premium',
      'vehicleImage':
          'https://via.placeholder.com/150/cc0000/ffffff?text=Premium',
    },
    '4': {
      'itemTypeName': 'XL',
      'vehicleImage': 'https://via.placeholder.com/150/ff6600/ffffff?text=XL',
    },
  };

  /// Seed fake drivers into Firebase near the specified location.
  ///
  /// [centerLat] and [centerLng] - Center point for driver locations
  /// [radiusKm] - Maximum distance from center for driver placement
  /// [itemTypeIds] - List of vehicle type IDs to create drivers for (default: all types)
  /// [driversPerType] - Number of drivers to create per vehicle type
  Future<List<String>> seedDrivers({
    required double centerLat,
    required double centerLng,
    double radiusKm = 3.0,
    List<String>? itemTypeIds,
    int driversPerType = 3,
  }) async {
    final typeIds = itemTypeIds ?? ['1', '2', '3', '4'];
    final seededDriverIds = <String>[];

    debugPrint('🚗 Seeding fake drivers into Firebase...');
    debugPrint('   Center: ($centerLat, $centerLng)');
    debugPrint('   Radius: ${radiusKm}km');
    debugPrint('   Types: $typeIds');
    debugPrint('   Drivers per type: $driversPerType');

    final batch = _firestore.batch();
    final shuffledTemplates = List.of(_driverTemplates)..shuffle(_random);

    int templateIndex = 0;

    for (final typeId in typeIds) {
      final categoryData = _categoryInfo[typeId] ?? _categoryInfo['1']!;

      for (int i = 0; i < driversPerType; i++) {
        final template = shuffledTemplates[templateIndex % shuffledTemplates.length];
        templateIndex++;

        // Generate random location within radius
        final lat = centerLat + _randomOffset(radiusKm);
        final lng = centerLng + _randomOffset(radiusKm);

        final driverId = 'fake_driver_${typeId}_${template['driverNumber']}';
        final docRef = _firestore.collection('drivers').doc(driverId);

        final driverData = {
          // Driver info
          'driverName': template['driverName'],
          'driverNumber': template['driverNumber'],
          'driverPhoneCountryCode': template['driverPhoneCountryCode'],
          'driverPhoto': template['driverPhoto'],
          'rating': template['rating'],
          'totalRides': template['totalRides'],
          'yearsExperience': template['yearsExperience'],

          // Vehicle info
          'vehicleMake': template['vehicleMake'],
          'vehicleModel': template['vehicleModel'],
          'vehicleNumber': template['vehicleNumber'],
          'vehicleColor': template['vehicleColor'],
          'itemTypeId': typeId,
          'itemTypeName': categoryData['itemTypeName'],
          'vehicleImage': categoryData['vehicleImage'],

          // Status fields (required for queries)
          'driverStatus': 'active',
          'docApprovedStatus': 'approved',
          'rideStatus': 'available',

          // Geolocation (GeoFlutterFire format)
          'geo': {
            'geopoint': GeoPoint(lat, lng),
            'geohash': _encodeGeohash(lat, lng),
          },

          // Timestamp (current time in milliseconds)
          'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),

          // Additional metadata
          'isFakeDriver': true,
          'createdAt': FieldValue.serverTimestamp(),
        };

        batch.set(docRef, driverData);
        seededDriverIds.add(driverId);

        debugPrint(
            '   ✓ ${template['driverName']} (${categoryData['itemTypeName']}) at ($lat, $lng)');
      }
    }

    await batch.commit();
    debugPrint('✅ Seeded ${seededDriverIds.length} fake drivers into Firebase');

    return seededDriverIds;
  }

  /// Remove all fake drivers from Firebase.
  Future<int> removeAllFakeDrivers() async {
    debugPrint('🗑️ Removing all fake drivers from Firebase...');

    final snapshot = await _firestore
        .collection('drivers')
        .where('isFakeDriver', isEqualTo: true)
        .get();

    if (snapshot.docs.isEmpty) {
      debugPrint('   No fake drivers found');
      return 0;
    }

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
    debugPrint('✅ Removed ${snapshot.docs.length} fake drivers');

    return snapshot.docs.length;
  }

  /// Update timestamps of all fake drivers to keep them fresh.
  Future<int> refreshFakeDriverTimestamps() async {
    debugPrint('🔄 Refreshing fake driver timestamps...');

    final snapshot = await _firestore
        .collection('drivers')
        .where('isFakeDriver', isEqualTo: true)
        .get();

    if (snapshot.docs.isEmpty) {
      debugPrint('   No fake drivers found');
      return 0;
    }

    final batch = _firestore.batch();
    final newTimestamp = DateTime.now().millisecondsSinceEpoch.toString();

    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'timestamp': newTimestamp});
    }

    await batch.commit();
    debugPrint('✅ Refreshed timestamps for ${snapshot.docs.length} drivers');

    return snapshot.docs.length;
  }

  /// Update a fake driver's status (e.g., to simulate accepting a ride).
  Future<void> updateDriverStatus(String driverId, String rideStatus) async {
    await _firestore.collection('drivers').doc(driverId).update({
      'rideStatus': rideStatus,
      'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
    });
    debugPrint('✓ Updated driver $driverId status to: $rideStatus');
  }

  /// Move a fake driver to a new location.
  Future<void> updateDriverLocation(
    String driverId,
    double lat,
    double lng,
  ) async {
    await _firestore.collection('drivers').doc(driverId).update({
      'geo': {
        'geopoint': GeoPoint(lat, lng),
        'geohash': _encodeGeohash(lat, lng),
      },
      'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
    });
    debugPrint('✓ Updated driver $driverId location to: ($lat, $lng)');
  }

  /// Generate random offset for nearby locations.
  double _randomOffset(double maxKm) {
    final maxDegrees = maxKm / 111.0;
    return (_random.nextDouble() * 2 - 1) * maxDegrees;
  }

  /// Simple geohash encoding (sufficient for GeoFlutterFire).
  String _encodeGeohash(double lat, double lng, {int precision = 9}) {
    const base32 = '0123456789bcdefghjkmnpqrstuvwxyz';
    var minLat = -90.0, maxLat = 90.0;
    var minLng = -180.0, maxLng = 180.0;
    var hash = '';
    var isLng = true;
    var bit = 0;
    var ch = 0;

    while (hash.length < precision) {
      if (isLng) {
        final mid = (minLng + maxLng) / 2;
        if (lng >= mid) {
          ch |= 1 << (4 - bit);
          minLng = mid;
        } else {
          maxLng = mid;
        }
      } else {
        final mid = (minLat + maxLat) / 2;
        if (lat >= mid) {
          ch |= 1 << (4 - bit);
          minLat = mid;
        } else {
          maxLat = mid;
        }
      }

      isLng = !isLng;
      if (bit < 4) {
        bit++;
      } else {
        hash += base32[ch];
        bit = 0;
        ch = 0;
      }
    }

    return hash;
  }
}
