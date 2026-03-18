import 'package:equatable/equatable.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Types/use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Repositories/i_profile_repository.dart';
import 'package:riden_user_app/Features/Profile/Domain/Entities/static_data.dart';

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
