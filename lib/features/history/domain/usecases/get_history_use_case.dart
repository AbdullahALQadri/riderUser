import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/core/types/use_case.dart';
import 'package:ride_on/features/history/domain/entities/history_data.dart';
import 'package:ride_on/features/history/domain/repositories/i_history_repository.dart';

class GetHistoryUseCase extends UseCase<HistoryModel, Map<String, dynamic>> {
  final IHistoryRepository _repository;

  GetHistoryUseCase(this._repository);

  @override
  Future<Result<HistoryModel>> call(Map<String, dynamic> params) {
    return _repository.getHistoryData(bookingKeyMap: params);
  }
}
