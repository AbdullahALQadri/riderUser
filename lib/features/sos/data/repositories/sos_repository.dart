import 'package:ride_on/core/network/api_response_mixin.dart';
import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/features/sos/data/datasources/sos_remote_data_source.dart';
import 'package:ride_on/features/sos/domain/repositories/i_sos_repository.dart';
import 'package:ride_on/features/sos/domain/entities/sos_data.dart';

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
