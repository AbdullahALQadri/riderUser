import 'package:ride_on/Core/Types/result.dart';
import 'package:ride_on/Core/Types/use_case.dart';
import 'package:ride_on/Features/Sos/Domain/Repositories/i_sos_repository.dart';
import 'package:ride_on/Features/Sos/Domain/Entities/sos_data.dart';

class GetSosUseCase extends UseCase<SosData, NoParams> {
  final ISosRepository _repository;

  GetSosUseCase(this._repository);

  @override
  Future<Result<SosData>> call(NoParams params) {
    return _repository.getSosData();
  }
}
