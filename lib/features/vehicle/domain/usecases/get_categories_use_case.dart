import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/core/types/use_case.dart';
import 'package:ride_on/features/vehicle/domain/repositories/i_vehicle_repository.dart';

class GetCategoriesUseCase extends UseCase<Map<String, dynamic>, NoParams> {
  final IVehicleRepository _repository;

  GetCategoriesUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(NoParams params) {
    return _repository.getCategories();
  }
}
