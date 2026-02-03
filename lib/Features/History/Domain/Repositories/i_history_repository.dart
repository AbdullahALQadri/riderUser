import 'package:ride_on/Core/Types/result.dart';
import 'package:ride_on/Features/History/Domain/Entities/history_data.dart';

abstract class IHistoryRepository {
  Future<Result<HistoryModel>> getHistoryData({
    required Map<String, dynamic> bookingKeyMap,
  });
}
