import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';

class GetRouteDirectionsParams {
  final double originLat;
  final double originLng;
  final double destLat;
  final double destLng;
  final String mode;

  const GetRouteDirectionsParams({
    required this.originLat,
    required this.originLng,
    required this.destLat,
    required this.destLng,
    this.mode = 'driving',
  });
}

class GetRouteDirectionsUseCase {
  final IHomeRepository _repository;

  GetRouteDirectionsUseCase(this._repository);

  Future<Map<String, dynamic>> call(GetRouteDirectionsParams params) {
    return _repository.getRouteDirections(
      originLat: params.originLat,
      originLng: params.originLng,
      destLat: params.destLat,
      destLng: params.destLng,
      mode: params.mode,
    );
  }
}
