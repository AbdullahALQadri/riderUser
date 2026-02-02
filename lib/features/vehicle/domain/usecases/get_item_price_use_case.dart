import 'package:equatable/equatable.dart';
import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/core/types/use_case.dart';
import 'package:ride_on/features/vehicle/domain/repositories/i_vehicle_repository.dart';

class GetItemPriceUseCase extends UseCase<Map<String, dynamic>, GetItemPriceParams> {
  final IVehicleRepository _repository;

  GetItemPriceUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(GetItemPriceParams params) {
    return _repository.getItemPrice(
      itemTypeId: params.itemTypeId,
      distance: params.distance,
    );
  }
}

class GetItemPriceParams extends Equatable {
  final int itemTypeId;
  final double distance;

  const GetItemPriceParams({
    required this.itemTypeId,
    required this.distance,
  });

  @override
  List<Object?> get props => [itemTypeId, distance];
}
