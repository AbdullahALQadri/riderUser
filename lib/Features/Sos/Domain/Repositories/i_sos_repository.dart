import 'package:ride_on/Core/Types/result.dart';
import 'package:ride_on/Features/Sos/Domain/Entities/sos_data.dart';

abstract class ISosRepository {
  Future<Result<SosData>> getSosData();
}
