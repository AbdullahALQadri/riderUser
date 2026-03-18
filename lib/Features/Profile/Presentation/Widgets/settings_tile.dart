import 'package:flutter/material.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: Container(
          height: 55,
          decoration: BoxDecoration(
            color: notifires.getBoxColor,
            borderRadius: BorderRadius.circular(13),
          ),
          alignment: Alignment.center,
          width: double.maxFinite,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width: 20),
              Icon(
                icon,
                color: notifires.getGrey3whiteColor,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: regular3(context)
                    .copyWith(color: notifires.getGrey2whiteColor),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_ios,
                color: notifires.getGrey3whiteColor,
                size: 17,
              ),
              const SizedBox(width: 20),
            ],
          ),
        ),
      ),
    );
  }
}
