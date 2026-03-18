import 'package:riden_user_app/Core/Error/app_exception.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Booking/Domain/Datasources/i_booking_firebase_data_source.dart';
import 'package:riden_user_app/Features/Booking/Domain/Repositories/i_booking_repository.dart';

class BookingRepository implements IBookingRepository {
  final IBookingFirebaseDataSource _firebaseDataSource;

  BookingRepository(this._firebaseDataSource);

  @override
  Future<Result<Map<String, dynamic>>> checkRideStatus(String rideId) async {
    try {
      final data = await _firebaseDataSource.getRideStatus(rideId);
      if (data != null) {
        return Success(data);
      }
      return const Failure(
          ServerException('Ride request not found', statusCode: 404));
    } catch (e) {
      return Failure(UnknownException('Failed to check ride status', e));
    }
  }

  @override
  Stream<String> watchRideStatus(String rideId) {
    return _firebaseDataSource.watchRideStatus(rideId);
  }

  @override
  Stream<Map<String, String>> watchPaymentStatus(String rideId) {
    return _firebaseDataSource.watchPaymentStatus(rideId);
  }

  @override
  Future<void> updateRideParameters({
    required String rideId,
    required Map<String, dynamic> parameters,
  }) {
    return _firebaseDataSource.updateRideParameters(
      rideId: rideId,
      parameters: parameters,
    );
  }

  @override
  Future<void> updatePaymentInfo({
    required String rideId,
    required String paymentStatus,
    required String paymentMethod,
  }) {
    return _firebaseDataSource.updateRideParameters(
      rideId: rideId,
      parameters: {
        'paymentStatus': paymentStatus,
        'paymentMethod': paymentMethod,
      },
    );
  }

  @override
  Future<void> removeRideRequest(String rideId) {
    return _firebaseDataSource.removeRideRequest(rideId);
  }

  @override
  Future<void> sendRideRequestToDriver({
    required String driverId,
    required Map<String, dynamic> rideData,
  }) {
    return _firebaseDataSource.sendRideRequestToDriver(
      driverId: driverId,
      rideData: rideData,
    );
  }

  @override
  Stream<String?> watchDriverResponse(String driverId) {
    return _firebaseDataSource.watchDriverResponse(driverId);
  }

  @override
  Future<void> clearDriverRideRequest(String driverId) {
    return _firebaseDataSource.clearDriverRideRequest(driverId);
  }

  @override
  Future<void> createRideRequestInDatabase({
    required String rideId,
    required Map<String, dynamic> rideData,
  }) {
    return _firebaseDataSource.createRideRequest(
      rideId: rideId,
      rideData: rideData,
    );
  }

  @override
  Future<void> setRideRequestInDatabase({
    required String rideId,
    required Map<String, dynamic> rideData,
  }) {
    return _firebaseDataSource.setRideRequest(
      rideId: rideId,
      rideData: rideData,
    );
  }

  @override
  String generateRideId() {
    return _firebaseDataSource.generateRideId();
  }

  @override
  Future<Map<String, dynamic>?> getDriverDetails(String driverId) {
    return _firebaseDataSource.getDriverDetails(driverId);
  }

  @override
  Future<void> updateDriverFields(
      String driverId, Map<String, dynamic> fields) {
    return _firebaseDataSource.updateDriverFields(driverId, fields);
  }

  @override
  Stream<Map<String, dynamic>?> watchDriverSnapshot(String driverId) {
    return _firebaseDataSource.watchDriverSnapshot(driverId);
  }

  @override
  Future<List<String>> queryDriversByRideId(String rideId) {
    return _firebaseDataSource.queryDriversByRideId(rideId);
  }

  @override
  Future<Map<String, double>?> getDriverLocation(String rideId) {
    return _firebaseDataSource.getDriverLocation(rideId);
  }

  @override
  Future<dynamic> getRideRequestField(String rideId, String field) {
    return _firebaseDataSource.getRideRequestField(rideId, field);
  }
}
