import 'package:ride_on/Core/Types/result.dart';
import 'package:ride_on/Core/Types/use_case.dart';
import 'package:ride_on/Features/Auth/Domain/Entities/login_data.dart';
import 'package:ride_on/Features/Profile/Domain/Repositories/i_profile_repository.dart';

class EditProfileUseCase extends UseCase<LoginModel, Map<String, dynamic>> {
  final IProfileRepository _repository;

  EditProfileUseCase(this._repository);

  @override
  Future<Result<LoginModel>> call(Map<String, dynamic> params) {
    return _repository.editProfile(postData: params);
  }
}
