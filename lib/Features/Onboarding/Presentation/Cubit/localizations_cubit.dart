import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';

abstract class LanguageState {}

class LanguageInitial extends LanguageState {}

class LanguageLoader extends LanguageState {
  final dynamic language;
  LanguageLoader(this.language);
}

class LanguageLoadFail extends LanguageState {
  final dynamic error;
  LanguageLoadFail({required this.error});
}

class LanguageCubit extends Cubit<LanguageState> {
  LanguageCubit() : super(LanguageInitial());

  void loadCurrentLanguage() {
    var language = sl<StorageService>().getLanguage("lCode");
    emit(LanguageLoader(language));
  }

  void changeLanguage(dynamic language) {
    emit(LanguageLoader(language));
  }

  dynamic currentLanguageCode() {
    return sl<StorageService>().getLanguage("lCode");
  }
}

class LCodeCubit extends Cubit<String> {
  LCodeCubit() : super(sl<StorageService>().getLanguage("lCode") ?? 'ar');

  void changeLanguage(String code) => emit(code);
}
