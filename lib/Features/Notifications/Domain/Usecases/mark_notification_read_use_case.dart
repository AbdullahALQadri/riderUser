import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Repositories/i_notification_repository.dart';

class MarkNotificationReadUseCase
    extends UseCase<Map<String, dynamic>, String> {
  final INotificationRepository _repository;

  MarkNotificationReadUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(String notificationId) {
    return _repository.markAsRead(notificationId: notificationId);
  }
}
