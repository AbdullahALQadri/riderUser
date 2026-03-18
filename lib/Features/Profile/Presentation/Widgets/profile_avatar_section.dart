import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';

class ProfileAvatarSection extends StatelessWidget {
  final GlobalKey buttonKey;
  final VoidCallback onEditTap;

  const ProfileAvatarSection({
    super.key,
    required this.buttonKey,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        myImage.isNotEmpty
            ? Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.white,
                    width: 4,
                  ),
                ),
                child: ClipOval(child: myNetworkImage(myImage)),
              )
            : Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: grey6,
                ),
                child: Icon(
                  CupertinoIcons.profile_circled,
                  size: 110,
                  color: themeColor,
                ),
              ),
        GestureDetector(
          key: buttonKey,
          onTap: onEditTap,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: blackColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.edit,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }
}
