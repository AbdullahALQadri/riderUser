import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/History/Domain/Entities/history_data.dart';
import 'package:riden_user_app/Features/History/Domain/Repositories/i_history_repository.dart';

class GetHistoryUseCase extends UseCase<HistoryModel, Map<String, dynamic>> {
  final IHistoryRepository _repository;

  GetHistoryUseCase(this._repository);

  @override
  Future<Result<HistoryModel>> call(Map<String, dynamic> params) {
    return _repository.getHistoryData(bookingKeyMap: params);
  }
}
