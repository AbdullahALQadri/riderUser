import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Entities/notification_data.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Usecases/get_notifications_use_case.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Usecases/mark_notification_read_use_case.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Usecases/mark_all_notifications_read_use_case.dart';

abstract class NotificationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationSuccess extends NotificationState {
  final NotificationListModel? notificationModel;
  final List<NotificationItem>? notifications;
  final int? unreadCount;

  NotificationSuccess({
    this.notificationModel,
    this.notifications,
    this.unreadCount,
  });

  @override
  List<Object?> get props => [notificationModel, notifications, unreadCount];
}

class NotificationError extends NotificationState {
  final String? errorMessage;
  NotificationError({this.errorMessage});
  @override
  List<Object?> get props => [errorMessage];
}

class NotificationCubit extends Cubit<NotificationState> {
  final GetNotificationsUseCase _getNotificationsUseCase;
  final MarkNotificationReadUseCase _markNotificationReadUseCase;
  final MarkAllNotificationsReadUseCase _markAllNotificationsReadUseCase;

  NotificationCubit(
    this._getNotificationsUseCase,
    this._markNotificationReadUseCase,
    this._markAllNotificationsReadUseCase,
  ) : super(NotificationInitial());

  Future<void> getNotifications({
    required Map<String, dynamic> params,
  }) async {
    try {
      emit(NotificationLoading());
      final result = await _getNotificationsUseCase(params);

      switch (result) {
        case Success(:final data):
          emit(NotificationSuccess(
            notifications: data.data?.notifications,
            notificationModel: data,
            unreadCount: data.data?.unreadCount,
          ));
        case Failure(:final exception):
          emit(NotificationError(errorMessage: exception.message));
      }
    } catch (error) {
      emit(NotificationError(errorMessage: '$error'));
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _markNotificationReadUseCase(notificationId);
    } catch (_) {
      // Silently handle — UI already updated optimistically
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _markAllNotificationsReadUseCase(const NoParams());
    } catch (_) {
      // Silently handle — UI already updated optimistically
    }
  }

  void resetNotifications() {
    emit(NotificationInitial());
  }
}
