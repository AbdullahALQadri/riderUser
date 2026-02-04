import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:ride_on/Features/Booking/Domain/Datasources/i_booking_firebase_data_source.dart';

/// Encapsulates all Firebase Firestore and Realtime Database operations
/// for the booking feature.
class BookingFirebaseDataSource implements IBookingFirebaseDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseDatabase _realtimeDb;

  BookingFirebaseDataSource({
    FirebaseFirestore? firestore,
    FirebaseDatabase? realtimeDb,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _realtimeDb = realtimeDb ?? FirebaseDatabase.instance;

  /// Reads the current status of a ride from Realtime Database.
  @override
  Future<Map<String, dynamic>?> getRideStatus(String rideId) async {
    final snapshot = await _realtimeDb.ref('ride_requests/$rideId').get();
    if (snapshot.exists && snapshot.value != null) {
      final raw = snapshot.value;
      if (raw is Map) {
        return Map<String, dynamic>.from(raw);
      }
    }
    return null;
  }

  /// Streams status changes for a specific ride.
  @override
  Stream<String> watchRideStatus(String rideId) {
    return _realtimeDb
        .ref('ride_requests/$rideId')
        .onChildChanged
        .where((event) => event.snapshot.key == 'status')
        .map((event) => event.snapshot.value?.toString() ?? '');
  }

  /// Streams payment status/method changes for a ride.
  @override
  Stream<Map<String, String>> watchPaymentStatus(String rideId) {
    return _realtimeDb.ref('ride_requests/$rideId').onValue.map((event) {
      final data = event.snapshot.value;
      if (data is Map) {
        return {
          'paymentStatus': data['paymentStatus']?.toString() ?? '',
          'paymentMethod': data['paymentMethod']?.toString() ?? '',
        };
      }
      return {'paymentStatus': '', 'paymentMethod': ''};
    });
  }

  /// Updates fields on a ride request in Realtime Database.
  @override
  Future<void> updateRideParameters({
    required String rideId,
    required Map<String, dynamic> parameters,
  }) async {
    await _realtimeDb.ref('ride_requests/$rideId').update(parameters);
  }

  /// Removes a ride request record from Realtime Database.
  @override
  Future<void> removeRideRequest(String rideId) async {
    await _realtimeDb.ref('ride_requests/$rideId').remove();
  }

  /// Creates or updates a ride request entry in Realtime Database.
  @override
  Future<void> createRideRequest({
    required String rideId,
    required Map<String, dynamic> rideData,
  }) async {
    await _realtimeDb.ref('ride_requests/$rideId').update(rideData);
  }

  /// Sends a ride request to a driver via Firestore merge-set.
  @override
  Future<void> sendRideRequestToDriver({
    required String driverId,
    required Map<String, dynamic> rideData,
  }) async {
    await _firestore
        .collection('drivers')
        .doc(driverId)
        .set(rideData, SetOptions(merge: true));
  }

  /// Watches for a driver's response on a ride request.
  @override
  Stream<String?> watchDriverResponse(String driverId) {
    return _firestore
        .collection('drivers')
        .doc(driverId)
        .snapshots()
        .map((snapshot) {
      final data = snapshot.data();
      return data?['ride_request']?.toString();
    });
  }

  /// Clears the ride request field from a driver document.
  @override
  Future<void> clearDriverRideRequest(String driverId) async {
    await _firestore.collection('drivers').doc(driverId).update({
      'ride_request': FieldValue.delete(),
    });
  }

  /// Generates a unique ride ID using Firestore auto-ID.
  @override
  String generateRideId() {
    return _firestore.collection('temp').doc().id;
  }

  /// Fetches driver details from Firestore by driver document ID.
  @override
  Future<Map<String, dynamic>?> getDriverDetails(String driverId) async {
    final snapshot =
        await _firestore.collection('drivers').doc(driverId).get();
    if (snapshot.exists) {
      return snapshot.data();
    }
    return null;
  }

  /// Updates arbitrary fields on a driver document in Firestore.
  @override
  Future<void> updateDriverFields(
      String driverId, Map<String, dynamic> fields) async {
    await _firestore.collection('drivers').doc(driverId).update(fields);
  }

  /// Streams full driver document snapshots from Firestore.
  @override
  Stream<Map<String, dynamic>?> watchDriverSnapshot(String driverId) {
    return _firestore
        .collection('drivers')
        .doc(driverId)
        .snapshots()
        .map((snapshot) => snapshot.data());
  }

  /// Queries drivers whose ride_request.rideId matches the given rideId.
  @override
  Future<List<String>> queryDriversByRideId(String rideId) async {
    final snapshot = await _firestore
        .collection('drivers')
        .where('ride_request.rideId', isEqualTo: rideId)
        .get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  /// Reads the driver location from a ride request in RTDB.
  @override
  Future<Map<String, double>?> getDriverLocation(String rideId) async {
    final snapshot =
        await _realtimeDb.ref('ride_requests/$rideId/driverLocation').get();
    if (snapshot.exists && snapshot.value is Map) {
      final data = snapshot.value as Map;
      final lat = (data['lat'] as num?)?.toDouble();
      final lng = (data['lng'] as num?)?.toDouble();
      if (lat != null && lng != null) {
        return {'lat': lat, 'lng': lng};
      }
    }
    return null;
  }

  /// Reads a specific field from a ride request.
  @override
  Future<dynamic> getRideRequestField(String rideId, String field) async {
    final snapshot =
        await _realtimeDb.ref('ride_requests/$rideId/$field').get();
    return snapshot.value;
  }

  /// Sets a complete ride request in RTDB (used for initial creation).
  @override
  Future<void> setRideRequest({
    required String rideId,
    required Map<String, dynamic> rideData,
  }) async {
    await _realtimeDb.ref('ride_requests/$rideId').set(rideData);
  }
}
