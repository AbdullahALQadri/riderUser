import 'dart:convert';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Review/Presentation/Screens/review_screen.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/get_nearby_drivers_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Screens/item_home_screen.dart';
import 'package:riden_user_app/Features/Payment/Presentation/Cubit/coupon_cubit.dart';
import 'package:riden_user_app/Features/Payment/Presentation/Cubit/payment_cubit.dart';
import 'package:riden_user_app/Features/Payment/Presentation/Screens/payment_gateway_screen.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/get_ride_request_status_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/update_ride_request_parameter.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import '../widgets/driver_info_section.dart';
import '../widgets/route_info_section.dart';
import '../widgets/coupon_section.dart';
import '../widgets/fare_breakdown_section.dart';
import '../widgets/payment_method_section.dart';
import 'package:riden_user_app/Core/Widgets/connectivity_wrapper.dart';

class RiderPaymentScreen extends StatefulWidget {
  final String? bookingId, rideId, fare, paymentUrl;
  const RiderPaymentScreen({
    super.key,
    this.bookingId,
    this.rideId,
    this.fare,
    this.paymentUrl,
  });

  @override
  State<RiderPaymentScreen> createState() => _RiderPaymentScreenState();
}

class _RiderPaymentScreenState extends State<RiderPaymentScreen> {
  Map<String, dynamic> vehicle = {};
  String paymentStatus = "";
  bool isCash = true;
  bool isOpenReview = false;
  TextEditingController couponController = TextEditingController();
  double originalFare = 0;
  double discountedFare = 0;
  double discountAmount = 0;
  bool couponApplied = false;

  @override
  void dispose() {
    couponController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    final bookingCount = sl<StorageService>().get("bookingCount") ?? "0";
    final savedCoupon = sl<StorageService>().get("coupon") ?? "";
    currency = sl<StorageService>().get("currency");

    final savedVehicle = sl<StorageService>().get('selected_vehicle');
    if (savedVehicle != null && savedVehicle.isNotEmpty) {
      vehicle = jsonDecode(savedVehicle);
    }

    if (bookingCount == "1" && savedCoupon.isNotEmpty) {
      couponController.text = savedCoupon;
      isShowCoupon = true;
    }

    if ((widget.rideId ?? "").isNotEmpty) {
      context.read<GetRideRequestPaymentCubit>().resetStatus();
      context
          .read<GetRideRequestPaymentCubit>()
          .listenToPaymentStatusAndMethod(rideId: widget.rideId!);
    }

    originalFare = double.tryParse(widget.fare ?? '0') ?? 0.0;
    discountedFare = originalFare;
  }

  void _applyCouponDiscount(double discount) {
    setState(() {
      discountAmount = discount;
      discountedFare = originalFare - discountAmount;
      couponApplied = true;
    });
  }

  bool isShowCoupon = false;

