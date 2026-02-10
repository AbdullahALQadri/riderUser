import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Payment/Domain/Usecases/update_payment_use_case.dart';

enum PaymentMethod { cash, online }

class PaymentCubit extends Cubit<PaymentMethod?> {
  PaymentCubit() : super(PaymentMethod.cash);

  void selectMethod(PaymentMethod method) => emit(method);
}

abstract class UpdatePaymentByUserState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UpdatePaymentInitial extends UpdatePaymentByUserState {}

class UpdatePaymentLoading extends UpdatePaymentByUserState {}

class UpdatePaymentSuceess extends UpdatePaymentByUserState {
  @override
  List<Object?> get props => [];
}

class UpdatePaymentFailure extends UpdatePaymentByUserState {
  final String? paymentMessage;
  UpdatePaymentFailure({this.paymentMessage});
  @override
  List<Object?> get props => [paymentMessage];
}

class UpdatePaymentByUserCubit extends Cubit<UpdatePaymentByUserState> {
  final UpdatePaymentUseCase _updatePaymentUseCase;

  UpdatePaymentByUserCubit(this._updatePaymentUseCase)
      : super(UpdatePaymentInitial());

  Future<void> updatePaymentStatusByUser({
    required String bookingId,
    required String paymentMethod,
  }) async {
    try {
      emit(UpdatePaymentLoading());
      final result = await _updatePaymentUseCase(UpdatePaymentParams(
        bookingId: bookingId,
        paymentMethod: paymentMethod,
      ));

      switch (result) {
        case Success():
          emit(UpdatePaymentSuceess());
        case Failure(:final exception):
          emit(UpdatePaymentFailure(paymentMessage: exception.message));
      }
    } catch (err) {
      emit(UpdatePaymentFailure(paymentMessage: '$err'));
    }
  }

  void resetState() {
    emit(UpdatePaymentInitial());
  }
}
