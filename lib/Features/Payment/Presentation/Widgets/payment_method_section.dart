import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Payment/Presentation/Cubit/payment_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/update_ride_request_parameter.dart';

class PaymentMethodSection extends StatelessWidget {
  final PaymentMethod? selectedMethod;
  final String? rideId;

  const PaymentMethodSection({
    super.key,
    required this.selectedMethod,
    required this.rideId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: notifires.getbgcolor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: grey5.withValues(alpha: 0.2),
            blurRadius: 6,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Payment Method".translate(context),
            style: headingBlack(context).copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _buildPaymentOption(
            context: context,
            icon: Icons.attach_money,
            title: "Cash".translate(context),
            subtitle: "Pay with cash to driver".translate(context),
            method: PaymentMethod.cash,
            selectedMethod: selectedMethod,
          ),
          const SizedBox(height: 12),
          _buildPaymentOption(
            context: context,
            icon: Icons.credit_card,
            title: "Online".translate(context),
            subtitle: "Pay securely online".translate(context),
            method: PaymentMethod.online,
            selectedMethod: selectedMethod,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required PaymentMethod method,
    required PaymentMethod? selectedMethod,
  }) {
    bool isSelected = selectedMethod == method;

    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? themeColor.withValues(alpha: 0.1)
            : notifires.getboxcolor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? themeColor : grey5.withValues(alpha: 0.3),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isSelected ? themeColor : grey5.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isSelected ? whiteColor : blackColor.withValues(alpha: 0.7),
          ),
        ),
        title: Text(
          title,
          style: headingBlack(context).copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle.translate(context),
          style: regular(context).copyWith(
            fontSize: 12,
            color: blackColor.withValues(alpha: 0.6),
          ),
        ),
        trailing: Radio<PaymentMethod>(
          activeColor: themeColor,
          value: method,
          groupValue: selectedMethod,
          onChanged: (value) {
            if (value != null) {
              context.read<PaymentCubit>().selectMethod(value);
              context
                  .read<UpdateRideRequestParameterCubit>()
                  .updatePaymentMehod(
                    rideId: rideId ?? "",
                    paymentMethod:
                        value == PaymentMethod.cash ? "cash" : "online",
                  );
            }
          },
        ),
        onTap: () {
          context.read<PaymentCubit>().selectMethod(method);
          context.read<UpdateRideRequestParameterCubit>().updatePaymentMehod(
                rideId: rideId ?? "",
                paymentMethod: method == PaymentMethod.cash ? "cash" : "online",
              );
        },
      ),
    );
  }
}
