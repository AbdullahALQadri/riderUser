import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Network/api_response_mixin.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Vehicle/Data/Datasources/vehicle_remote_data_source.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Repositories/i_vehicle_repository.dart';

class VehicleRepository with ApiResponseMixin implements IVehicleRepository {
  final VehicleRemoteDataSource _dataSource;

  VehicleRepository(this._dataSource);

  @override
  Future<Result<Map<String, dynamic>>> getCategories() async {
    final result = await _dataSource.getCategories();
    return _mapResult(result, 'Failed to load categories');
  }

  @override
  Future<Result<Map<String, dynamic>>> getItemPrice({
    required int itemTypeId,
    required double distance,
  }) async {
    final result = await _dataSource.getItemPrice({
      'item_type_id': itemTypeId,
      'distance': distance,
      'coupon_code': '',
      'wallet_amount': '',
      'selected_currency_code': 'USD',
    });
    return _mapResult(result, 'Failed to get item price');
  }

  @override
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
  }) async {
    final session = sl<SessionManager>();
    final result = await _dataSource.bookRide({
      'ride_id': rideId,
      'item_id': itemId,
      'driver_id': driverId,
      'ride_date': date,
      'item_type_id': itemTypeId,
      'pickup_latitude': pickupLat,
      'pickup_longitude': pickupLng,
      'dropoff_latitude': dropOffLat,
      'dropoff_longitude': dropOffLng,
      'estimated_distance_km': estimatedDistance,
      'pickup_address': pickupAddress,
      'dropoff_address': dropOffAddress,
      'service_charge': '',
      'wallet_amount': '',
      'payment_method': '',
      'currency_code': session.currency,
      'coupon_code': '',
      'coupon_discount': '',
      'discount_price': '',
      'amount_to_pay': totalFare,
      'estimated_duration_min': '',
    });
    return _mapResult(result, 'Failed to book ride');
  }

  @override
  Future<Result<Map<String, dynamic>>> updateRideStatus({
    required String bookingId,
    required String rideStatus,
  }) async {
    final result = await _dataSource.updateRideStatus(
      bookingId: bookingId,
      rideStatus: rideStatus,
    );
    return _mapResult(result, 'Failed to update ride status');
  }

  Result<Map<String, dynamic>> _mapResult(
      Result<Map<String, dynamic>> result, String fallbackError) {
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(data)
          : apiFailure(data, fallbackMessage: fallbackError),
      Failure(:final exception) => Failure(exception),
    };
  }
}
