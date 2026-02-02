import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/core/types/use_case.dart';
import 'package:ride_on/features/sos/domain/repositories/i_sos_repository.dart';
import 'package:ride_on/features/sos/domain/entities/sos_data.dart';

class GetSosUseCase extends UseCase<SosData, NoParams> {
  final ISosRepository _repository;

  GetSosUseCase(this._repository);

  @override
  Future<Result<SosData>> call(NoParams params) {
    return _repository.getSosData();
  }
}
