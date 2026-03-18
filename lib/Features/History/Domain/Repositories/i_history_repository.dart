import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/History/Domain/Entities/history_data.dart';

abstract class IHistoryRepository {
  Future<Result<HistoryModel>> getHistoryData({
    required Map<String, dynamic> bookingKeyMap,
  });
}
