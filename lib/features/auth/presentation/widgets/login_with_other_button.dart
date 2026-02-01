import 'package:flutter/material.dart';
import 'package:ride_on/core/utils/theme/project_color.dart';

Widget loginWithOtherButton({required Widget icon, required Function()? onTap}) {
  return InkWell(
    onTap:onTap,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: themeColor.withValues(alpha: .3),
        borderRadius: BorderRadius.circular(16),
      ),
      child:icon,
    ),
  );
}
