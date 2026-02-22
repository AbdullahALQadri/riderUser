// ignore: file_names
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Screens/auth_tabs_screen.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Auth/Presentation/Cubit/logout_cubit.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Cubit/edit_profile_cubit.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Screens/static_screen.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/update_ride_request_parameter.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Screens/profile_screen.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Screens/setting_screen.dart';
import 'package:riden_user_app/Features/History/Presentation/Screens/history_screen.dart';

import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key});

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MyImageCubit>().updateMyImage(myImage);
      context
          .read<BookRideRealTimeDataBaseCubit>()
          .updateUserImageUrl(userImageUrl: myImage);
      context
          .read<UpdateRideRequestParameterCubit>()
          .updateFirebaseUserParameter(
              rideId:
                  context.read<BookRideRealTimeDataBaseCubit>().state.rideId,
              userParameter: {"userImageUrl": myImage});
      context.read<NameCubit>().updateName(loginModel?.data?.firstName ?? "");
      context.read<EmailCubit>().updateEmail(loginModel?.data?.email ?? "");
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return ClipRRect(
      borderRadius: BorderRadius.horizontal(
        left: isRtl ? const Radius.circular(50) : Radius.zero,
        right: !isRtl ? const Radius.circular(50) : Radius.zero,
      ),
      child: Drawer(
        width: MediaQuery.of(context).size.width * 0.6,
        backgroundColor: whiteColor,
        surfaceTintColor: whiteColor,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 50),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Row(children: [
                      Icon(Icons.arrow_back_ios_new,
                          color: blackColor, size: 15),
                      const SizedBox(width: 4),
                      Text("Back".translate(context),
                          style: heading3Grey1(context))
                    ]),
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      goTo(const EditProfile());
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BlocBuilder<MyImageCubit, String>(
                            builder: (context, imageUrl) {
                          return imageUrl.isEmpty
                              ? Icon(
                                  CupertinoIcons.profile_circled,
                                  size: 60,
                                  color: blackColor,
                                )
                              : SizedBox(
                                  height: 60,
                                  width: 60,
                                  child: ClipOval(
                                    child: myNetworkImage(imageUrl),
                                  ),
                                );
                        }),
                        const SizedBox(height: 10),
                        BlocBuilder<NameCubit, String>(
                            builder: (context, name) {
                          return Row(
                            children: [
                              Text(name,
                                  style: headingBlack(context)
                                      .copyWith(fontSize: 14)),
                            ],
                          );
                        }),
                        BlocBuilder<EmailCubit, String>(
                            builder: (context, email) {
                          return Row(
                            children: [
                              Text(email,
                                  style: headingBlack(context)
                                      .copyWith(fontSize: 14)),
                            ],
                          );
                        }),
                        const SizedBox(height: 30),
                      ],
                    ),
                  )
                ],
              ),
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: CustomRowItem(
                    imagePath: "assets/images/history_image.svg",
                    title: "History".translate(context),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const HistoryScreen()));
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Divider(color: grey5),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: CustomRowItem(
                    imagePath: "assets/images/About Us.svg",
                    title: "About Us".translate(context),
                    onTap: () {
                      Navigator.of(context).pop();
                      goTo(const StaticScreen(
                        data: "About Us",
                        isBack: true,
                      ));
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Divider(
                  color: grey5,
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: CustomRowItem(
                    imagePath: "assets/images/Settings.svg",
                    title: "Settings".translate(context),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const SettingScreen()));
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Divider(
                  color: grey5,
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: CustomRowItem(
                    imagePath: "assets/images/Help and Support.svg",
                    title: "Help and Support".translate(context),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const StaticScreen(
                                    data: "Help and Support",
                                    isBack: true,
                                  )));
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Divider(
                  color: grey5,
                ),
                const SizedBox(height: 4),
                BlocConsumer<LogoutCubit, LogoutState>(
                  listener: (context, state) {
                    if (state is LogoutFailure) {
                      showErrorToastMessage("Logout Failed: ${state.error}");
                    } else if (state is LogoutSuccess) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const AuthTabsScreen(initialTabIndex: 0)));
                    }
                  },
                  builder: (context, state) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: CustomRowItem(
                        imagePath: "assets/images/Logout.svg",
                        title: "Logout".translate(context),
                        onTap: () {
                          showDynamicBottomSheets(context,
                              title: "Logout"
                                  .translate(context)
                                  .translate(context),
                              description: "Are you sure You Want to Logout?"
                                  .translate(context)
                                  .translate(context),
                              firstButtontxt: "Cancel".translate(context),
                              secondButtontxt: "Yes".translate(context),
                              onpressed: () {
                            Navigator.pop(context);
                          }, onpressed1: () async {
                            token = "";
                            context.read<LogoutCubit>().logout(context);
                          });
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class CustomRowItem extends StatelessWidget {
  final String imagePath;
  final String title;
  final VoidCallback? onTap; // Add onTap callback

  const CustomRowItem(
      {super.key, required this.imagePath, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(
            imagePath,
            width: 15,
            height: 15,
          ),
          const SizedBox(width: 10),
          Text(
            title.translate(context),
            style: heading3Grey1(context),
          ),
        ],
      ),
    );
  }
}
