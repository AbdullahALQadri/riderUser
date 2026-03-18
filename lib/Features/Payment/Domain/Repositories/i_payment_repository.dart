import 'package:riden_user_app/Core/Types/result.dart';

abstract class IPaymentRepository {
  Future<Result<Map<String, dynamic>>> updatePaymentStatusByUser({
    required String bookingId,
    required String paymentMethod,
  });

  Future<Result<Map<String, dynamic>>> applyCoupon({
    required Map<String, dynamic> postData,
  });
}
