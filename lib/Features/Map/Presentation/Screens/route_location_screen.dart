import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/user_current_location_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Screens/map_result.dart';
import 'package:riden_user_app/Features/Map/Presentation/Screens/map_screen.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

import 'loading_nearby_search_screen.dart';
import 'package:riden_user_app/Core/Services/location_service.dart';

class UserSearchLocation extends StatefulWidget {
  final String? currentAddress;
  const UserSearchLocation({super.key, this.currentAddress});

  @override
  State<UserSearchLocation> createState() => _UserSearchLocationState();
}

class _UserSearchLocationState extends State<UserSearchLocation> {
  final focusNode1 = FocusNode();
  final focusNode2 = FocusNode();

  bool isPickUp = true;
  bool showButton = true;

  Timer? _debounce;

  List<Map<String, String>> recentDropLocations = [];

  @override
  void initState() {
    super.initState();
    final cubit = context.read<SelectedAddressCubit>();
    cubit.pickupAddressController.text = widget.currentAddress ?? "";
    cubit.dropOffAddressController.text = "";

    _loadRecentDropLocations();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GetSuggestionAddressCubit>().getSuggestions("");
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    focusNode1.dispose();
    focusNode2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBars(
        title: "",
        backgroundColor: notifires.getbgcolor,
        titleColor: notifires.getGrey1whiteColor,
      ),
      backgroundColor: whiteColor,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLocationFields(),
            Divider(color: grey5),
            _buildSuggestionsList(),
          ],
        ),
      ),
    );
  }

  // ✅ بدل Mapbox: جبنا GPS فقط ثم فتحنا الخريطة متمركزة على موقعي
  Future<void> getCurrentLocationAndAddress() async {
    try {
      final position = await LocationService().getCurrentPosition(context);
      if (position == null) return;

      final result = await Navigator.push<MapPickResult>(
        context,
        MaterialPageRoute(
          builder: (_) => MapScreen(
           
          ),
        ),
      );

      if (result == null) return;

      final selectedCubit = context.read<SelectedAddressCubit>();
      final bookRideCubit = context.read<BookRideRealTimeDataBaseCubit>();

      final addressText = (result.address?.trim().isNotEmpty == true)
          ? result.address!.trim()
          : "${result.point.latitude}, ${result.point.longitude}";

      // زر "موقعي الحالي" موجود في حقل Pickup عندك
      selectedCubit.pickupAddressController.text = addressText;

      bookRideCubit.updatePickupLatAndLng(
        pickupAddressLatitude: result.point.latitude.toStringAsFixed(6),
        pickupAddressLongitude: result.point.longitude.toStringAsFixed(6),
      );
      bookRideCubit.updatePickupAddress(pickupAddress: addressText);

      setState(() {});
    } catch (_) {
      // تجاهل أو اعرضي Toast حسب نظامك
    }
  }

  void _loadRecentDropLocations() {
    final storedList = sl<StorageService>().get('recent_drop_locations') ?? [];
    if (storedList is List) {
      recentDropLocations =
          storedList.map((e) => Map<String, String>.from(e)).toList();
    }
    setState(() {});
  }

  void _addRecentDropLocation(String address, String lat, String lng) {
    recentDropLocations.removeWhere((item) => item['address'] == address);

    recentDropLocations.insert(0, {
      "address": address,
      "lat": lat,
      "lng": lng,
    });

    if (recentDropLocations.length > 5) {
      recentDropLocations = recentDropLocations.sublist(0, 5);
    }

    sl<StorageService>().put('recent_drop_locations', recentDropLocations);
  }

  Widget _buildLocationFields() {
    final cubit = context.read<SelectedAddressCubit>();
    bool dropTextFilled = cubit.dropOffAddressController.text.isNotEmpty;

    Widget customTextField({
      required String label,
      required TextEditingController controller,
      required FocusNode focusNode,
      required IconData prefixIcon,
      required Color iconColor,
      required String hint,
      required void Function()? onTap,
      required void Function(String)? onChanged,
      Widget? suffixIcon,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: heading3Grey1(context).copyWith(fontSize: 14),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              onTap: onTap,
              onChanged: onChanged,
              style: heading3Grey1(context).copyWith(fontSize: 13),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: regular2(context),
                prefixIcon: Icon(prefixIcon, color: iconColor, size: 20),
                suffixIcon: suffixIcon,
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
              ),
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: BlocBuilder<SelectedAddressCubit, SelectedAddressState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🚗 Pickup Location
              customTextField(
                label: "Pickup Location".translate(context),
                controller: cubit.pickupAddressController,
                focusNode: focusNode1,
                prefixIcon: Icons.radio_button_checked,
                iconColor: Colors.green.shade700,
                hint: "Enter pickup location".translate(context),
                onTap: () {
                  setState(() => isPickUp = true);
                  cubit.updateIsSelectePickupdAddress(
                      isCheckedSelectedPickup: true);
                  cubit.updateIsSelectedDropOffAddress(
                      isCheckedSelectedDropOff: false);
                  context.read<GetSuggestionAddressCubit>().removeAddress();
                },
                onChanged: (query) {
                  setState(() {});

                  if (_debounce?.isActive ?? false) _debounce!.cancel();
                  _debounce = Timer(const Duration(milliseconds: 800), () {
                    if (query.length >= 2) {
                      final bookState =
                          context.read<BookRideRealTimeDataBaseCubit>().state;
                      context.read<GetSuggestionAddressCubit>().getSuggestions(
                            query,
                            proximityLat: double.tryParse(
                                bookState.pickupAddressLatitude),
                            proximityLng: double.tryParse(
                                bookState.pickupAddressLongitude),
                          );
                    }
                  });
                },
                suffixIcon: IconButton(
                  icon: Icon(Icons.my_location_rounded, color: themeColor),
                  onPressed: getCurrentLocationAndAddress,
                ),
              ),

              const SizedBox(height: 20),

              // 🏁 Drop Location
              customTextField(
                label: "Drop Location".translate(context),
                controller: cubit.dropOffAddressController,
                focusNode: focusNode2,
                prefixIcon: Icons.location_on_outlined,
                iconColor: Colors.red.shade600,
                hint: "Enter drop location".translate(context),
                onTap: () {
                  setState(() => isPickUp = false);
                  cubit.updateIsSelectePickupdAddress(
                      isCheckedSelectedPickup: false);
                  cubit.updateIsSelectedDropOffAddress(
                      isCheckedSelectedDropOff: true);
                  context.read<GetSuggestionAddressCubit>().removeAddress();
                },
                onChanged: (query) {
                  setState(() {});

                  if (_debounce?.isActive ?? false) _debounce!.cancel();
                  _debounce = Timer(const Duration(milliseconds: 800), () {
                    if (query.length >= 2) {
                      final bookState =
                          context.read<BookRideRealTimeDataBaseCubit>().state;
                      context.read<GetSuggestionAddressCubit>().getSuggestions(
                            query,
                            proximityLat: double.tryParse(
                                bookState.pickupAddressLatitude),
                            proximityLng: double.tryParse(
                                bookState.pickupAddressLongitude),
                          );

                      dropTextFilled =
                          cubit.dropOffAddressController.text.isNotEmpty;
                    }
                  });
                },
                suffixIcon: dropTextFilled
                    ? IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () {
                          cubit.dropOffAddressController.clear();
                          setState(() {});
                          context
                              .read<GetSuggestionAddressCubit>()
                              .removeAddress();
                        },
                      )
                    : null,
              ),

              const SizedBox(height: 24),

              // ✅ اختيار من الخريطة (OSM)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: CustomsButtons(
                  text: "Select from map".translate(context),
                  textColor: blackColor,
                  backgroundColor: themeColor,
                  onPressed: () async {
                    final result = await Navigator.push<MapPickResult>(
                      context,
                      MaterialPageRoute(builder: (_) => const MapScreen()),
                    );

                    if (result == null) return;

                    final selectedCubit = context.read<SelectedAddressCubit>();
                    final bookRideCubit =
                        context.read<BookRideRealTimeDataBaseCubit>();

                    final addressText =
                        (result.address?.trim().isNotEmpty == true)
                            ? result.address!.trim()
                            : "${result.point.latitude}, ${result.point.longitude}";

                    if (isPickUp) {
                      selectedCubit.pickupAddressController.text = addressText;
                      bookRideCubit.updatePickupLatAndLng(
                        pickupAddressLatitude:
                            result.point.latitude.toStringAsFixed(6),
                        pickupAddressLongitude:
                            result.point.longitude.toStringAsFixed(6),
                      );
                      bookRideCubit.updatePickupAddress(
                          pickupAddress: addressText);
                      focusNode1.unfocus();
                    } else {
                      selectedCubit.dropOffAddressController.text = addressText;
                      bookRideCubit.updateDropOffLatAndLng(
                        dropoffAddressLatitude:
                            result.point.latitude.toStringAsFixed(6),
                        dropoffAddressLongitude:
                            result.point.longitude.toStringAsFixed(6),
                      );
                      bookRideCubit.updateDropOffAddress(
                          dropoffAddress: addressText);
                      focusNode2.unfocus();
                    }

                    context.read<GetSuggestionAddressCubit>().removeAddress();
                    setState(() => showButton = true);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSuggestionsList() {
    return BlocBuilder<GetSuggestionAddressCubit, GetSuggestionAddressState>(
      builder: (context, state) {
        final suggestions = (state is GetSuggestionAddressSuccess)
            ? state.suggestions ?? []
            : [];

        return Expanded(
          child: Column(
            children: [
              Expanded(
                child: suggestions.isEmpty
                    ? _buildNearbyDriverButton()
                    : ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: suggestions.length,
                        itemBuilder: (_, index) {
                          final suggestion = suggestions[index];
                          final address = suggestion.description;

                          return ListTile(
                            title: Text(address),
                            onTap: () {
                              final selectedCubit =
                                  context.read<SelectedAddressCubit>();
                              final bookRideCubit =
                                  context.read<BookRideRealTimeDataBaseCubit>();
                              final isPickup =
                                  selectedCubit.state.isCheckedSelectedPickup;

                              if (isPickup) {
                                selectedCubit.pickupAddressController.text =
                                    address;
                                bookRideCubit.updatePickupLatAndLng(
                                  pickupAddressLatitude:
                                      suggestion.lat.toStringAsFixed(6),
                                  pickupAddressLongitude:
                                      suggestion.lng.toStringAsFixed(6),
                                );
                                bookRideCubit.updatePickupAddress(
                                    pickupAddress: address);
                                focusNode1.unfocus();
                              } else {
                                selectedCubit.dropOffAddressController.text =
                                    address;
                                bookRideCubit.updateDropOffLatAndLng(
                                  dropoffAddressLatitude:
                                      suggestion.lat.toStringAsFixed(6),
                                  dropoffAddressLongitude:
                                      suggestion.lng.toStringAsFixed(6),
                                );
                                bookRideCubit.updateDropOffAddress(
                                    dropoffAddress: address);
                                focusNode2.unfocus();
                              }

                              context
                                  .read<GetSuggestionAddressCubit>()
                                  .removeAddress();
                              setState(() => showButton = true);
                            },
                          );
                        },
                      ),
              ),

              if (context
                      .read<SelectedAddressCubit>()
                      .dropOffAddressController
                      .text
                      .isNotEmpty &&
                  context
                      .read<BookRideRealTimeDataBaseCubit>()
                      .state
                      .dropoffAddressLatitude
                      .isNotEmpty &&
                  context
                      .read<BookRideRealTimeDataBaseCubit>()
                      .state
                      .dropoffAddressLongitude
                      .isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: CustomsButtons(
                    text: "Find nearby drivers".translate(context),
                    textColor: blackColor,
                    backgroundColor: themeColor,
                    onPressed: _proceedToNearbyDrivers,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNearbyDriverButton() {
    return Align(
      alignment: Alignment.topCenter,
      child: ListView(
        children: [
          if (context
                  .read<SelectedAddressCubit>()
                  .dropOffAddressController
                  .text
                  .isEmpty &&
              recentDropLocations.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "Recent Drop Searches".translate(context),
                style: heading3Grey1(context).copyWith(fontSize: 14),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentDropLocations.length,
              itemBuilder: (context, index) {
                final item = recentDropLocations[index];
                return ListTile(
                  leading: Icon(Icons.history, color: themeColor),
                  title: Text(
                    item['address'] ?? "",
                    style: regular(context)
                        .copyWith(color: notifires.getGrey1whiteColor),
                  ),
                  onTap: () {
                    context
                        .read<SelectedAddressCubit>()
                        .dropOffAddressController
                        .text = item['address'] ?? "";

                    context
                        .read<BookRideRealTimeDataBaseCubit>()
                        .updateDropOffLatAndLng(
                          dropoffAddressLatitude: item['lat'] ?? "",
                          dropoffAddressLongitude: item['lng'] ?? "",
                        );

                    final selected = context.read<SelectedAddressCubit>();
                    final bookRide =
                        context.read<BookRideRealTimeDataBaseCubit>();

                    if (selected.pickupAddressController.text.isEmpty ||
                        selected.dropOffAddressController.text.isEmpty) {
                      showErrorToastMessage(
                          "Please select both addresses".translate(context));
                      return;
                    }

                    bookRide.updatePickupAddress(
                      pickupAddress: selected.pickupAddressController.text,
                    );
                    bookRide.updateDropOffAddress(
                      dropoffAddress: selected.dropOffAddressController.text,
                    );

                    if (bookRide.state.pickupAddress.isNotEmpty &&
                        bookRide.state.dropoffAddress.isNotEmpty &&
                        bookRide.state.pickupAddressLatitude.isNotEmpty &&
                        bookRide.state.pickupAddressLongitude.isNotEmpty &&
                        bookRide.state.dropoffAddressLatitude.isNotEmpty &&
                        bookRide.state.dropoffAddressLongitude.isNotEmpty) {
                      goTo(const LoadingNearbySearchScreen());
                      showButton = true;
                    }

                    setState(() {});
                  },
                );
              },
            ),
          ],
          if (context
                  .read<SelectedAddressCubit>()
                  .dropOffAddressController
                  .text
                  .isNotEmpty &&
              showButton)
            Padding(
              padding: const EdgeInsets.all(20),
              child: CustomsButtons(
                text: "Find nearby drivers".translate(context),
                textColor: blackColor,
                backgroundColor: themeColor,
                onPressed: _proceedToNearbyDrivers,
              ),
            ),
        ],
      ),
    );
  }

  void _proceedToNearbyDrivers() {
    final selected = context.read<SelectedAddressCubit>();
    final bookRide = context.read<BookRideRealTimeDataBaseCubit>();

    if (selected.pickupAddressController.text.isEmpty ||
        selected.dropOffAddressController.text.isEmpty) {
      showErrorToastMessage("Please select both addresses".translate(context));
      return;
    }

    bookRide.updatePickupAddress(
      pickupAddress: selected.pickupAddressController.text,
    );
    bookRide.updateDropOffAddress(
      dropoffAddress: selected.dropOffAddressController.text,
    );

    if (bookRide.state.pickupAddressLatitude.isEmpty ||
        bookRide.state.pickupAddressLongitude.isEmpty) {
      showErrorToastMessage(
          "Please select a pickup location".translate(context));
      return;
    }

    if (bookRide.state.dropoffAddressLatitude.isEmpty ||
        bookRide.state.dropoffAddressLongitude.isEmpty) {
      showErrorToastMessage(
          "Please select a drop-off location".translate(context));
      return;
    }

    _addRecentDropLocation(
      selected.dropOffAddressController.text,
      bookRide.state.dropoffAddressLatitude,
      bookRide.state.dropoffAddressLongitude,
    );

    goTo(const LoadingNearbySearchScreen());
  }

  List<TextSpan> _formatSuggestion(String suggestion) {
    final parts = suggestion.split(',');
    return [
      TextSpan(
        text: parts.first.trim(),
        style: heading3Grey1(context).copyWith(fontSize: 15),
      ),
      if (parts.length > 1)
        TextSpan(
          text: "\n${parts.sublist(1).join(',').trim()}",
          style: regular(context).copyWith(color: grey2),
        ),
    ];
  }
}
