import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/features/profile/domain/entities/static_data.dart';
import 'package:ride_on/features/profile/domain/usecases/get_static_page_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class StaticPageState extends Equatable {
  @override
  List<Object?> get props => [];
}

class StaticPageInitial extends StaticPageState {}

class StaticPageLoading extends StaticPageState {}

class StaticPageSuccess extends StaticPageState {
  final StaticModel staticModel;

  StaticPageSuccess(this.staticModel);

  @override
  List<Object?> get props => [staticModel];
}

class StaticPageFailure extends StaticPageState {
  final String error;

  StaticPageFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class StaticPageCubits extends Cubit<StaticPageState> {
  final GetStaticPageUseCase _getStaticPageUseCase;

  StaticPageCubits(this._getStaticPageUseCase) : super(StaticPageInitial());

  Future<void> getStaticData({required String pageId}) async {
    try {
      emit(StaticPageLoading());
      final result =
          await _getStaticPageUseCase(StaticPageParams(pageId: pageId));

      switch (result) {
        case Success(:final data):
          emit(StaticPageSuccess(data));
        case Failure(:final exception):
          emit(StaticPageFailure(exception.message));
      }
    } catch (e) {
      emit(StaticPageFailure('Something went wrong'));
    }
  }
}
