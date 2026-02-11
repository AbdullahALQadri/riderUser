import 'package:riden_user_app/Core/Network/i_api_client.dart';
import 'package:riden_user_app/Config/Constants/app_config.dart';
import 'package:riden_user_app/Core/Types/result.dart';

class NotificationRemoteDataSource {
  final IApiClient _apiClient;

  NotificationRemoteDataSource(this._apiClient);

  Future<Result<Map<String, dynamic>>> getNotifications(
      Map<String, dynamic> params) {
    return _apiClient.post(Config.getNotifications, params);
  }

  Future<Result<Map<String, dynamic>>> markAsRead(String notificationId) {
    return _apiClient.post(
        Config.markNotificationRead, {'notificationId': notificationId});
  }

  Future<Result<Map<String, dynamic>>> markAllAsRead() {
    return _apiClient.post(Config.markAllNotificationsRead, {});
  }
}
