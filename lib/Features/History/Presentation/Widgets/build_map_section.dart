import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/History/Domain/Entities/history_data.dart';

Widget buildMapSection(
    {required BuildContext context,
    required Bookings rideData,
    required double mapHeight,
    required double iconSize,
    required double statusFontSize}) {
  return Stack(
    children: [
      Image.asset(
        "assets/images/basemap_image.png",
        height: mapHeight,
        width: double.infinity,
        fit: BoxFit.cover,
        semanticLabel: "Map preview".translate(context),
      ),
      Positioned(
        top: 50,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(),
          child: Padding(
            padding: const EdgeInsets.only(left: 25, right: 25),
            child: Row(
              children: [
                Icon(
                  Icons.arrow_back_ios,
                  size: iconSize,
                  color: grey2,
                ),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        top: 100,
        left: 20,
        child: Text(
          formatDate(rideData.rideDate!),
          style: headingBlackBold(context).copyWith(fontSize: 22),
        ),
      ),
      Positioned(
        top: 140,
        left: 20,
        child: GestureDetector(
          onTap: () => copyTokenToClipboard(rideData.token),
          child: Row(
            children: [
              Text(
                rideData.token?.translate(context) ?? "N/A".translate(context),
                style: headingBlackBold(context).copyWith(fontSize: 18),
                semanticsLabel: "Ride token: ${rideData.token ?? "N/A"}",
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.copy,
                size: 16,
                color: grey2,
                semanticLabel: "Copy token".translate(context),
              ),
            ],
          ),
        ),
      ),
      Positioned(
        top: 190,
        left: 20,
        child: rideData.status != null && rideData.status!.isNotEmpty
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                decoration: BoxDecoration(
                  border:
                      Border.all(color: getStatusBackground(rideData.status!)),
                  borderRadius: BorderRadius.circular(20),
                  color: getStatusBackground(rideData.status!),
                ),
                child: Text(
                  rideData.status!.translate(context),
                  style: headingBlack(context).copyWith(
                    color: getStatusColor(rideData.status!),
                    fontSize: statusFontSize,
                  ),
                  semanticsLabel: "Status: ${rideData.status}",
                ),
              )
            : const SizedBox(),
      ),
    ],
  );
}

void copyTokenToClipboard(String? token) {
  if (token != null && token.isNotEmpty) {
    Clipboard.setData(ClipboardData(text: token));
  }
}

String formatDate(String dateStr) {
  try {
    if (dateStr.isEmpty) return "";
    final inputDate = DateTime.tryParse(dateStr);
    if (inputDate == null) return dateStr;

    final formattedDate = DateFormat("dd MMM yyyy").format(inputDate);
    return formattedDate;
  } catch (e) {
    return dateStr;
  }
}
