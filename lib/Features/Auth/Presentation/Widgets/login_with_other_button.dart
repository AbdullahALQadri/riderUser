import 'package:flutter/material.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

Widget loginWithOtherButton(
    {required Widget icon, required Function()? onTap}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: RaidenRadius.mdBorder,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: sparkWhite,
          borderRadius: RaidenRadius.mdBorder,
          border: Border.all(color: grey7),
          boxShadow: RaidenShadows.elevation1,
        ),
        child: icon,
      ),
    ),
  );
}
