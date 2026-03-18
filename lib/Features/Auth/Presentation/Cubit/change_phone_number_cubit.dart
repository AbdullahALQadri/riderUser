import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/check_mobile.dart';
import 'package:riden_user_app/Features/Auth/Domain/Usecases/change_phone_use_case.dart';

abstract class ChangePhoneState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ChangePhoneInitial extends ChangePhoneState {}

class ChangePhoneLoading extends ChangePhoneState {}

class ChangePhoneSuccess extends ChangePhoneState {
  final CheckMobileModel checkMobileModel;
  ChangePhoneSuccess(this.checkMobileModel);
  @override
  List<Object?> get props => [checkMobileModel];
}

class ChangePhoneFailure extends ChangePhoneState {
  final String error;
  ChangePhoneFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class ChangePhoneCubits extends Cubit<ChangePhoneState> {
  final ChangePhoneUseCase _changePhoneUseCase;

  ChangePhoneCubits(this._changePhoneUseCase) : super(ChangePhoneInitial());

  Future<void> changePhone({
    required String phone,
    required String phoneCountry,
    required String defaultCountry,
  }) async {
    try {
      emit(ChangePhoneLoading());
      final result = await _changePhoneUseCase(ChangePhoneParams(
        phone: phone,
        countryCode: phoneCountry,
        defaultCode: defaultCountry,
      ));

      switch (result) {
        case Success(:final data):
          emit(ChangePhoneSuccess(data));
        case Failure(:final exception):
          emit(ChangePhoneFailure(exception.message));
      }
    } catch (e) {
      emit(ChangePhoneFailure('Something went wrong'));
    }
  }
}
