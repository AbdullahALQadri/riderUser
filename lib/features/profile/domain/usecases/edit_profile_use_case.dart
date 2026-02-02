import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/core/types/use_case.dart';
import 'package:ride_on/features/auth/domain/entities/login_data.dart';
import 'package:ride_on/features/profile/domain/repositories/i_profile_repository.dart';

class EditProfileUseCase extends UseCase<LoginModel, Map<String, dynamic>> {
  final IProfileRepository _repository;

  EditProfileUseCase(this._repository);

  @override
  Future<Result<LoginModel>> call(Map<String, dynamic> params) {
    return _repository.editProfile(postData: params);
  }
}
