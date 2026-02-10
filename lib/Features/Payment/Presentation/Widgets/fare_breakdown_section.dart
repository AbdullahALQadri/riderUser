import 'package:flutter/material.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';

class FareBreakdownSection extends StatelessWidget {
  final double originalFare;
  final double discountAmount;
  final bool couponApplied;

  const FareBreakdownSection({
    super.key,
    required this.originalFare,
    required this.discountAmount,
    required this.couponApplied,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: notifires.getbgcolor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: grey5.withValues(alpha: .3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Fare Breakdown".translate(context),
            style: headingBlack(context).copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          buildFareRow(
            context: context,
            label: "Original Fare".translate(context),
            amount: originalFare.toStringAsFixed(2),
          ),
          if (couponApplied && discountAmount != 0) ...[
            buildFareRow(
              context: context,
              label: "Discount".translate(context),
              amount: "-${discountAmount.toStringAsFixed(2)}",
              isDiscount: true,
            ),
          ],
          const SizedBox(height: 8),
          Divider(color: grey5.withValues(alpha: .5)),
        ],
      ),
    );
  }

  static Widget buildFareRow({
    required BuildContext context,
    required String label,
    required String amount,
    bool isTotal = false,
    bool isDiscount = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label.translate(context),
            style: regular(context).copyWith(
              fontSize: isTotal ? 15 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
              color: isDiscount ? greentext : blackColor.withValues(alpha: 0.8),
            ),
          ),
          Text(
            "$currency $amount",
            style: regular(context).copyWith(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
              color: isTotal
                  ? themeColor
                  : isDiscount
                      ? greentext
                      : blackColor.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
