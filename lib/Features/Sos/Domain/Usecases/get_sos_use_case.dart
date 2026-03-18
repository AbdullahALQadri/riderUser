import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Sos/Domain/Repositories/i_sos_repository.dart';
import 'package:riden_user_app/Features/Sos/Domain/Entities/sos_data.dart';

class GetSosUseCase extends UseCase<SosData, NoParams> {
  final ISosRepository _repository;

  GetSosUseCase(this._repository);

  @override
  Future<Result<SosData>> call(NoParams params) {
    return _repository.getSosData();
  }
}
