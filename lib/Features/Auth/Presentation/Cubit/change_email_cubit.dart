import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/check_email.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/change_email_use_case.dart';

abstract class ChangeEmailState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ChangeEmailInitial extends ChangeEmailState {}

class ChangeEmailLoading extends ChangeEmailState {}

class ChangeEmailSuccess extends ChangeEmailState {
  final CheckEmail checkEmail;
  ChangeEmailSuccess(this.checkEmail);
  @override
  List<Object?> get props => [checkEmail];
}

class ChangeEmailFailure extends ChangeEmailState {
  final String error;
  ChangeEmailFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class ChangeEmailCubits extends Cubit<ChangeEmailState> {
  final ChangeEmailUseCase _changeEmailUseCase;

  ChangeEmailCubits(this._changeEmailUseCase) : super(ChangeEmailInitial());

  Future<void> changeEmail(String email) async {
    try {
      emit(ChangeEmailLoading());
      final result = await _changeEmailUseCase(ChangeEmailParams(email: email));

      switch (result) {
        case Success(:final data):
          emit(ChangeEmailSuccess(data));
        case Failure(:final exception):
          emit(ChangeEmailFailure(exception.message));
      }
    } catch (e) {
      emit(ChangeEmailFailure('Something went wrong'));
    }
  }
}
