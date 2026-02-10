import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Home/Domain/Entities/general_data.dart';
import 'package:riden_user_app/Features/Profile/Domain/Repositories/i_profile_repository.dart';

class GetGeneralSettingsUseCase extends UseCase<GeneralDataModel, NoParams> {
  final IProfileRepository _repository;

  GetGeneralSettingsUseCase(this._repository);

  @override
  Future<Result<GeneralDataModel>> call(NoParams params) {
    return _repository.getGeneralSettings();
  }
}
