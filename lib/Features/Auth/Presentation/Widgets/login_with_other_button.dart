import 'package:flutter/material.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';

Widget loginWithOtherButton(
    {required Widget icon, required Function()? onTap}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: themeColor.withValues(alpha: .3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: icon,
    ),
  );
}
