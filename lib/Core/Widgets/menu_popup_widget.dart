import 'package:flutter/material.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Map/Presentation/Screens/search_map_screen.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

Widget selectWithLocation(
    {required BuildContext context, VoidCallback? onReturn}) {
  return PopupMenuButton<int>(
      color: whiteColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (value) async {
        FocusScope.of(context).unfocus();
        final checkStatus = value == 1;
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SearchMapScreen(checkStatus: checkStatus),
          ),
        );
        onReturn?.call();
      },
      itemBuilder: (ctx) => [
            PopupMenuItem(
              value: 1,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              child: Row(
                children: [
                  const Icon(Icons.location_on,
                      color: Colors.green, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Select Pickup Location".translate(ctx),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: 2,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              child: Row(
                children: [
                  const Icon(Icons.flag_rounded,
                      color: Colors.redAccent, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Select Drop-off Location".translate(ctx),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
      offset: const Offset(50, 50),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
            color: themeColor,
            border:
                Border.all(color: themeColor.withValues(alpha: .4), width: 1),
            borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(
            Icons.location_on_outlined,
            color: Colors.red,
            size: 20,
          ),
          const SizedBox(
            width: 4,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 4),
            child: Text("Select From Map".translate(context),
                style: heading2Grey1(context)
                    .copyWith(fontSize: 13, color: grey1)),
          ),
        ]),
      ));
}
