import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';

class ReverseGeocodeParams {
  final double latitude;
  final double longitude;

  const ReverseGeocodeParams({
    required this.latitude,
    required this.longitude,
  });
}

class ReverseGeocodeUseCase {
  final IHomeRepository _repository;

  ReverseGeocodeUseCase(this._repository);

  Future<String?> call(ReverseGeocodeParams params) {
    return _repository.reverseGeocode(
      latitude: params.latitude,
      longitude: params.longitude,
    );
  }
}
