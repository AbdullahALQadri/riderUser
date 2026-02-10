import 'package:riden_user_app/Core/Types/result.dart';

abstract class IVehicleRepository {
  Future<Result<Map<String, dynamic>>> getCategories();

  Future<Result<Map<String, dynamic>>> getItemPrice({
    required int itemTypeId,
    required double distance,
  });

  Future<Result<Map<String, dynamic>>> bookRide({
    required int itemTypeId,
    required String rideId,
    required String driverId,
    required String totalFare,
    required String itemId,
    required String estimatedDistance,
    required String pickupAddress,
    required String dropOffAddress,
    required String date,
    required String pickupLat,
    required String pickupLng,
    required String paymentMethod,
    required String dropOffLat,
    required String dropOffLng,
  });

  Future<Result<Map<String, dynamic>>> updateRideStatus({
    required String bookingId,
    required String rideStatus,
  });
}
