import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:riden_user_app/Core/Services/location_service.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Home/Domain/Repositories/i_home_repository.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/user_current_location_cubit.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

class SearchMapScreen extends StatefulWidget {
  final String? selectedAddressTitle;
  final bool? checkStatus;
  const SearchMapScreen(
      {super.key, this.selectedAddressTitle, this.checkStatus});

  @override
  State<SearchMapScreen> createState() => _SearchMapScreenState();
}

class _SearchMapScreenState extends State<SearchMapScreen> {
  static const bool _testMode = false;

  double selectedMapLat = 0;
  double selectedMapLng = 0;

  final MapController _mapController = MapController();

  final TextEditingController _addressController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final IHomeRepository _homeRepository = sl<IHomeRepository>();
  List<AddressSuggestion> _suggestions = [];

  bool _isLoadingLocation = true;
  bool _isReverseGeocoding = false;
  bool _hasPlacedMarker = false;

  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    if (_testMode) {
      setState(() {
        selectedMapLat = 31.9539;
        selectedMapLng = 35.9106;
        _isLoadingLocation = false;
        _addressController.text = '123 Mock Street, Amman, Jordan';
      });
      return;
    }

    final bookingState = context.read<BookRideRealTimeDataBaseCubit>().state;
    final existingLat =
        double.tryParse(bookingState.pickupAddressLatitude) ?? 0;
    final existingLng =
        double.tryParse(bookingState.pickupAddressLongitude) ?? 0;

    if (existingLat != 0 && existingLng != 0) {
      setState(() {
        selectedMapLat = existingLat;
        selectedMapLng = existingLng;
        _isLoadingLocation = false;
        _hasPlacedMarker = true;
      });
      _reverseGeocodePosition(lat: existingLat, lng: existingLng);
      return;
    }

