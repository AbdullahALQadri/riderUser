import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Sos/Domain/Usecases/get_sos_use_case.dart';
import 'package:riden_user_app/Features/Sos/Domain/Entities/sos_data.dart';

abstract class SosState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SosInitial extends SosState {}

class SosLoading extends SosState {}

class SosSuccess extends SosState {
  final SosData sosData;
  SosSuccess(this.sosData);

  @override
  List<Object?> get props => [sosData];
}

class SosFailed extends SosState {
  final String error;
  SosFailed(this.error);

  @override
  List<Object?> get props => [error];
}

class SosCubit extends Cubit<SosState> {
  final GetSosUseCase _getSosUseCase;

  SosCubit(this._getSosUseCase) : super(SosInitial());

  Future<void> getSosList() async {
    emit(SosLoading());
    try {
      final result = await _getSosUseCase(const NoParams());

      switch (result) {
        case Success(:final data):
          emit(SosSuccess(data));
        case Failure(:final exception):
          emit(SosFailed(exception.message));
      }
    } catch (e) {
      emit(SosFailed(e.toString()));
    }
  }
}
