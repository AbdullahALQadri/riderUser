import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/delete_account_use_case.dart';

abstract class DeleteAccountState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DeleteAccountInitial extends DeleteAccountState {}

class DeleteAccountLoading extends DeleteAccountState {}

class DeleteAccountSuccess extends DeleteAccountState {
  final String message;
  DeleteAccountSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class DeleteAccountFailed extends DeleteAccountState {
  final String error;
  DeleteAccountFailed(this.error);

  @override
  List<Object?> get props => [error];
}

class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  final DeleteAccountUseCase _deleteAccountUseCase;

  DeleteAccountCubit(this._deleteAccountUseCase)
      : super(DeleteAccountInitial());

  Future<void> deleteAccount() async {
    emit(DeleteAccountLoading());
    try {
      final result = await _deleteAccountUseCase(const NoParams());

      switch (result) {
        case Success(:final data):
          emit(DeleteAccountSuccess(
              data['message']?.toString() ?? 'Account deleted'));
        case Failure(:final exception):
          emit(DeleteAccountFailed(exception.message));
      }
    } catch (e) {
      emit(DeleteAccountFailed(e.toString()));
    }
  }
}
