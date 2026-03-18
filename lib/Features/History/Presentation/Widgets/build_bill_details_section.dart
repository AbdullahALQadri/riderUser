import 'package:flutter/material.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/History/Domain/Entities/history_data.dart';

Widget buildBillDetailsSection(
    {required BuildContext context,
    required Bookings rideData,
    required EdgeInsetsGeometry horizontalPadding}) {
  return Padding(
    padding: horizontalPadding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Bill Details".translate(context),
          style: headingBlackBold(context).copyWith(fontSize: 20),
        ),
        const SizedBox(height: 16),
        if (isNonZero(rideData.ivaTax))
          buildBillRow(
            context,
            "Tax".translate(context),
            "${rideData.currencyCode ?? ""} ${rideData.ivaTax}",
          ),
        if (isNonZero(rideData.ivaTax)) const SizedBox(height: 12),
        if (isNonZero(rideData.serviceCharge))
          buildBillRow(
            context,
            "Service Charges".translate(context),
            "${rideData.currencyCode ?? ""} ${rideData.serviceCharge}",
          ),
        if (isNonZero(rideData.serviceCharge)) const SizedBox(height: 12),
        isNonZero(rideData.basePrice) &&
                (!isNonZero(rideData.couponDiscount.toString()))
            ? buildBillRow(
                context,
                "Total Fare".translate(context),
                "${rideData.currencyCode ?? ""} ${rideData.basePrice}",
              )
            : Column(
                children: [
                  buildBillRow(
                    context,
                    "Total Fare".translate(context),
                    "${rideData.currencyCode ?? ""} ${rideData.basePrice}",
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  buildBillRow(
                    context,
                    "Coupon discount".translate(context),
                    "${rideData.currencyCode ?? ""} ${rideData.couponDiscount}",
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  buildBillRow(
                    context,
                    "Final Fare".translate(context),
                    "${rideData.currencyCode ?? ""} ${rideData.amountToPay}",
                  )
                ],
              ),
        const SizedBox(
          height: 10,
        ),
        Row(
          children: [
            Text(
              "Payment method".translate(context),
              style: regular2(context),
            ),
            const Spacer(),
            Text(
              rideData.paymentMethod ?? "",
              style: heading3Grey1(context).copyWith(color: Colors.green),
            )
          ],
        ),
        const SizedBox(
          height: 160,
        ),
      ],
    ),
  );
}

bool isNonZero(dynamic value) {
  if (value == null) return false;
  try {
    return double.tryParse(value.toString()) != 0.0;
  } catch (_) {
    return false;
  }
}

Widget buildBillRow(BuildContext context, String label, String value) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label.translate(context),
        style: regularBlack(context),
        semanticsLabel: label,
      ),
      Text(
        value,
        style: regularBlack(context),
        semanticsLabel: value,
      ),
    ],
  );
}
