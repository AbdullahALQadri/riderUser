import 'package:equatable/equatable.dart';
import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/core/types/use_case.dart';
import 'package:ride_on/features/profile/domain/repositories/i_profile_repository.dart';
import 'package:ride_on/features/profile/domain/entities/static_data.dart';

class GetStaticPageUseCase extends UseCase<StaticModel, StaticPageParams> {
  final IProfileRepository _repository;

  GetStaticPageUseCase(this._repository);

  @override
  Future<Result<StaticModel>> call(StaticPageParams params) {
    return _repository.getStaticPage(pageId: params.pageId);
  }
}

class StaticPageParams extends Equatable {
  final String pageId;

  const StaticPageParams({required this.pageId});

  @override
  List<Object?> get props => [pageId];
}
