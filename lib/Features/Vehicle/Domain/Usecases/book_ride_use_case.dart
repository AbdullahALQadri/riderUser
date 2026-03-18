import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Repositories/i_vehicle_repository.dart';

class BookRideUseCase extends UseCase<Map<String, dynamic>, BookRideParams> {
  final IVehicleRepository _repository;

  BookRideUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(BookRideParams params) {
    return _repository.bookRide(
      itemTypeId: params.itemTypeId,
      rideId: params.rideId,
      driverId: params.driverId,
      totalFare: params.totalFare,
      itemId: params.itemId,
      estimatedDistance: params.estimatedDistance,
      pickupAddress: params.pickupAddress,
      dropOffAddress: params.dropOffAddress,
      date: params.date,
      pickupLat: params.pickupLat,
      pickupLng: params.pickupLng,
      paymentMethod: params.paymentMethod,
      dropOffLat: params.dropOffLat,
      dropOffLng: params.dropOffLng,
    );
  }
}

class BookRideParams extends Equatable {
  final int itemTypeId;
  final String rideId;
  final String driverId;
  final String totalFare;
  final String itemId;
  final String estimatedDistance;
  final String pickupAddress;
  final String dropOffAddress;
  final String date;
  final String pickupLat;
  final String pickupLng;
  final String paymentMethod;
  final String dropOffLat;
  final String dropOffLng;

  const BookRideParams({
    required this.itemTypeId,
    required this.rideId,
    required this.driverId,
    required this.totalFare,
    required this.itemId,
    required this.estimatedDistance,
    required this.pickupAddress,
    required this.dropOffAddress,
    required this.date,
    required this.pickupLat,
    required this.pickupLng,
    required this.paymentMethod,
    required this.dropOffLat,
    required this.dropOffLng,
  });

  @override
  List<Object?> get props => [
        itemTypeId,
        rideId,
        driverId,
        totalFare,
        itemId,
        estimatedDistance,
        pickupAddress,
        dropOffAddress,
        date,
        pickupLat,
        pickupLng,
        paymentMethod,
        dropOffLat,
        dropOffLng,
      ];
}
