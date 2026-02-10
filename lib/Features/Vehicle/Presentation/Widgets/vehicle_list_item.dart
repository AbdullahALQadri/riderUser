import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';

class VehicleListItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isSelected;
  final bool hasFares;
  final String fare;
  final String duration;
  final String distance;
  final VoidCallback onTap;

  const VehicleListItem({
    super.key,
    required this.data,
    required this.isSelected,
    required this.hasFares,
    required this.fare,
    required this.duration,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? themeColor : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 40,
                  child: Image.network(
                    data["image"],
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        SvgPicture.asset("assets/images/car.svg"),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  data["vehicleName"] ?? "Unknown".translate(context),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: blackColor,
                  ),
                ),
              ],
            ),
            if (hasFares)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "$currency $fare",
                    style: TextStyle(
                      fontSize: 14,
                      color: blackColor,
                    ),
                  ),
                  Text(
                    "$duration ($distance ${"Km".translate(context)})",
                    style: TextStyle(
                      fontSize: 13,
                      color: grey2,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
