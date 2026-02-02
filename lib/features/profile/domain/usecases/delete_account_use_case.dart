import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/core/types/use_case.dart';
import 'package:ride_on/features/profile/domain/repositories/i_profile_repository.dart';

class DeleteAccountUseCase extends UseCase<Map<String, dynamic>, NoParams> {
  final IProfileRepository _repository;

  DeleteAccountUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(NoParams params) {
    return _repository.deleteAccount();
  }
}
