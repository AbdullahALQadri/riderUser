import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart';
import 'package:riden_user_app/Core/Types/result.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:riden_user_app/Features/Profile/Domain/Usecases/edit_profile_use_case.dart';
import 'package:riden_user_app/Features/Profile/Domain/Usecases/upload_image_use_case.dart';

abstract class UpdateProfileState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UpdateProfileInitial extends UpdateProfileState {}

class UpdateProfileLoading extends UpdateProfileState {}

class UpdateProfileFailed extends UpdateProfileState {
  final String error;

  UpdateProfileFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class UpdateProfileSuccess extends UpdateProfileState {
  final LoginModel loginModel;

  UpdateProfileSuccess(this.loginModel);
  @override
  List<Object?> get props => [loginModel];
}

class UpdateProfileImageSuccess extends UpdateProfileState {
  final String imageUrl;

  UpdateProfileImageSuccess(this.imageUrl);
  @override
  List<Object?> get props => [imageUrl];
}

class UpdateProfileCubit extends Cubit<UpdateProfileState> {
  final EditProfileUseCase _editProfileUseCase;
  final UploadImageUseCase _uploadImageUseCase;

  UpdateProfileCubit(this._editProfileUseCase, this._uploadImageUseCase)
      : super(UpdateProfileInitial());

  Future<void> updateProfileMethod(
      {required Map<String, dynamic> postData}) async {
    try {
      emit(UpdateProfileLoading());
      final result = await _editProfileUseCase(postData);

      switch (result) {
        case Success(:final data):
          emit(UpdateProfileSuccess(data));
        case Failure(:final exception):
          emit(UpdateProfileFailed(exception.message));
      }
    } catch (e) {
      emit(UpdateProfileFailed('Something went wrong'));
    }
  }

  Future<void> uploadProfileImage(
      {required Map<String, dynamic> postData}) async {
    try {
      emit(UpdateProfileLoading());
      final result = await _uploadImageUseCase(postData);

      switch (result) {
        case Success(:final data):
          emit(UpdateProfileImageSuccess(
              data['data']?['profile_image_url']?.toString() ?? ''));
        case Failure(:final exception):
          emit(UpdateProfileFailed(exception.message));
      }
    } catch (e) {
      emit(UpdateProfileFailed('Something went wrong'));
    }
  }

  void clear() {
    emit(UpdateProfileInitial());
  }
}

class NameCubit extends Cubit<String> {
  NameCubit() : super('');

  void updateName(String newName) {
    emit(newName);
  }

  void removeName() {
    emit('');
  }
}

class GenderCubit extends Cubit<String> {
  GenderCubit() : super('');

  void genderUpdate({String? gender}) {
    emit(gender!);
  }

  void genderResetState() {
    emit('');
  }
}

class EmailCubit extends Cubit<String> {
  EmailCubit() : super('');

  void updateEmail(String newEmail) {
    emit(newEmail);
  }

  void emailReset() {
    emit('');
  }
}

class MyImageCubit extends Cubit<String> {
  MyImageCubit() : super('');

  void updateMyImage(String newImage) {
    emit(newImage);
  }

  void imageReset() {
    emit('');
  }
}

class PhoneCubit extends Cubit<String> {
  PhoneCubit() : super('');

  void updatePhone(String newPhone) {
    emit(newPhone);
  }

  void phoneReset() {
    emit('');
  }
}
