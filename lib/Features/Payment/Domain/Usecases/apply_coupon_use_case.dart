import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Payment/Domain/Repositories/i_payment_repository.dart';

class ApplyCouponUseCase
    extends UseCase<Map<String, dynamic>, Map<String, dynamic>> {
  final IPaymentRepository _repository;

  ApplyCouponUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(Map<String, dynamic> params) {
    return _repository.applyCoupon(postData: params);
  }
}