    await _detectCurrentLocation();
  }

  Future<void> _detectCurrentLocation() async {
    setState(() => _isLoadingLocation = true);

    try {
      final hasPermission =
          await LocationService().ensureLocationAvailable(context);
      if (!hasPermission) {
        if (mounted) {
          setState(() => _isLoadingLocation = false);
          showErrorToastMessage(
            "Location permission is required to detect your position"
                .translate(context),
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      );

      if (!mounted) return;

      setState(() {
        selectedMapLat = position.latitude;
        selectedMapLng = position.longitude;
        _isLoadingLocation = false;
        _hasPlacedMarker = true;
      });

      _mapController.move(
          LatLng(position.latitude, position.longitude), 15);
      _reverseGeocodePosition(
          lat: position.latitude, lng: position.longitude);
    } catch (e) {
      debugPrint('Error getting current location: $e');
      if (mounted) {
        setState(() => _isLoadingLocation = false);
        showErrorToastMessage(
            "Could not detect your location".translate(context));
      }
    }
  }

  void _onMapTap(TapPosition tapPosition, LatLng point) {
    selectedMapLat = point.latitude;
    selectedMapLng = point.longitude;

    setState(() => _hasPlacedMarker = true);
    _reverseGeocodePosition(lat: point.latitude, lng: point.longitude);
  }

  Future<void> _goToMyLocation() async {
    if (_testMode) {
      selectedMapLat = 31.9539;
      selectedMapLng = 35.9106;
      _mapController.move(LatLng(selectedMapLat, selectedMapLng), 15);
      _reverseGeocodePosition(lat: selectedMapLat, lng: selectedMapLng);
      return;
    }

    try {
      final hasPermission =
          await LocationService().ensureLocationAvailable(context);
      if (!hasPermission) return;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      );

      if (!mounted) return;

      selectedMapLat = position.latitude;
      selectedMapLng = position.longitude;
      setState(() => _hasPlacedMarker = true);
      _mapController.move(
          LatLng(position.latitude, position.longitude), 15);
      _reverseGeocodePosition(
          lat: position.latitude, lng: position.longitude);
    } catch (e) {
      debugPrint('Error getting current location: $e');
      if (mounted) {
        showErrorToastMessage(
            "Could not detect your location".translate(context));
      }
    }
  }

  Future<void> _reverseGeocodePosition({
    required double lat,
    required double lng,
  }) async {
    if (lat == 0 && lng == 0) return;

    setState(() => _isReverseGeocoding = true);

    try {
      final address = await _homeRepository.reverseGeocode(
        latitude: lat,
        longitude: lng,
      );

      if (!mounted) return;

      final cleaned = _normalizeHumanAddress(address, lat: lat, lng: lng);

      setState(() {
        if (cleaned.isNotEmpty) {
          _addressController.text = cleaned;
        }
        _isReverseGeocoding = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isReverseGeocoding = false);
    }
  }

  String _normalizeHumanAddress(String? raw,
      {required double lat, required double lng}) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return '';

    final looksNumeric = RegExp(r'^[0-9\.\-\+\s,]+$').hasMatch(s);
    final looksPlusCode =
        RegExp(r'^[23456789CFGHJMPQRVWX\+\s]+$').hasMatch(s) &&
            s.contains('+');

    if (looksNumeric || looksPlusCode) return '';

    return s;
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () async {
      if (query.isEmpty) {
        setState(() => _suggestions = []);
        return;
      }

      if (_testMode) {
        if (mounted) {
          setState(() {
            _suggestions = [
              AddressSuggestion(
                  description: '$query Street, Downtown',
                  lat: 31.9539,
                  lng: 35.9106),
              AddressSuggestion(
                  description: '$query Avenue, City Center',
                  lat: 31.9600,
                  lng: 35.9200),
              AddressSuggestion(
                  description: '$query Road, North District',
                  lat: 31.9700,
                  lng: 35.9300),
            ];
          });
        }
        return;
      }

      final results = await _homeRepository.searchAutocomplete(query);
      if (mounted) {
        setState(() => _suggestions = results
            .map((s) => AddressSuggestion(
                  description: s['description'] as String,
                  lat: (s['lat'] as num).toDouble(),
                  lng: (s['lng'] as num).toDouble(),
                ))
            .toList());
      }
    });
  }

  Future<void> _onSuggestionSelected(AddressSuggestion suggestion) async {
    _addressController.text = suggestion.description;
    selectedMapLat = suggestion.lat;
    selectedMapLng = suggestion.lng;

    setState(() {
      _suggestions = [];
      _hasPlacedMarker = true;
    });

    _mapController.move(LatLng(suggestion.lat, suggestion.lng), 15);
    _searchFocusNode.unfocus();
  }

  void _onSetAddress() {
    if (!_hasPlacedMarker || (selectedMapLat == 0 && selectedMapLng == 0)) {
      showErrorToastMessage(
          "Please tap on the map to select a location".translate(context));
      return;
    }

    if (_testMode) {
      debugPrint('TEST MODE — Set Address: "${_addressController.text}" '
          'lat=$selectedMapLat, lng=$selectedMapLng');
      Navigator.of(context).pop();
      return;
    }

    final addressText = _addressController.text.isNotEmpty
        ? _addressController.text
        : "Selected location";
    final selectedCubit = context.read<SelectedAddressCubit>();
    final bookRideCubit = context.read<BookRideRealTimeDataBaseCubit>();

    if (widget.checkStatus == true) {
      selectedCubit.updateIsSelectePickupdAddress(
          isCheckedSelectedPickup: true);
      selectedCubit.updateIsSelectedDropOffAddress(
          isCheckedSelectedDropOff: false);
      selectedCubit.updateIsCrossIconSelectePickup(
          icheckedCrossIconPickup: true);
      selectedCubit.pickupAddressController.text = addressText;

      bookRideCubit.updatePickupLatAndLng(
        pickupAddressLatitude: selectedMapLat.toString(),
        pickupAddressLongitude: selectedMapLng.toString(),
      );
      bookRideCubit.updatePickupAddress(pickupAddress: addressText);
    } else {
      selectedCubit.updateIsSelectePickupdAddress(
          isCheckedSelectedPickup: false);
      selectedCubit.updateIsSelectedDropOffAddress(
          isCheckedSelectedDropOff: true);
      selectedCubit.updateIsCrossIconSelectedDropOff(
          ischeckedCrossIconDropOff: true);
      selectedCubit.dropOffAddressController.text = addressText;

      if (selectedCubit.dropOffAddressController.text ==
          selectedCubit.pickupAddressController.text) {
        showErrorToastMessage(
            "Please select different address".translate(context));
        return;
      }

      bookRideCubit.updateDropOffLatAndLng(
        dropoffAddressLatitude: selectedMapLat.toString(),
        dropoffAddressLongitude: selectedMapLng.toString(),
      );
      bookRideCubit.updateDropOffAddress(dropoffAddress: addressText);
    }

    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _addressController.dispose();
    _searchFocusNode.dispose();
    _mapController.dispose();
    super.dispose();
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
          style:
              headingBlack(context).copyWith(fontSize: 18, color: blackColor),
        ),
        leadingWidth: 80,
        leading: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: InkWell(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: notifires.getbgcolor,
                border: Border.all(color: notifires.getGrey3whiteColor),
              ),
              child: Icon(Icons.arrow_back,
                  size: 20, color: notifires.getwhiteblackColor),
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 60),
          child: Column(
            children: [
              const SizedBox(height: 10),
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
                      controller: _addressController,
                      focusNode: _searchFocusNode,
                      style: regularBlack(context).copyWith(fontSize: 14),
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.location_on_outlined,
                            color: blackColor),
                        suffixIcon: _isReverseGeocoding
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                ),
                              )
                            : _addressController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear,
                                        color: blackColor, size: 18),
                                    onPressed: () {
                                      _addressController.clear();
                                      setState(() => _suggestions = []);
                                    },
                                  )
                                : null,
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
          ),
        ),
      ),
      body: Stack(
        children: [
          if (!_isLoadingLocation)
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(selectedMapLat, selectedMapLng),
                initialZoom: 15,
                onTap: _onMapTap,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.ridenapp.user',
                ),
                if (_hasPlacedMarker)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(selectedMapLat, selectedMapLng),
                        width: 50,
                        height: 50,
                        child: const Icon(
                          Icons.location_pin,
                          size: 50,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
              ],
            )
          else
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text("Detecting your location...".translate(context),
                      style: regular2(context)),
                ],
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
                        onTap: () => _onSuggestionSelected(suggestion),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          child: Row(
                            children: [
                              Icon(Icons.location_on, color: blackColor),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(suggestion.description,
                                    style: regular2(context)),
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

          // Map control buttons
          if (!_isLoadingLocation) ...[
            Positioned(
              top: 40,
              right: 16,
              child: zoomButton(icon: Icons.zoom_out, onPressed: () {
                final cam = _mapController.camera;
                _mapController.move(cam.center, cam.zoom - 1);
              }),
            ),
            Positioned(
              top: 90,
              right: 16,
              child: zoomButton(icon: Icons.zoom_in, onPressed: () {
                final cam = _mapController.camera;
                _mapController.move(cam.center, cam.zoom + 1);
              }),
            ),
            Positioned(
              top: 140,
              right: 16,
              child: zoomButton(
                  icon: Icons.my_location, onPressed: _goToMyLocation),
            ),
          ],

          // Hint text when no marker placed yet
          if (!_isLoadingLocation && !_hasPlacedMarker)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "Tap on the map to select a location".translate(context),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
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
                "Tap on the map or search for an address".translate(context),
                style: heading3Grey1(context)),
            const SizedBox(height: 10),
            CustomsButtons(
              text: "Set Address",
              backgroundColor: themeColor,
              onPressed: _onSetAddress,
              textColor: blackColor,
            ),
          ],
        ),
      ),
    );
  }
}
