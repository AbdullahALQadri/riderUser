import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/core/types/use_case.dart';
import 'package:ride_on/features/home/domain/entities/general_data.dart';
import 'package:ride_on/features/profile/domain/repositories/i_profile_repository.dart';

class GetGeneralSettingsUseCase extends UseCase<GeneralDataModel, NoParams> {
  final IProfileRepository _repository;

  GetGeneralSettingsUseCase(this._repository);

  @override
  Future<Result<GeneralDataModel>> call(NoParams params) {
    return _repository.getGeneralSettings();
  }
}
