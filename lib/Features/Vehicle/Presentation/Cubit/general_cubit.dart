import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Home/Domain/Entities/general_data.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/get_general_settings_use_case.dart';

abstract class GeneralState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GeneralInitial extends GeneralState {}

class GeneralLoading extends GeneralState {}

class GeneralSuccess extends GeneralState {
  final GeneralDataModel generalDataModel;

  GeneralSuccess(this.generalDataModel);
  @override
  List<Object?> get props => [generalDataModel];
}

class GeneralFailed extends GeneralState {
  final String error;

  GeneralFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class GeneralCubit extends Cubit<GeneralState> {
  final GetGeneralSettingsUseCase _getGeneralSettingsUseCase;
  final SessionManager _sessionManager;
  final StorageService _storage;

  GeneralCubit(
    this._getGeneralSettingsUseCase,
    this._sessionManager,
    this._storage,
  ) : super(GeneralInitial());

  Future<void> fetchGeneralSetting(BuildContext context) async {
    try {
      final result = await _getGeneralSettingsUseCase(const NoParams());

      switch (result) {
        case Success(:final data):
          final metaData = data.data?.metaData;
          _sessionManager.setCurrency(metaData?.generalDefaultCurrency ?? '');
          _storage.put('currency', _sessionManager.currency);

          context
              .read<FirebaseUpdateIntervalCubit>()
              .update(metaData?.firebaseUpdateInterval ?? '');
          context
              .read<LocationAccuracyThresholdCubit>()
              .update(metaData?.locationAccuracyThreshold ?? '3');
          context
              .read<BackgroundLocationIntervalCubit>()
              .update(metaData?.backgroundLocationInterval ?? '');
          context
              .read<UseGoogleBeforePickupCubit>()
              .update(metaData?.useGoogleBeforePickup ?? '');
          context
              .read<DriverSearchIntervalCubit>()
              .update(metaData?.driverSearchInterval ?? '60');
          context
              .read<UseGoogleAfterPickupCubit>()
              .update(metaData?.useGoogleAfterPickup ?? '');
          context
              .read<UseGoogleSourceDestination>()
              .update(metaData?.useGoogleSourceDestination ?? '');
          context
              .read<MinimumHitsTimeToUpdateTime>()
              .update(metaData?.minimumHitsTime ?? '');
          context.read<LastActiveApp>().update(metaData?.lastActiveApp ?? '');

          _storage.put('backgroundUpdatedLocation',
              context.read<BackgroundLocationIntervalCubit>().state.value);
          _storage.put('firebaseUpdatedLocation',
              context.read<FirebaseUpdateIntervalCubit>().state.value);

          emit(GeneralSuccess(data));
        case Failure(:final exception):
          emit(GeneralFailed(exception.message));
      }
    } catch (e) {
      emit(GeneralFailed('Something went wrong'));
    }
  }
}

abstract class SimpleState<T> extends Equatable {
  final T value;
  const SimpleState(this.value);

  @override
  List<Object?> get props => [value];
}

class SimpleInitial<T> extends SimpleState<T> {
  const SimpleInitial(super.value);
}

class FirebaseUpdateIntervalCubit extends Cubit<SimpleState<String?>> {
  FirebaseUpdateIntervalCubit() : super(const SimpleInitial(null));

  void update(String? val) => emit(SimpleInitial(val));
}

class LocationAccuracyThresholdCubit extends Cubit<SimpleState<String?>> {
  LocationAccuracyThresholdCubit() : super(const SimpleInitial(null));

  void update(String? val) => emit(SimpleInitial(val));
}

class BackgroundLocationIntervalCubit extends Cubit<SimpleState<String?>> {
  BackgroundLocationIntervalCubit() : super(const SimpleInitial(null));

  void update(String? val) => emit(SimpleInitial(val));
}

class DriverSearchIntervalCubit extends Cubit<SimpleState<String?>> {
  DriverSearchIntervalCubit() : super(const SimpleInitial(null));

  void update(String? val) => emit(SimpleInitial(val));
}

class UseGoogleBeforePickupCubit extends Cubit<SimpleState<String?>> {
  UseGoogleBeforePickupCubit() : super(const SimpleInitial(null));

  void update(String? val) => emit(SimpleInitial(val));
}

class UseGoogleAfterPickupCubit extends Cubit<SimpleState<String?>> {
  UseGoogleAfterPickupCubit() : super(const SimpleInitial(null));

  void update(String? val) => emit(SimpleInitial(val));
}

class MinimumHitsTimeToUpdateTime extends Cubit<SimpleState<String?>> {
  MinimumHitsTimeToUpdateTime() : super(const SimpleInitial(null));

  void update(String? val) => emit(SimpleInitial(val));
}

class UseGoogleSourceDestination extends Cubit<SimpleState<String?>> {
  UseGoogleSourceDestination() : super(const SimpleInitial(null));

  void update(String? val) => emit(SimpleInitial(val));
}

class LastActiveApp extends Cubit<SimpleState<String?>> {
  LastActiveApp() : super(const SimpleInitial(null));

  void update(String? val) => emit(SimpleInitial(val));
}
