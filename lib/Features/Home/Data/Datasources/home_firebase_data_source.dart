import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:ride_on/Features/Home/Domain/Datasources/i_home_firebase_data_source.dart';
import 'package:ride_on/Features/Map/Domain/Entities/driver_data.dart';

/// Encapsulates Firestore geospatial queries for the home feature.
class HomeFirebaseDataSource implements IHomeFirebaseDataSource {
  final FirebaseFirestore _firestore;

  HomeFirebaseDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Queries nearby available drivers from Firestore using geospatial search.
  @override
  Future<List<Driver>> getNearbyDrivers({
    required double latitude,
    required double longitude,
    required double radiusKm,
    required String itemTypeId,
    String? rideId,
  }) async {
    final center = GeoFirePoint(GeoPoint(latitude, longitude));

    // GeoCollectionReference requires a CollectionReference, not a Query.
    // Filtering is done via the queryBuilder parameter in fetchWithin.
    final collectionRef = _firestore.collection('drivers');

    final snapshots =
        await GeoCollectionReference<Map<String, dynamic>>(collectionRef)
            .fetchWithin(
              center: center,
              radiusInKm: radiusKm,
              field: 'geo',
              geopointFrom: (data) =>
                  (data['geo'] as Map<String, dynamic>)['geopoint'] as GeoPoint,
              queryBuilder: (query) => query
                  .where('driverStatus', isEqualTo: 'active')
                  .where('docApprovedStatus', isEqualTo: 'approved')
                  .where('itemTypeId', isEqualTo: itemTypeId)
                  .where('rideStatus', isEqualTo: 'available'),
            );

    final now = DateTime.now().millisecondsSinceEpoch;
    const twentyMinutes = 20 * 60 * 1000;

    final drivers = <Driver>[];
    for (final doc in snapshots) {
      final data = doc.data();
      if (data == null) continue;

      // Skip drivers with stale timestamps (parse as int if possible)
      final rawTimestamp = data['timestamp'];
      final timestampMs = int.tryParse(rawTimestamp?.toString() ?? '');
      if (timestampMs != null && (now - timestampMs) > twentyMinutes) continue;

      // Skip drivers who rejected this ride
      if (rideId != null) {
        final rejectedRides = data['rejected_rides'];
        if (rejectedRides is List && rejectedRides.contains(rideId)) continue;
      }

      final geopoint = data['geo']?['geopoint'] as GeoPoint?;

      drivers.add(Driver(
        id: doc.id,
        itemTypeName: data['itemTypeName']?.toString() ?? '',
        vehicleImage: data['vehicleImage']?.toString() ?? '',
        latitude: geopoint?.latitude,
        longitude: geopoint?.longitude,
        status: data['driverStatus']?.toString() ?? '',
        timestamp: rawTimestamp?.toString() ??
            DateTime.now().toIso8601String(),
        driverVehicleTypeId: data['itemTypeId']?.toString() ?? '',
        driverName: data['driverName']?.toString(),
        driverNumber: data['driverNumber']?.toString(),
        driverPhoneCountryCode:
            data['driverPhoneCountryCode']?.toString(),
      ));
    }

    // Sort by distance (closest first) and limit to 20
    drivers.sort((a, b) {
      final distA = _distanceSq(
          latitude, longitude, a.latitude ?? 0, a.longitude ?? 0);
      final distB = _distanceSq(
          latitude, longitude, b.latitude ?? 0, b.longitude ?? 0);
      return distA.compareTo(distB);
    });

    return drivers.take(20).toList();
  }

  double _distanceSq(double lat1, double lng1, double lat2, double lng2) {
    final dLat = lat2 - lat1;
    final dLng = lng2 - lng1;
    return dLat * dLat + dLng * dLng;
  }
}
