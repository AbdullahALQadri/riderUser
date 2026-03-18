import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';

class RideVehicleDetails extends StatelessWidget {
  final Map<String, dynamic> selectedVehicleData;

  const RideVehicleDetails({
    super.key,
    required this.selectedVehicleData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[200],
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
                  selectedVehicleData["image"] ?? "",
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      SvgPicture.asset("assets/images/car.svg"),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                selectedVehicleData["vehicleName"] ?? "Unknown",
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "$currency ${selectedVehicleData["fare"] ?? ""}",
                style: const TextStyle(fontSize: 14, color: Colors.black),
              ),
              Text(
                "${selectedVehicleData["duration"] ?? "00"} (${selectedVehicleData["distance"] ?? "00"} Km)",
                style: TextStyle(fontSize: 13, color: grey2),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
