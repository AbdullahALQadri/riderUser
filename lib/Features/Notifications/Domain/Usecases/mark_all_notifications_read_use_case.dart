import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Repositories/i_notification_repository.dart';

class MarkAllNotificationsReadUseCase
    extends UseCase<Map<String, dynamic>, NoParams> {
  final INotificationRepository _repository;

  MarkAllNotificationsReadUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(NoParams params) {
    return _repository.markAllAsRead();
  }
}
