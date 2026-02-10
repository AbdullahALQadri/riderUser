import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Repositories/i_vehicle_repository.dart';

class GetCategoriesUseCase extends UseCase<Map<String, dynamic>, NoParams> {
  final IVehicleRepository _repository;

  GetCategoriesUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(NoParams params) {
    return _repository.getCategories();
  }
}
