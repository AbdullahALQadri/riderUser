import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/features/sos/domain/entities/sos_data.dart';

abstract class ISosRepository {
  Future<Result<SosData>> getSosData();
}
