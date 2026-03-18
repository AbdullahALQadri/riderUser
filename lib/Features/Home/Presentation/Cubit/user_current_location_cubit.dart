import 'dart:async';
import 'package:riden_user_app/Features/Home/Domain/Entities/category.dart';
import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:riden_user_app/Core/Services/location_service.dart';

abstract class LocationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LocationInitial extends LocationState {}

class LocationLoading extends LocationState {}

class LocationSucess extends LocationState {
  final double? latitude;
  final double? longitude;

  LocationSucess({
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

// ignore: must_be_immutable
class LocationFailure extends LocationState {
  String? error;
  LocationFailure({this.error});
  @override
  List<Object?> get props => [error];
}

class LocationUserCubit extends Cubit<LocationState> {
  LocationUserCubit() : super(LocationInitial());
  late StreamSubscription<Position> positionStreamSubscription;

  void startLiveLocationTracking({bool? ischeckedLoading}) async {
    try {
      if (ischeckedLoading == true) {
        emit(LocationLoading());
      }

      LocationPermission permission = await _checkPermissions();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      );

      updateUserLocation(position);
    } catch (e) {
      emit(LocationFailure(error: "$e"));
    }
  }

  Future<LocationPermission> _checkPermissions() async {
    return await LocationService().checkAndRequestPermission();
  }

  Timer? _debounceTimer; // Add a timer

  void updateUserLocation(Position position) {
    try {
      if (_debounceTimer?.isActive ?? false) {
        _debounceTimer!.cancel();
      }

      _debounceTimer = Timer(const Duration(seconds: 1), () {
        emit(LocationSucess(
            latitude: position.latitude, longitude: position.longitude));
      });
    } catch (err) {
      emit(LocationFailure(error: "$err"));
    }
  }

  void removeState() {
    emit(LocationInitial());
  }
}

abstract class UpdateCurrentAddressState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UpdateCurrentAddresInitial extends UpdateCurrentAddressState {}

class UpdateCurrentAddressLoading extends UpdateCurrentAddressState {}

class UpdateCurrentAddressFailed extends UpdateCurrentAddressState {}

class UpdateCurrentAddresSuccess extends UpdateCurrentAddressState {
  final String? currentAddress;
  final double? lat;
  final double? lng;
  UpdateCurrentAddresSuccess({this.currentAddress, this.lat, this.lng});

  @override
  List<Object?> get props => [currentAddress, lat, lng];
}

class UpdateCurrentAddressCubit extends Cubit<UpdateCurrentAddressState> {
  final IHomeRepository _repository;
  UpdateCurrentAddressCubit(this._repository)
      : super(UpdateCurrentAddresInitial());

  Future<void> getAddressFromLatLng(
      {double? latitude, double? longitude}) async {
    try {
      emit(UpdateCurrentAddressLoading());

      if (latitude != null && longitude != null) {
        final address = await _repository.reverseGeocode(
            latitude: latitude, longitude: longitude);
        if (address != null) {
          emit(UpdateCurrentAddresSuccess(
              currentAddress: address, lat: latitude, lng: longitude));
        } else {
          emit(UpdateCurrentAddressFailed());
        }
      }
    } catch (e) {
      emit(UpdateCurrentAddressFailed());
    }
  }

  void removeAddress() {
    emit(UpdateCurrentAddresInitial());
  }
}

abstract class UpdateSearchMapAddressState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UpdateSearchMapAddresInitial extends UpdateSearchMapAddressState {}

class UpdateSearchMapAddresSuccess extends UpdateSearchMapAddressState {
  final String? currentAddress;
  final double? lat;
  final double? lng;
  UpdateSearchMapAddresSuccess({this.currentAddress, this.lat, this.lng});

  @override
  List<Object?> get props => [currentAddress, lat, lng];
}

class UpdateSearchMapAddressCubit extends Cubit<UpdateSearchMapAddressState> {
  final IHomeRepository _repository;
  UpdateSearchMapAddressCubit(this._repository)
      : super(UpdateSearchMapAddresInitial());

  Future<void> getAddressFromLatLng(
      {double? latitude, double? longitude}) async {
    try {
      if (latitude != null && longitude != null) {
        final address = await _repository.reverseGeocode(
            latitude: latitude, longitude: longitude);
        if (address != null) {
          emit(UpdateSearchMapAddresSuccess(
              currentAddress: address, lat: latitude, lng: longitude));
        }
      }
    } catch (e) {
      //
    }
  }

  void removeAddress() {
    emit(UpdateSearchMapAddresInitial());
  }
}

class GetSuggestionAddressState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AddressSuggestion {
  final String description;
  final double lat;
  final double lng;

  const AddressSuggestion({
    required this.description,
    required this.lat,
    required this.lng,
  });
}

class GetSuggestionAddressSuccess extends GetSuggestionAddressState {
  final List<AddressSuggestion>? suggestions;
  GetSuggestionAddressSuccess({this.suggestions});
  @override
  List<Object?> get props => [suggestions];
}

class GetSuggestionAddressCubit extends Cubit<GetSuggestionAddressState> {
  final IHomeRepository _repository;
  GetSuggestionAddressCubit(this._repository)
      : super(GetSuggestionAddressState());

  Future<void> getSuggestions(String query,
      {double? proximityLat, double? proximityLng}) async {
    if (query.isEmpty) {
      emit(GetSuggestionAddressSuccess(suggestions: const []));
      return;
    }

    try {
      final results = await _repository.searchAutocomplete(
        query,
        proximityLat: proximityLat,
        proximityLng: proximityLng,
      );
      final suggestions = results
          .map((s) => AddressSuggestion(
                description: s['description'] as String,
                lat: (s['lat'] as num).toDouble(),
                lng: (s['lng'] as num).toDouble(),
              ))
          .toList();
      emit(GetSuggestionAddressSuccess(suggestions: suggestions));
    } catch (e) {
      emit(GetSuggestionAddressSuccess(suggestions: const []));
    }
  }

  void removeAddress() {
    emit(GetSuggestionAddressSuccess(suggestions: const []));
  }
}

class GetCordinatesState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GetCordinatesSuccess extends GetCordinatesState {
  final String? lattiude;
  final String? longitude;
  final String? address;

  GetCordinatesSuccess({this.lattiude, this.longitude, this.address});
  @override
  List<Object?> get props => [lattiude, longitude];
}

class GetCordinatesFailure extends GetCordinatesState {
  final String? error;

  GetCordinatesFailure({
    this.error,
  });
  @override
  List<Object?> get props => [error];
}

class GetCordinatesCubit extends Cubit<GetCordinatesState> {
  final IHomeRepository _repository;
  GetCordinatesCubit(this._repository) : super(GetCordinatesState());

  Future<void> getCoordinates(
      {required String address, bool? checkStatus}) async {
    try {
      final result = await _repository.forwardGeocode(address);
      if (result != null) {
        emit(GetCordinatesSuccess(
          lattiude: result['lat'].toString(),
          longitude: result['lng'].toString(),
        ));
      } else {
        emit(GetCordinatesFailure(error: "No results found"));
      }
    } catch (e) {
      emit(GetCordinatesFailure(error: "Exception: $e"));
    }
  }

  void removeCordinates() {
    emit(GetCordinatesSuccess(lattiude: "", longitude: ""));
  }
}

class SelectedAddressState extends Equatable {
  final String selectedPickupAddress;
  final String selectedDropOffAddress;
  final bool isCheckedSelectedPickup;
  final bool isCheckedSelectedDropOff;
  final bool icheckedCrossIconPickup;
  final bool ischeckedCrossIconDropOff;
  final bool ischeckedPickupSuggestion;
  final bool ischekcedDropOffSuggestion;

  const SelectedAddressState(
      {this.selectedPickupAddress = "",
      this.selectedDropOffAddress = "",
      this.ischeckedPickupSuggestion = false,
      this.ischekcedDropOffSuggestion = false,
      this.icheckedCrossIconPickup = false,
      this.ischeckedCrossIconDropOff = false,
      this.isCheckedSelectedDropOff = false,
      this.isCheckedSelectedPickup = false});

  SelectedAddressState copyWith(
      {String? selectedPickupAddress,
      String? selectedDropOffAddress,
      bool? isCheckedSelectedDropOff,
      bool? ischeckedPickupSuggestion,
      bool? ischekcedDropOffSuggestion,
      bool? isCheckedSelectedPickup,
      bool? icheckedCrossIconPickup,
      bool? ischeckedCrossIconDropOff}) {
    return SelectedAddressState(
        ischeckedPickupSuggestion:
            ischeckedPickupSuggestion ?? this.ischeckedPickupSuggestion,
        ischekcedDropOffSuggestion:
            ischekcedDropOffSuggestion ?? this.ischekcedDropOffSuggestion,
        ischeckedCrossIconDropOff:
            ischeckedCrossIconDropOff ?? this.ischeckedCrossIconDropOff,
        icheckedCrossIconPickup:
            icheckedCrossIconPickup ?? this.icheckedCrossIconPickup,
        isCheckedSelectedDropOff:
            isCheckedSelectedDropOff ?? this.isCheckedSelectedDropOff,
        isCheckedSelectedPickup:
            isCheckedSelectedPickup ?? this.isCheckedSelectedPickup,
        selectedPickupAddress:
            selectedPickupAddress ?? this.selectedPickupAddress,
        selectedDropOffAddress:
            selectedDropOffAddress ?? this.selectedDropOffAddress);
  }

  @override
  List<Object?> get props => [
        selectedPickupAddress,
        selectedDropOffAddress,
        isCheckedSelectedDropOff,
        isCheckedSelectedPickup,
        ischeckedCrossIconDropOff,
        icheckedCrossIconPickup,
        ischeckedPickupSuggestion,
        ischekcedDropOffSuggestion
      ];
}

class SelectedAddressCubit extends Cubit<SelectedAddressState> {
  SelectedAddressCubit() : super(const SelectedAddressState());

  final TextEditingController pickupAddressController = TextEditingController();
  final TextEditingController dropOffAddressController =
      TextEditingController();

  void updateSelectePickupdSuggestion({
    bool? ischeckedPickupSuggestion,
  }) {
    emit(state.copyWith(
      ischeckedPickupSuggestion: ischeckedPickupSuggestion,
    ));
  }

  void updateSelecteDropOffdSuggestion({
    bool? ischekcedDropOffSuggestion,
  }) {
    emit(state.copyWith(
      ischekcedDropOffSuggestion: ischekcedDropOffSuggestion,
    ));
  }

  void removeSelectePickupdSuggestion() {
    emit(state.copyWith(ischeckedPickupSuggestion: false));
  }

  void removeSelecteDropOffdSuggestion() {
    emit(state.copyWith(
      ischekcedDropOffSuggestion: false,
    ));
  }

  void updateSelectePickupdAddress({
    String? selectedPickupAddress,
  }) {
    emit(state.copyWith(
      selectedPickupAddress: selectedPickupAddress,
    ));
  }

  void updateSelecteDropOffdAddress({
    String? selectedDropOffAddress,
  }) {
    emit(state.copyWith(
      selectedDropOffAddress: selectedDropOffAddress,
    ));
  }

  void updateIsSelectePickupdAddress({
    bool? isCheckedSelectedPickup,
  }) {
    emit(state.copyWith(
      isCheckedSelectedPickup: isCheckedSelectedPickup,
    ));
  }

  void updateIsSelectedDropOffAddress({
    bool? isCheckedSelectedDropOff,
  }) {
    emit(state.copyWith(
      isCheckedSelectedDropOff: isCheckedSelectedDropOff,
    ));
  }

  void updateIsCrossIconSelectePickup({
    bool? icheckedCrossIconPickup,
  }) {
    emit(state.copyWith(
      icheckedCrossIconPickup: icheckedCrossIconPickup,
    ));
  }

  void updateIsCrossIconSelectedDropOff({
    bool? ischeckedCrossIconDropOff,
  }) {
    emit(state.copyWith(
      ischeckedCrossIconDropOff: ischeckedCrossIconDropOff,
    ));
  }

  void removeIsCrossIconSelectePickupd() {
    emit(const SelectedAddressState(icheckedCrossIconPickup: false));
  }

  void removeIsCrosssIconSelectedDropOff() {
    emit(const SelectedAddressState(ischeckedCrossIconDropOff: false));
  }

  void removeIsSelectePickupdAddress() {
    emit(const SelectedAddressState(isCheckedSelectedPickup: false));
  }

  void removeIsSelectedDropOffAddress() {
    emit(const SelectedAddressState(isCheckedSelectedDropOff: false));
  }

  void removeSelectedPickupAddress() {
    emit(const SelectedAddressState(selectedPickupAddress: ""));
  }

  void removeSelectedDropOffAddress() {
    emit(const SelectedAddressState(selectedDropOffAddress: ""));
  }

  void resetAllParameter() {
    emit(const SelectedAddressState());
  }
}

class SetVehicleCategoryState extends Equatable {
  final List<ItemTypes> itemList;

  const SetVehicleCategoryState({this.itemList = const []});

  SetVehicleCategoryState copyWith({List<ItemTypes>? itemList}) {
    return SetVehicleCategoryState(
      itemList: itemList ?? this.itemList,
    );
  }

  bool shouldRebuild(SetVehicleCategoryState previousState) {
    return itemList != previousState.itemList;
  }

  @override
  List<Object?> get props => [itemList];
}

class SetVehicleCategoryCubit extends Cubit<SetVehicleCategoryState> {
  SetVehicleCategoryCubit() : super(const SetVehicleCategoryState());

  void updateSetVehicleCategoryList(List<ItemTypes>? itemList) {
    emit(state.copyWith(
      itemList: itemList,
    ));
  }

  void resetState() {
    emit(const SetVehicleCategoryState());
  }
}
