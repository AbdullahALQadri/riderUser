import 'package:ride_on/Core/Types/result.dart';
import 'package:ride_on/Core/Types/use_case.dart';
import 'package:ride_on/Features/Profile/Domain/Repositories/i_profile_repository.dart';

class UploadImageUseCase extends UseCase<Map<String, dynamic>, Map<String, dynamic>> {
  final IProfileRepository _repository;

  UploadImageUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(Map<String, dynamic> params) {
    return _repository.uploadProfileImage(postData: params);
  }
}
