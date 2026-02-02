import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide Size;
import 'package:ride_on/core/services/mapbox_service.dart';
import 'package:ride_on/core/utils/translate.dart';
import 'package:ride_on/features/booking/presentation/cubit/book_ride_cubit.dart';
import 'package:ride_on/features/home/presentation/cubit/user_current_location_cubit.dart';
import '../../../../core/utils/common_widget.dart';
import '../../../../core/utils/theme/project_color.dart';
import '../../../../core/utils/theme/theme_style.dart';

class SearchMapScreen extends StatefulWidget {
  final String? selectedAddressTitle;
  final bool? checkStatus;
  const SearchMapScreen(
      {super.key, this.selectedAddressTitle, this.checkStatus});
  @override
  State<SearchMapScreen> createState() => _SearchMapScreenState();
}

class _SearchMapScreenState extends State<SearchMapScreen> {
  double selectedMapLat = 28.5865;
  double selectedMapLng = 77.3152;
  MapboxMap? mapController;
  TextEditingController textEditingAddressSearchController =
      TextEditingController();
  FocusNode focusNode1 = FocusNode();
  List<MapboxSuggestion> _suggestions = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      selectedMapLat = double.parse(context
          .read<BookRideRealTimeDataBaseCubit>()
          .state
          .pickupAddressLatitude);
      selectedMapLng = double.parse(context
          .read<BookRideRealTimeDataBaseCubit>()
          .state
          .pickupAddressLongitude);

