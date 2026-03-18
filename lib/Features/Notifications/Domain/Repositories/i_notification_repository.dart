import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Entities/notification_data.dart';

abstract class INotificationRepository {
  Future<Result<NotificationListModel>> getNotifications({
    required Map<String, dynamic> params,
  });

  Future<Result<Map<String, dynamic>>> markAsRead({
    required String notificationId,
  });

  Future<Result<Map<String, dynamic>>> markAllAsRead();
}
