import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Home/Domain/Entities/category.dart';
import 'package:riden_user_app/Features/Vehicle/Domain/Usecases/get_categories_use_case.dart';

abstract class GetVehicleDataState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GetVehicleInitial extends GetVehicleDataState {}

class GetVehicleLoading extends GetVehicleDataState {}

class GetVehicleSuccess extends GetVehicleDataState {
  final List<ItemTypes> itemTypes;
  final String? selectedId;

  GetVehicleSuccess(this.itemTypes, {this.selectedId});
  @override
  List<Object?> get props => [itemTypes, selectedId];
}

class GetVehcileFailure extends GetVehicleDataState {
  final String error;
  GetVehcileFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class GetVehicleDataCubit extends Cubit<GetVehicleDataState> {
  final GetCategoriesUseCase _getCategoriesUseCase;

  GetVehicleDataCubit(this._getCategoriesUseCase) : super(GetVehicleInitial());

  Future<void> getAllCategories() async {
    try {
      emit(GetVehicleLoading());
      final result = await _getCategoriesUseCase(const NoParams());

      switch (result) {
        case Success(:final data):
          GetAllCategories getAllCategories = GetAllCategories.fromJson(data);
          emit(GetVehicleSuccess(getAllCategories.data!.itemTypes!));
        case Failure(:final exception):
          emit(GetVehcileFailure(exception.message));
      }
    } catch (e) {
      emit(GetVehcileFailure('Something went wrong $e'));
    }
  }

  void resetState() {
    emit(GetVehicleInitial());
  }
}

class VehicleDataUpdate extends Equatable {
  final int vehicleSelectedId;
  final String selectedDriverId;

  const VehicleDataUpdate({
    this.vehicleSelectedId = 0,
    this.selectedDriverId = '',
  });
  VehicleDataUpdate copyWith({
    int? vehicleSelectedId,
    String? selectedDriverId,
  }) {
    return VehicleDataUpdate(
      selectedDriverId: selectedDriverId ?? this.selectedDriverId,
      vehicleSelectedId: vehicleSelectedId ?? this.vehicleSelectedId,
    );
  }

  @override
  List<Object?> get props => [
        vehicleSelectedId,
        selectedDriverId,
      ];
}

class VehicleDataUpdateCubit extends Cubit<VehicleDataUpdate> {
  VehicleDataUpdateCubit() : super(const VehicleDataUpdate());

  void updateVehicleTypeSelectedId(
    int? vehicleSelectedId,
  ) {
    emit(state.copyWith(
      vehicleSelectedId: vehicleSelectedId,
    ));
  }

  void updateDriverdId({String? selectedDriverID}) {
    emit(state.copyWith(selectedDriverId: selectedDriverID));
  }

  void resetState() {
    emit(const VehicleDataUpdate());
  }
}
