import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mb;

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
  // ── Set to false to enable real API calls ──
  static const bool _testMode = false;

  double selectedMapLat = 0;
  double selectedMapLng = 0;

  mb.MapboxMap? _mapboxMap;

  Uint8List? _markerIconBytes;

  mb.PointAnnotationManager? _pointManager;
  mb.PointAnnotation? _selectedPoint; // red marker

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
    _loadMarkerIcon();
    _initializeLocation();
  }

  Future<void> _loadMarkerIcon() async {
    try {
      final byteData = await rootBundle.load('assets/images/dropmarker.png');
      _markerIconBytes = byteData.buffer.asUint8List();
    } catch (e) {
      debugPrint('Failed to load marker icon: $e');
    }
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

    // Try to use existing pickup coordinates if available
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
      });
      return;
    }

    // Otherwise detect current location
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
      });

      await _flyToLocation(lat: position.latitude, lng: position.longitude);
      await _placeMarkerAndGeocode(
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

  Future<void> _onMapCreated(mb.MapboxMap mapboxMap) async {
    _mapboxMap = mapboxMap;

    // ✅ Enable Blue Dot (User location puck)
    await _mapboxMap!.location.updateSettings(
      mb.LocationComponentSettings(
        enabled: true,
        pulsingEnabled: true,
      ),
    );

    _pointManager =
        await _mapboxMap!.annotations.createPointAnnotationManager();

    // Fly to initial position and place marker if already resolved
    if (selectedMapLat != 0 && selectedMapLng != 0) {
      await _flyToLocation(lat: selectedMapLat, lng: selectedMapLng);
      await _placeMarkerAndGeocode(lat: selectedMapLat, lng: selectedMapLng);
    }
  }

  void _onMapTap(mb.MapContentGestureContext context) {
    final point = context.point;

    final lat = point.coordinates.lat.toDouble();
    final lng = point.coordinates.lng.toDouble();

    selectedMapLat = lat;
    selectedMapLng = lng;

    _placeMarkerAndGeocode(lat: lat, lng: lng);
  }

  Future<void> _placeMarkerAndGeocode({
    required double lat,
    required double lng,
  }) async {
    await _updateMarker(lat: lat, lng: lng);
    await _reverseGeocodePosition(lat: lat, lng: lng);
  }

  Future<void> _updateMarker({
    required double lat,
    required double lng,
  }) async {
    if (_pointManager == null) return;

    // delete previous marker
    if (_selectedPoint != null) {
      await _pointManager!.delete(_selectedPoint!);
      _selectedPoint = null;
    }

    // create new marker
    _selectedPoint = await _pointManager!.create(
      mb.PointAnnotationOptions(
        geometry: mb.Point(coordinates: mb.Position(lng, lat)),
        image: _markerIconBytes, // PNG bytes
        iconSize: 1.0,
      ),
    );

    if (mounted) {
      setState(() => _hasPlacedMarker = true);
    }
  }

  Future<void> _flyToLocation(
      {required double lat, required double lng}) async {
    if (_mapboxMap == null) return;

    await _mapboxMap!.flyTo(
      mb.CameraOptions(
        center: mb.Point(coordinates: mb.Position(lng, lat)),
        zoom: 15,
      ),
      mb.MapAnimationOptions(duration: 800),
    );
  }

  Future<void> _goToMyLocation() async {
    if (_testMode) {
      selectedMapLat = 31.9539;
      selectedMapLng = 35.9106;
      await _flyToLocation(lat: selectedMapLat, lng: selectedMapLng);
      await _placeMarkerAndGeocode(lat: selectedMapLat, lng: selectedMapLng);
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
      await _flyToLocation(lat: position.latitude, lng: position.longitude);
      await _placeMarkerAndGeocode(
          lat: position.latitude, lng: position.longitude);
    } catch (e) {
      debugPrint('Error getting current location: $e');
      if (mounted) {
        showErrorToastMessage(
            "Could not detect your location".translate(context));
      }
    }
  }

  Future<void> _zoomIn() async {
    if (_mapboxMap == null) return;
    final cam = await _mapboxMap!.getCameraState();
    await _mapboxMap!.easeTo(
      mb.CameraOptions(zoom: cam.zoom + 1),
      mb.MapAnimationOptions(duration: 250),
    );
  }

  Future<void> _zoomOut() async {
    if (_mapboxMap == null) return;
    final cam = await _mapboxMap!.getCameraState();
    await _mapboxMap!.easeTo(
      mb.CameraOptions(zoom: cam.zoom - 1),
      mb.MapAnimationOptions(duration: 250),
    );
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
        // Only update address if we got a readable result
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

    // If the text is all numbers/symbols or looks like coordinates/plus code,
    // return empty so reverse geocoding can retry or user can search manually
    final looksNumeric = RegExp(r'^[0-9\.\-\+\s,]+$').hasMatch(s);
    final looksPlusCode =
        RegExp(r'^[23456789CFGHJMPQRVWX\+\s]+$').hasMatch(s) && s.contains('+');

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

    setState(() => _suggestions = []);

    await _flyToLocation(lat: suggestion.lat, lng: suggestion.lng);
    await _placeMarkerAndGeocode(lat: suggestion.lat, lng: suggestion.lng);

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
      // Pickup location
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
      // Drop-off location
      selectedCubit.updateIsSelectePickupdAddress(
          isCheckedSelectedPickup: false);
      selectedCubit.updateIsSelectedDropOffAddress(
          isCheckedSelectedDropOff: true);
      selectedCubit.updateIsCrossIconSelectedDropOff(
          ischeckedCrossIconDropOff: true);
      selectedCubit.dropOffAddressController.text = addressText;

      // Check if pickup == dropoff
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
    _pointManager?.deleteAll(); // cleanup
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
                padding: const EdgeInsets.only(bottom: 10, left: 20, right: 20),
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
                        prefixIcon:
                            Icon(Icons.location_on_outlined, color: blackColor),
                        suffixIcon: _isReverseGeocoding
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: SizedBox(
                                  width: 14,
                                  height: 14,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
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
            mb.MapWidget(
              onMapCreated: _onMapCreated,
              onTapListener: _onMapTap,
              cameraOptions: mb.CameraOptions(
                center: mb.Point(
                    coordinates: mb.Position(selectedMapLng, selectedMapLat)),
                zoom: 15,
              ),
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
              child: zoomButton(icon: Icons.zoom_out, onPressed: _zoomOut),
            ),
            Positioned(
              top: 90,
              right: 16,
              child: zoomButton(icon: Icons.zoom_in, onPressed: _zoomIn),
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
            Text("Tap on the map or search for an address".translate(context),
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
