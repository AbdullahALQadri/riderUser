import 'package:equatable/equatable.dart';
import 'package:ride_on/Core/Types/result.dart';
import 'package:ride_on/Core/Types/use_case.dart';
import 'package:ride_on/Features/Payment/Domain/Repositories/i_payment_repository.dart';

class UpdatePaymentUseCase extends UseCase<Map<String, dynamic>, UpdatePaymentParams> {
  final IPaymentRepository _repository;

  UpdatePaymentUseCase(this._repository);

  @override
  Future<Result<Map<String, dynamic>>> call(UpdatePaymentParams params) {
    return _repository.updatePaymentStatusByUser(
      bookingId: params.bookingId,
      paymentMethod: params.paymentMethod,
    );
  }
}

class UpdatePaymentParams extends Equatable {
  final String bookingId;
  final String paymentMethod;

  const UpdatePaymentParams({
    required this.bookingId,
    required this.paymentMethod,
  });

  @override
  List<Object?> get props => [bookingId, paymentMethod];
}
