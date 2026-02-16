import 'package:riden_user_app/Features/Home/Data/Datasources/home_remote_data_source.dart';
import 'package:riden_user_app/Features/Home/Domain/Datasources/i_home_firebase_data_source.dart';
import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';
import 'package:riden_user_app/Features/Map/Domain/Entities/driver_data.dart';

class HomeRepository implements IHomeRepository {
  final IHomeFirebaseDataSource _firebaseDataSource;
  final HomeRemoteDataSource _remoteDataSource;

  HomeRepository(this._firebaseDataSource, this._remoteDataSource);

  @override
  Future<List<Driver>> getNearbyDrivers({
    required double latitude,
    required double longitude,
    required double radiusKm,
    required String itemTypeId,
    String? rideId,
  }) {
    return _firebaseDataSource.getNearbyDrivers(
      latitude: latitude,
      longitude: longitude,
      radiusKm: radiusKm,
      itemTypeId: itemTypeId,
      rideId: rideId,
    );
  }

  @override
  Future<Map<String, dynamic>> getRouteDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
    required String mode,
  }) {
    return _remoteDataSource.getRouteDirections(
      originLat: originLat,
      originLng: originLng,
      destLat: destLat,
      destLng: destLng,
      mode: mode,
    );
  }

  @override
  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) {
    return _remoteDataSource.reverseGeocode(
      latitude: latitude,
      longitude: longitude,
    );
  }

  @override
  Future<Map<String, double>?> forwardGeocode(String address) {
    return _remoteDataSource.forwardGeocode(address);
  }

  @override
  Future<List<Map<String, dynamic>>> searchAutocomplete(
    String query, {
    double? proximityLat,
    double? proximityLng,
  }) {
    return _remoteDataSource.searchAutocomplete(
      query,
      proximityLat: proximityLat,
      proximityLng: proximityLng,
    );
  }

  @override
  Future<List<Map<String, double>>> getMatrix({
    required List<List<double>> origins,
    required List<List<double>> destinations,
  }) {
    return _remoteDataSource.getMatrix(
      origins: origins,
      destinations: destinations,
    );
  }
}
