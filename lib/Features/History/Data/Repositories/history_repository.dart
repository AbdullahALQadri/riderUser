import 'package:riden_user_app/Core/Network/api_response_mixin.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/History/Data/Datasources/history_remote_data_source.dart';
import 'package:riden_user_app/Features/History/Domain/Entities/history_data.dart';
import 'package:riden_user_app/Features/History/Domain/Repositories/i_history_repository.dart';

class HistoryRepository with ApiResponseMixin implements IHistoryRepository {
  final HistoryRemoteDataSource _dataSource;

  HistoryRepository(this._dataSource);

  @override
  Future<Result<HistoryModel>> getHistoryData({
    required Map<String, dynamic> bookingKeyMap,
  }) async {
    final result = await _dataSource.getHistoryData(bookingKeyMap);
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(HistoryModel.fromJson(data))
          : apiFailure(data, fallbackMessage: 'Failed to load history'),
      Failure(:final exception) => Failure(exception),
    };
  }
}
