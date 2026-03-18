import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Profile/Domain/Repositories/i_profile_repository.dart';

class EditProfileUseCase extends UseCase<LoginModel, Map<String, dynamic>> {
  final IProfileRepository _repository;

  EditProfileUseCase(this._repository);

  @override
  Future<Result<LoginModel>> call(Map<String, dynamic> params) {
    return _repository.editProfile(postData: params);
  }
}
