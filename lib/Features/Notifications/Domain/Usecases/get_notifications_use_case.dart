import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Entities/notification_data.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Repositories/i_notification_repository.dart';

class GetNotificationsUseCase
    extends UseCase<NotificationListModel, Map<String, dynamic>> {
  final INotificationRepository _repository;

  GetNotificationsUseCase(this._repository);

  @override
  Future<Result<NotificationListModel>> call(Map<String, dynamic> params) {
    return _repository.getNotifications(params: params);
  }
}
