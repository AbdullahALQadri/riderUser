import 'package:riden_user_app/Core/Network/api_response_mixin.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Notifications/Data/Datasources/notification_remote_data_source.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Entities/notification_data.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Repositories/i_notification_repository.dart';

class NotificationRepository
    with ApiResponseMixin
    implements INotificationRepository {
  final NotificationRemoteDataSource _dataSource;

  NotificationRepository(this._dataSource);

  @override
  Future<Result<NotificationListModel>> getNotifications({
    required Map<String, dynamic> params,
  }) async {
    final result = await _dataSource.getNotifications(params);
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(NotificationListModel.fromJson(data))
          : apiFailure(data, fallbackMessage: 'Failed to load notifications'),
      Failure(:final exception) => Failure(exception),
    };
  }

  @override
  Future<Result<Map<String, dynamic>>> markAsRead({
    required String notificationId,
  }) async {
    final result = await _dataSource.markAsRead(notificationId);
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(data)
          : apiFailure(data,
              fallbackMessage: 'Failed to mark notification as read'),
      Failure(:final exception) => Failure(exception),
    };
  }

  @override
  Future<Result<Map<String, dynamic>>> markAllAsRead() async {
    final result = await _dataSource.markAllAsRead();
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(data)
          : apiFailure(data,
              fallbackMessage: 'Failed to mark all notifications as read'),
      Failure(:final exception) => Failure(exception),
    };
  }
}
