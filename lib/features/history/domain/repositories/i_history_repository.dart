import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/features/history/domain/entities/history_data.dart';

abstract class IHistoryRepository {
  Future<Result<HistoryModel>> getHistoryData({
    required Map<String, dynamic> bookingKeyMap,
  });
}
