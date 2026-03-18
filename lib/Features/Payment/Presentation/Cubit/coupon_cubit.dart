import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Booking/Domain/Entities/get_item_price.dart';
import 'package:riden_user_app/Features/Payment/Domain/Usecases/apply_coupon_use_case.dart';

abstract class PaymentCouponState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CouponInitialState extends PaymentCouponState {}

class CouponLoadingState extends PaymentCouponState {}

class CouponSuccessState extends PaymentCouponState {
  final GetItemPrice? getItemPriceData;

  CouponSuccessState({this.getItemPriceData});

  @override
  List<Object?> get props => [getItemPriceData];
}

class CouponFailedState extends PaymentCouponState {
  final String message;
  CouponFailedState(this.message);

  @override
  List<Object?> get props => [message];
}

class CouponRemoveState extends PaymentCouponState {
  final String message;
  CouponRemoveState(this.message);

  @override
  List<Object?> get props => [message];
}

class CouponCubit extends Cubit<PaymentCouponState> {
  final ApplyCouponUseCase _applyCouponUseCase;

  CouponCubit(this._applyCouponUseCase) : super(CouponInitialState());

  Future<void> applyCoupon({
    required Map<String, dynamic> postData,
  }) async {
    try {
      emit(CouponLoadingState());
      final result = await _applyCouponUseCase(postData);

      switch (result) {
        case Success(:final data):
          emit(CouponSuccessState(
              getItemPriceData: GetItemPrice.fromJson(data)));
        case Failure(:final exception):
          emit(CouponFailedState(exception.message));
      }
    } catch (error) {
      emit(CouponFailedState('$error'));
    }
  }

  Future<void> removeCoupon({
    required Map<String, dynamic> postData,
  }) async {
    try {
      emit(CouponLoadingState());
      final result = await _applyCouponUseCase(postData);

      switch (result) {
        case Success():
          emit(CouponRemoveState(''));
        case Failure(:final exception):
          emit(CouponFailedState(exception.message));
      }
    } catch (error) {
      emit(CouponFailedState('$error'));
    }
  }

  void resetCoupon() {
    emit(CouponInitialState());
  }
}
