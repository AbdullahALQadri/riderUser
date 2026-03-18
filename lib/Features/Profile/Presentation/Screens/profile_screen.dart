import 'dart:convert';
import 'dart:io';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Auth/Domain/Entities/login_data.dart'
    as logmod;

import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/email_otp_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/user_authenticate_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/phone_update_screen.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/email_update_screen.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Cubit/edit_profile_cubit.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';

import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Core/Mixins/form_mixin.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/update_ride_request_parameter.dart';
import '../Widgets/profile_avatar_section.dart';
import '../Widgets/editable_text_field.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> with FormMixin {
  File? image;
  final picker = ImagePicker();
  GlobalKey buttonKey = GlobalKey();

  TextEditingController textEditingEditProfileNameController =
      TextEditingController();
  TextEditingController textEditingEditProfileEmailController =
      TextEditingController();
  TextEditingController textEditingEditProfileNumberController =
      TextEditingController();

  late final FocusNode _nameFocusNode;

  @override
  void dispose() {
    textEditingEditProfileNameController.dispose();
    textEditingEditProfileEmailController.dispose();
    textEditingEditProfileNumberController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _nameFocusNode = createFocusNode();

    textEditingEditProfileNameController.text =
        loginModel?.data?.firstName ?? "";

    textEditingEditProfileNumberController.text = loginModel?.data?.phone ?? "";
    textEditingEditProfileEmailController.text = loginModel?.data?.email ?? "";
    context.read<SetCountryCubit>().setCountry(
        dialCode: loginModel?.data?.phoneCountry ?? "+91",
        countryCode: loginModel?.data?.defaultCountry ?? "IN");
  }

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      final base64Img = await compressAndUploadImage(pickedFile.path);
      setState(() {
        image = File(pickedFile.path);
      });
      // ignore_for_file: use_build_context_synchronously
      context.read<UpdateProfileCubit>().uploadProfileImage(postData: {
        "profile_image": base64Img,
      });
    }
  }

  List<String> optionsList = ["male", "female", "others"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteColor,
      appBar: CustomAppBarNew(
        title: "Edit Profile",
        onBackTap: () {
          goBack();
        },
      ),
      body: BlocBuilder<UpdateProfileCubit, UpdateProfileState>(
          builder: (context, state) {
        if (state is UpdateProfileLoading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Widgets.showLoader(context);
          });
        } else if (state is UpdateProfileSuccess) {
          Widgets.hideLoder(context);
          loginModel = logmod.LoginModel(
              data: logmod.Data.fromJson(state.loginModel.data!.toJson()));
          loginModel = loginModel;
          sl<StorageService>()
              .put("UserData", jsonEncode(loginModel!.toJson()));
          context.read<UpdateProfileCubit>().clear();
          context
              .read<NameCubit>()
              .updateName("${state.loginModel.data!.firstName}");

          showToastMessage(state.loginModel.message ?? "");
        } else if (state is UpdateProfileImageSuccess) {
          Widgets.hideLoder(context);

          loginModel!.data!.profileImageSetter = state.imageUrl;
          myImage = state.imageUrl;
          context
              .read<BookRideRealTimeDataBaseCubit>()
              .updateUserImageUrl(userImageUrl: state.imageUrl);

          context
              .read<UpdateRideRequestParameterCubit>()
              .updateFirebaseUserParameter(
                  rideId: context
                      .read<BookRideRealTimeDataBaseCubit>()
                      .state
                      .rideId,
                  userParameter: {"userImageUrl": state.imageUrl});

          context.read<MyImageCubit>().updateMyImage(myImage);
          sl<StorageService>()
              .put("UserData", jsonEncode(loginModel!.toJson()));
        } else if (state is UpdateProfileFailed) {
          Widgets.hideLoder(context);

          showErrorToastMessage(state.error);
          context.read<UpdateProfileCubit>().clear();
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(children: [
            const SizedBox(height: 30),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ProfileAvatarSection(
                      buttonKey: buttonKey,
                      onEditTap: () {
                        getButtonPosition(buttonKey);
                      },
                    ),
                    const SizedBox(height: 30),
                    EditableTextField(
                      icons: Icon(Icons.person_2_outlined,
                          color: notifires.getGrey2whiteColor),
                      hint: "Enter Your Name".translate(context),
                      controller: textEditingEditProfileNameController,
                      inputType: TextInputType.name,
                      focusNode: _nameFocusNode,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _nameFocusNode.unfocus(),
                    ),
                    const SizedBox(height: 20),
                    BlocBuilder<EmailOtpCubit, EmailOtpState>(
                        builder: (context, state) {
                      if (state is OtpSuccessForChangeEmailSate) {
                        textEditingEditProfileEmailController.text =
                            state.loginModel.data?.email ?? "";
                        context
                            .read<EmailCubit>()
                            .updateEmail(state.loginModel.data?.email ?? "");
                      }
                      return EditableTextField(
                        icons: Icon(Icons.email_outlined,
                            color: notifires.getGrey2whiteColor),
                        hint: "Enter Your Email".translate(context),
                        controller: textEditingEditProfileEmailController,
                        onEditTap: () {
                          goTo(const EmailUpdateScreen());
                        },
                      );
                    }),
                    const SizedBox(height: 20),
                    EditableTextField(
                      icons: Icon(Icons.call_outlined,
                          color: notifires.getGrey2whiteColor),
                      hint: "Enter Your Mobile".translate(context),
                      controller: textEditingEditProfileNumberController,
                      onEditTap: () {
                        context.read<SetCountryCubit>().setCountry(
                            dialCode: loginModel?.data?.phoneCountry ?? "+91",
                            countryCode:
                                loginModel?.data?.defaultCountry ?? "IN");
                        goTo(PhoneUpdateScreen(
                            phone:
                                textEditingEditProfileNumberController.text));
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            CustomsButtons(
                textColor: blackColor,
                text: "Update Profile".translate(context),
                backgroundColor: themeColor,
                onPressed: () {
                  context
                      .read<UpdateProfileCubit>()
                      .updateProfileMethod(postData: {
                    "first_name": textEditingEditProfileNameController.text,
                  });
                }),
            const SizedBox(
              height: 50,
            )
          ]),
        );
      }),
    );
  }

  void showImagePickerPopup(BuildContext context, Offset offset) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
          offset.dx, offset.dy, offset.dx + 10, offset.dy + 10),
      items: [
        PopupMenuItem(
          child: Row(
            children: [
              Icon(Icons.camera_alt, color: themeColor),
              const SizedBox(width: 10),
              Text("Camera".translate(context)),
            ],
          ),
          onTap: () {
            pickImage(ImageSource.camera);
          },
        ),
        PopupMenuItem(
          child: Row(
            children: [
              Icon(Icons.photo, color: themeColor),
              const SizedBox(width: 10),
              Text("Gallery".translate(context)),
            ],
          ),
          onTap: () {
            pickImage(ImageSource.gallery);
          },
        ),
      ],
      elevation: 10,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    );
  }

  void getButtonPosition(GlobalKey key) {
    final RenderBox renderBox =
        key.currentContext!.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    showImagePickerPopup(context, offset);
  }
}
