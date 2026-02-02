import 'package:ride_on/core/types/result.dart';
import 'package:ride_on/features/auth/domain/entities/login_data.dart';
import 'package:ride_on/features/profile/domain/entities/static_data.dart';
import 'package:ride_on/features/home/domain/entities/general_data.dart';

abstract class IProfileRepository {
  Future<Result<LoginModel>> editProfile({
    required Map<String, dynamic> postData,
  });

  Future<Result<Map<String, dynamic>>> deleteAccount();

  Future<Result<Map<String, dynamic>>> uploadProfileImage({
    required Map<String, dynamic> postData,
  });

  Future<Result<StaticModel>> getStaticPage({required String pageId});

  Future<Result<GeneralDataModel>> getGeneralSettings();
}
