import 'package:riden_user_app/Core/Network/api_response_mixin.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Sos/Data/Datasources/sos_remote_data_source.dart';
import 'package:riden_user_app/Features/Sos/Domain/Repositories/i_sos_repository.dart';
import 'package:riden_user_app/Features/Sos/Domain/Entities/sos_data.dart';

class SosRepository with ApiResponseMixin implements ISosRepository {
  final SosRemoteDataSource _dataSource;

  SosRepository(this._dataSource);

  @override
  Future<Result<SosData>> getSosData() async {
    final result = await _dataSource.getSosData();
    return switch (result) {
      Success(:final data) => isApiSuccess(data)
          ? Success(SosData.fromJson(data['data']))
          : apiFailure(data, fallbackMessage: 'Failed to load SOS data'),
      Failure(:final exception) => Failure(exception),
    };
  }
}