      textEditingAddressSearchController.clear();
    });
    super.initState();
  }

  void _onMapCreated(MapboxMap controller) {
    mapController = controller;
    if (selectedMapLat != 0 && selectedMapLng != 0) {
      mapController?.flyTo(
        CameraOptions(
            center: Point(
                coordinates: Position(selectedMapLng, selectedMapLat)),
            zoom: 14),
        MapAnimationOptions(duration: 500, startDelay: 0),
      );
    }
  }

  void _zoomIn() {
    mapController?.setCamera(CameraOptions(
        zoom: 16)); // Approximate zoom in - will be relative to current
  }

  void _zoomOut() {
    mapController?.setCamera(CameraOptions(zoom: 12));
  }

  void _moveToCurrentLocation({required double lat, required double lng}) {
    selectedMapLat = lat;
    selectedMapLng = lng;
    mapController?.flyTo(
      CameraOptions(
          center: Point(coordinates: Position(lng, lat)), zoom: 14),
      MapAnimationOptions(duration: 500, startDelay: 0),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchDebounce?.cancel();
    super.dispose();
  }

  Timer? _debounce;
  Timer? _searchDebounce;

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () async {
      if (query.isEmpty) {
        setState(() => _suggestions = []);
        return;
      }
      final results = await MapboxService().searchAutocomplete(query: query);
      if (mounted) {
        setState(() => _suggestions = results);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        toolbarHeight: 55,
        elevation: 0,
        surfaceTintColor: Colors.white,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
            widget.checkStatus == true
                ? "Pickup Location".translate(context)
                : "Drop-off Location".translate(context),
            style: headingBlack(context)
                .copyWith(fontSize: 18, color: blackColor)),
        leadingWidth: 80,
        leading: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
          ),
          child: InkWell(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: notifires.getbgcolor,
                    border: Border.all(color: notifires.getGrey3whiteColor)),
                child: Icon(Icons.arrow_back,
                    size: 20, color: notifires.getwhiteblackColor)),
          ),
        ),
        bottom: PreferredSize(
            preferredSize: const Size(double.infinity, 60),
            child: Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                Padding(
                  padding:
                      const EdgeInsets.only(bottom: 10, left: 20, right: 20),
                  child: SizedBox(
                    width: double.maxFinite,
                    height: 60,
                    child: Container(
                      decoration: BoxDecoration(
                        color: whiteColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: grey4),
                      ),
                      child: TextField(
                        controller: textEditingAddressSearchController,
                        focusNode: focusNode1,
                        style: regularBlack(context).copyWith(fontSize: 14),
                        onChanged: _onSearchChanged,
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.location_on_outlined,
                            color: blackColor,
                          ),
                          hintStyle:
                              regular3(context).copyWith(color: blackColor),
                          hintText: "Search Address".translate(context),
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )),
      ),
      body: Stack(
        children: [
          BlocBuilder<UpdateSearchMapAddressCubit, UpdateSearchMapAddressState>(
              builder: (context, state) {
            if (state is UpdateSearchMapAddresSuccess) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                textEditingAddressSearchController.text =
                    state.currentAddress.toString();
                context.read<UpdateSearchMapAddressCubit>().removeAddress();
              });
            }
            return MapWidget(
              cameraOptions: CameraOptions(
                center: Point(
                    coordinates:
                        Position(selectedMapLng, selectedMapLat)),
                zoom: 14,
              ),
              onMapCreated: _onMapCreated,
              onCameraChangeListener: _onCameraChange,
            );
          }),

          Positioned(
            top: 0,
            right: 0,
            bottom: 0,
            left: 0,
            child: Transform.translate(
              offset: const Offset(0, -15),
              child: Center(
                child: Image.asset(
                  "assets/images/dropmarker.png",
                  height: 34,
                  width: 34,
                  alignment: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Suggestions overlay
          if (_suggestions.isNotEmpty)
            Positioned(
              top: 0,
              left: 20,
              right: 20,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 250),
                  decoration: BoxDecoration(
                    color: notifires.getbgcolor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _suggestions.length,
                    separatorBuilder: (_, __) =>
                        Divider(color: blackColor, thickness: 1),
                    itemBuilder: (context, index) {
                      final suggestion = _suggestions[index];
                      return InkWell(
                        onTap: () {
                          textEditingAddressSearchController.text =
                              suggestion.description;
                          setState(() => _suggestions = []);
                          _moveToCurrentLocation(
                              lat: suggestion.lat, lng: suggestion.lng);
                          focusNode1.unfocus();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          child: Row(
                            children: [
                              Icon(Icons.location_on, color: blackColor),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  suggestion.description,
                                  style: regular2(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

          Positioned(
            top: 40,
            right: 16,
            child: zoomButton(
              icon: Icons.zoom_out,
              onPressed: () {
                _zoomOut();
              },
            ),
          ),

          Positioned(
            top: 90,
            right: 16,
            child: zoomButton(
              icon: Icons.zoom_in,
              onPressed: () {
                _zoomIn();
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: whiteColor,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Quickly type your address or drop".translate(context),
              style: heading3Grey1(context),
            ),
            const SizedBox(height: 10),
            CustomsButtons(
              text: "Set Address",
              backgroundColor: themeColor,
              onPressed: () {
                if (textEditingAddressSearchController.text.isNotEmpty) {
                  if (widget.checkStatus == true) {
                    context
                        .read<SelectedAddressCubit>()
                        .updateIsSelectePickupdAddress(
                            isCheckedSelectedPickup: true);
                    context
                        .read<SelectedAddressCubit>()
                        .updateIsSelectedDropOffAddress(
                            isCheckedSelectedDropOff: false);
                    context
                        .read<SelectedAddressCubit>()
                        .updateIsCrossIconSelectePickup(
                            icheckedCrossIconPickup: true);
                    context
                            .read<SelectedAddressCubit>()
                            .pickupAddressController
                            .text =
                        textEditingAddressSearchController.text.toString();
                    context.read<GetCordinatesCubit>().getCoordinates(
                        address:
                            textEditingAddressSearchController.text.toString());

                    Navigator.of(context).pop();
                  } else {
                    context
                        .read<SelectedAddressCubit>()
                        .updateIsSelectePickupdAddress(
                            isCheckedSelectedPickup: false);
                    context
                        .read<SelectedAddressCubit>()
                        .updateIsSelectedDropOffAddress(
                            isCheckedSelectedDropOff: true);
                    context
                        .read<SelectedAddressCubit>()
                        .updateIsCrossIconSelectedDropOff(
                            ischeckedCrossIconDropOff: true);

                    context
                            .read<SelectedAddressCubit>()
                            .dropOffAddressController
                            .text =
                        textEditingAddressSearchController.text.toString();
                    context.read<GetCordinatesCubit>().getCoordinates(
                        address:
                            textEditingAddressSearchController.text.toString());

                    if (context
                            .read<SelectedAddressCubit>()
                            .dropOffAddressController
                            .text ==
                        context
                            .read<SelectedAddressCubit>()
                            .pickupAddressController
                            .text) {
                      showErrorToastMessage("Please select different address");
                      return;
                    }
                    Navigator.of(context).pop();
                  }
                } else {
                  showErrorToastMessage(
                      "please selected the address".translate(context));
                }
              },
              textColor: blackColor,
            ),
          ],
        ),
      ),
    );
  }

  void _onCameraChange(CameraChangedEventData event) {
    final center = event.cameraState.center;
    selectedMapLat = center.coordinates.lat.toDouble();
    selectedMapLng = center.coordinates.lng.toDouble();

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 700), () {
      context.read<UpdateSearchMapAddressCubit>().removeAddress();
      context.read<UpdateSearchMapAddressCubit>().getAddressFromLatLng(
          latitude: selectedMapLat, longitude: selectedMapLng);
    });
  }
}
