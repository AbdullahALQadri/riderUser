import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ride_on/core/extensions/workspace.dart';
import 'package:ride_on/core/utils/common_widget.dart';
import 'package:ride_on/core/utils/theme/project_color.dart';
import 'package:ride_on/core/utils/theme/theme_style.dart';
import 'package:ride_on/core/utils/translate.dart';
import 'package:ride_on/features/payment/presentation/cubit/coupon_cubit.dart';

class CouponSection extends StatelessWidget {
  final TextEditingController couponController;
  final bool couponApplied;
  final double discountAmount;
  final double discountedFare;
  final Map<String, dynamic> vehicle;
  final String? bookingId;
  final String? rideId;
  final VoidCallback onCouponApplied;
  final VoidCallback onCouponRemoved;

  const CouponSection({
    super.key,
    required this.couponController,
    required this.couponApplied,
    required this.discountAmount,
    required this.discountedFare,
    required this.vehicle,
    required this.bookingId,
    required this.rideId,
    required this.onCouponApplied,
    required this.onCouponRemoved,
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
            color: grey6.withValues(alpha: 0.2),
            blurRadius: 6,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  style: regular2(context).copyWith(color: grey1),
                  controller: couponController,
                  decoration: InputDecoration(
                    hintText: "Enter coupon code".translate(context),
                    filled: true,
                    fillColor: grey5,
                    hintStyle: regular2(context),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: couponApplied
                        ? IconButton(
                            icon: Icon(Icons.close, color: redColor),
                            onPressed: onCouponRemoved,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              BlocConsumer<CouponCubit, PaymentCouponState>(
                listener: (context, state) {
                  if (state is CouponSuccessState) {
                    onCouponApplied();
                    context.read<CouponCubit>().resetCoupon();
                  } else if (state is CouponFailedState) {
                    showErrorToastMessage(state.message);
                    context.read<CouponCubit>().resetCoupon();
                  } else if (state is CouponRemoveState) {
                    onCouponRemoved();
                    context.read<CouponCubit>().resetCoupon();
                  }
                },
                builder: (context, state) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [themeColor, themeColor.withValues(alpha: .8)],
                      ),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: state is CouponLoadingState
                          ? null
                          : () {
                              if (couponApplied) return;
                              if (couponController.text.isEmpty) {
                                showErrorToastMessage(
                                    "Please enter coupon code");
                                return;
                              }
                              context.read<CouponCubit>().applyCoupon(
                                postData: {
                                  "item_type_id": vehicle["id"],
                                  "booking_id": bookingId,
                                  "distance": vehicle["distance"],
                                  "coupon_code": couponController.text,
                                  "wallet_amount": "",
                                  "selected_currency_code": currency
                                },
                                context: context,
                              );
                            },
                      child: state is CouponLoadingState
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              couponApplied && discountAmount != 0
                                  ? "Applied".translate(context)
                                  : "Apply".translate(context),
                              style: regular(context).copyWith(
                                color: blackColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                  );
                },
              ),
            ],
          ),
          if (couponApplied && discountAmount != 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: greentext.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: greentext.withValues(alpha: .3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: greentext, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    "Coupon applied successfully!".translate(context),
                    style: regular(context).copyWith(
                      color: greentext,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
