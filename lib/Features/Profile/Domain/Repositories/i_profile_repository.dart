import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Features/Profile/Domain/Entities/static_data.dart';
import 'package:riden_user_app/Features/Home/Domain/Entities/general_data.dart';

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
