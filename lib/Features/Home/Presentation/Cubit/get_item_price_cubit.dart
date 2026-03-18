// ignore_for_file: depend_on_referenced_packages

import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Usecases/get_item_price_use_case.dart';
import 'package:riden_user_app/Features/Booking/Domain/Entities/get_item_price.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/user_current_location_cubit.dart';

abstract class GetItemPriceState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GetItemPriceInitial extends GetItemPriceState {}

class GetItemPriceLoading extends GetItemPriceState {}

class GetItemPriceUpdated extends GetItemPriceState {
  final GetItemPrice? getItemPriceData;

  GetItemPriceUpdated({this.getItemPriceData});

  @override
  List<Object?> get props => [getItemPriceData];
}

class GetItemPriceError extends GetItemPriceState {
  final String? error;
  GetItemPriceError({this.error});

  @override
  List<Object?> get props => [error];
}

class GetItemPriceCubit extends Cubit<GetItemPriceState> {
  final GetItemPriceUseCase _getItemPriceUseCase;

  GetItemPriceCubit(this._getItemPriceUseCase) : super(GetItemPriceInitial());

  Future<void> getItemPrice({
    required int itemTypeId,
    required double distance,
  }) async {
    try {
      emit(GetItemPriceLoading());
      final result = await _getItemPriceUseCase(GetItemPriceParams(
        itemTypeId: itemTypeId,
        distance: distance,
      ));

      switch (result) {
        case Success(:final data):
          emit(GetItemPriceUpdated(
              getItemPriceData: GetItemPrice.fromJson(data)));
        case Failure(:final exception):
          emit(GetItemPriceError(error: exception.message));
      }
    } catch (error) {
      emit(GetItemPriceError(error: '$error'));
    }
  }

  void resetItemPrice() {
    emit(GetItemPriceInitial());
  }
}

class GetDistanceRouteState extends Equatable {
  final List<Map<String, dynamic>> vehicleFares;
  final double? distance;
  final String? error;

  GetDistanceRouteState({
    List<Map<String, dynamic>>? vehicleFares,
    this.distance,
    this.error,
  }) : vehicleFares = vehicleFares ?? [];

  GetDistanceRouteState copyWith({
    List<Map<String, dynamic>>? vehicleFares,
    double? distance,
    String? error,
  }) {
    return GetDistanceRouteState(
      vehicleFares: vehicleFares ?? this.vehicleFares,
      distance: distance ?? this.distance,
      error: error,
    );
  }

  @override
  List<Object?> get props => [vehicleFares, distance, error];
}

class GetDistanceRouteCubit extends Cubit<GetDistanceRouteState> {
  final IHomeRepository _repository;
  GetDistanceRouteCubit(this._repository) : super(GetDistanceRouteState());

  Future<void> getDistanceAndFares({
    required BuildContext context,
    required String pickupLat,
    required String pickupLng,
    required String dropOffLat,
    required String dropOffLng,
  }) async {
    try {
      final vehicleCategories =
          context.read<SetVehicleCategoryCubit>().state.itemList;

      final modesNeeded = vehicleCategories
          .map((item) => item.mode?.toLowerCase() ?? 'driving')
          .toSet();

      final Map<String, Map<String, dynamic>> modeDataMap = {};
      final futures = modesNeeded.map((mode) async {
        try {
          final data = await _fetchDistanceAndDuration(
            pickupLat: pickupLat,
            pickupLng: pickupLng,
            dropOffLat: dropOffLat,
            dropOffLng: dropOffLng,
            mode: mode,
          );
          if (data.isNotEmpty) modeDataMap[mode] = data;
        } catch (e) {
          //
        }
      }).toList();

      await Future.wait(futures);

      List<Map<String, dynamic>> vehicleFares = [];
      double maxDistance = 0.0;

      if (modeDataMap.isEmpty) {
        emit(state.copyWith(error: 'Failed to fetch distance data'));
        return;
      }

      for (int i = 0; i < vehicleCategories.length; i++) {
        final category = vehicleCategories[i];
        final mode = category.mode?.toLowerCase() ?? 'driving';
        final data = modeDataMap[mode];

        if (data == null || data.isEmpty) {
          continue;
        }

        final double distanceInKm = data['distance'] ?? 0.0;
        String duration = data['duration'] ?? "";

        int extraMinutes = (i % 2 == 0) ? 2 : 5;

        int originalMinutes = 0;
        final durationParts = duration.split(" ");
        for (int j = 0; j < durationParts.length; j++) {
          if (durationParts[j].contains("min") && j > 0) {
            originalMinutes = int.tryParse(durationParts[j - 1]) ?? 0;
            break;
          }
        }

        final newMinutes = originalMinutes + extraMinutes;
        if (originalMinutes > 0) {
          duration = duration.replaceFirst(
            RegExp(r'\d+\s*min'),
            '$newMinutes min',
          );
        }

        final farePerKm = double.tryParse(category.farePerKm.toString()) ?? 0.0;
        final fare = (distanceInKm * farePerKm).ceil();

        vehicleFares.add({
          "vehicleName": category.name,
          "fare": fare.toString(),
          "distance": distanceInKm.toStringAsFixed(2),
          "duration": duration,
          "image": category.image,
          "id": category.id,
        });

        maxDistance = maxDistance < distanceInKm ? distanceInKm : maxDistance;
      }

      if (vehicleFares.isEmpty) {
        emit(state.copyWith(error: 'No vehicle fares calculated'));
        return;
      }

      emit(state.copyWith(
          vehicleFares: vehicleFares, distance: maxDistance, error: null));
    } catch (e) {
      emit(state.copyWith(error: 'Failed to calculate fares: $e'));
    }
  }

  Future<Map<String, dynamic>> _fetchDistanceAndDuration({
    required String pickupLat,
    required String pickupLng,
    required String dropOffLat,
    required String dropOffLng,
    required String mode,
  }) async {
    try {
      final result = await _repository.getRouteDirections(
        originLat: double.parse(pickupLat),
        originLng: double.parse(pickupLng),
        destLat: double.parse(dropOffLat),
        destLng: double.parse(dropOffLng),
        mode: mode,
      );

      if (result.isNotEmpty) {
        final distanceMeters =
            (result['distanceMeters'] as num?)?.toDouble() ?? 0;
        final durationSeconds =
            (result['durationSeconds'] as num?)?.toDouble() ?? 0;
        final distanceInKm = distanceMeters / 1000;
        final mins = (durationSeconds / 60).round();
        final durationText =
            mins >= 60 ? '${mins ~/ 60} hr ${mins % 60} min' : '$mins min';

        return {
          "distance": distanceInKm,
          "duration": durationText,
        };
      }
    } catch (e) {
      debugPrint('Error fetching distance/duration: $e');
    }

    return {};
  }

  void removeDistanceState() {
    emit(GetDistanceRouteState(vehicleFares: const []));
  }
}