  void _removeCoupon() {
    context.read<CouponCubit>().removeCoupon(
      postData: {
        "item_type_id": vehicle["id"],
        "booking_id": widget.bookingId,
        "distance": vehicle["distance"],
        "coupon_code": "",
        "wallet_amount": "",
        "selected_currency_code": currency
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConnectivityWrapper(
      showBanner: true,
      child: PopScope(
        canPop: false,
        child: BlocListener<GetRideRequestPaymentCubit, Map<String, String>>(
          listener: (context, state) {
            paymentStatus = state["paymentStatus"] ?? "";
          },
          child: Scaffold(
            backgroundColor: whiteColor,
            appBar: CustomAppBarNew(
              title: "Trip Summary".translate(context),
              onBackTap: () {
                context
                    .read<GetRideRequestPaymentCubit>()
                    .listenToPaymentStatusAndMethod(rideId: widget.rideId!);
                if (paymentStatus == "Collected") {
                  sl<StorageService>().remove("ride_data");
                  context.read<GetPolylineCubit>().resetPolylines();
                  context.read<BookRideRealTimeDataBaseCubit>().resetState();
                  clearAllRiderData(context);
                  goTo(const ItemHomeScreen());
                } else {
                  dialogExit(context);
                }
              },
            ),
            body: BlocListener<GetRideRequestPaymentCubit, Map<String, String>>(
              listener: (context, state) {
                if (state["paymentMethod"] == "cash") {
                  context.read<PaymentCubit>().selectMethod(PaymentMethod.cash);
                } else {
                  context
                      .read<PaymentCubit>()
                      .selectMethod(PaymentMethod.online);
                }

                if (state["paymentStatus"] == "collected") {
                  paymentStatus = "collected";
                  sl<StorageService>().remove("ride_data");
                  context.read<GetPolylineCubit>().resetPolylines();
                  context.read<BookRideRealTimeDataBaseCubit>().resetState();
                  if (isOpenReview) return;
                  isOpenReview = true;
                  clearAllRiderData(context);
                  showModalBottomSheet(
                    context: context,
                    enableDrag: false,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => CustomReviewWidget(
                      bookingId: widget.bookingId,
                    ),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: BlocBuilder<PaymentCubit, PaymentMethod?>(
                  builder: (context, selectedMethod) {
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PaymentDriverInfoSection(),

                          const SizedBox(height: 20),

                          const RouteInfoSection(),

                          const SizedBox(height: 20),
                          sl<StorageService>().get("bookingCount").toString() ==
                                  "1"
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: GestureDetector(
                                    onTap: () {
                                      isShowCoupon = !isShowCoupon;
                                      setState(() {});
                                    },
                                    child: Row(
                                      children: [
                                        Icon(Icons.local_offer_outlined,
                                            color: redColor, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          "Apply Coupon".translate(context),
                                          style: headingBlack(context).copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        isShowCoupon
                                            ? Icon(
                                                Icons.arrow_drop_up,
                                                color: blackColor,
                                                size: 26,
                                              )
                                            : Icon(
                                                Icons.arrow_drop_down,
                                                color: blackColor,
                                                size: 26,
                                              )
                                      ],
                                    ),
                                  ),
                                )
                              : const SizedBox(),

                          isShowCoupon
                              ? Column(
                                  children: [
                                    CouponSection(
                                      couponController: couponController,
                                      couponApplied: couponApplied,
                                      discountAmount: discountAmount,
                                      discountedFare: discountedFare,
                                      vehicle: vehicle,
                                      bookingId: widget.bookingId,
                                      rideId: widget.rideId,
                                      onCouponApplied: () {
                                        final state =
                                            context.read<CouponCubit>().state;
                                        if (state is CouponSuccessState) {
                                          double discount = double.parse(state
                                                  .getItemPriceData
                                                  ?.data
                                                  ?.couponDiscount ??
                                              "0");
                                          _applyCouponDiscount(discount);
                                          context
                                              .read<
                                                  UpdateRideRequestParameterCubit>()
                                              .updatePaymentAmountFirebase(
                                                  rideId: widget.rideId ?? "",
                                                  totalFare: discountedFare
                                                      .toStringAsFixed(2),
                                                  discountFare:
                                                      discountAmount.toString(),
                                                  couponApply: "yes");
                                        }
                                      },
                                      onCouponRemoved: () {
                                        _removeCoupon();
                                      },
                                    ),
                                    const SizedBox(height: 10),
                                    FareBreakdownSection(
                                      originalFare: originalFare,
                                      discountAmount: discountAmount,
                                      couponApplied: couponApplied,
                                    ),
                                  ],
                                )
                              : const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FareBreakdownSection.buildFareRow(
                                  context: context,
                                  label: "Total Amount".translate(context),
                                  amount: discountedFare.toStringAsFixed(2),
                                  isTotal: true,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Select a payment method to pay"
                                      .translate(context),
                                  style: heading3Grey1(context).copyWith(
                                    fontSize: 14,
                                    color: blackColor.withValues(alpha: .6),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Payment Methods
                          PaymentMethodSection(
                            selectedMethod: selectedMethod,
                            rideId: widget.rideId,
                          ),

                          const SizedBox(height: 30),

                          // Pay Now Button (for online payment)
                          if (selectedMethod == PaymentMethod.online)
                            _buildPayNowButton(context),
                          const SizedBox(height: 80),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPayNowButton(BuildContext context) {
    return BlocConsumer<UpdatePaymentByUserCubit, UpdatePaymentByUserState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: CustomsButtons(
              text: "Pay Now - $currency ${discountedFare.toStringAsFixed(2)}",
              backgroundColor: themeColor,
              onPressed: () {
                goTo(PaymentsScreen(
                  rideId: widget.rideId,
                  url: widget.paymentUrl,
                ));
              }),
        );
      },
      listener: (context, state) {
        if (state is UpdatePaymentLoading) {
          Widgets.showLoader(context);
        }
        if (state is UpdatePaymentSuceess) {
          Widgets.hideLoder(context);
          clearAllRiderData(context);
          showModalBottomSheet(
            context: context,
            enableDrag: false,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => CustomReviewWidget(
              bookingId: widget.bookingId,
            ),
          );
        } else if (state is UpdatePaymentFailure) {
          Widgets.hideLoder(context);
          showErrorToastMessage(state.paymentMessage ?? "");
        }
      },
    );
  }
}
