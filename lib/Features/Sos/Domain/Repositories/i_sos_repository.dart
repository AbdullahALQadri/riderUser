import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Sos/Domain/Entities/sos_data.dart';

abstract class ISosRepository {
  Future<Result<SosData>> getSosData();
}
