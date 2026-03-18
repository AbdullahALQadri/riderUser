import 'package:riden_user_app/Core/Network/api_response_mixin.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Payment/Data/Datasources/payment_remote_data_source.dart';
import 'package:riden_user_app/Features/Payment/Domain/Repositories/i_payment_repository.dart';

class PaymentRepository with ApiResponseMixin implements IPaymentRepository {
  final PaymentRemoteDataSource _dataSource;

  PaymentRepository(this._dataSource);

  @override
  Future<Result<Map<String, dynamic>>> updatePaymentStatusByUser({
    required String bookingId,
    required String paymentMethod,
  }) async {
    final result = await _dataSource.updatePaymentStatus(
      bookingId: bookingId,
      paymentMethod: paymentMethod,
    );
    return _mapResult(result, 'Failed to update payment');
  }

  @override
  Future<Result<Map<String, dynamic>>> applyCoupon({
    required Map<String, dynamic> postData,
  }) async {
    final result = await _dataSource.applyCoupon(postData);
    return _mapResult(result, 'Failed to apply coupon');
  }

  Result<Map<String, dynamic>> _mapResult(
      Result<Map<String, dynamic>> result, String fallbackError) {
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(data)
          : apiFailure(data, fallbackMessage: fallbackError),
      Failure(:final exception) => Failure(exception),
    };
  }
}
