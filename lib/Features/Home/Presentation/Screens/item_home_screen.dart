import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// ✅ حذف flutter_svg لأنه غير مستخدم في الصفحة بعد إزالة الخلفية
// import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';
import 'package:riden_user_app/Core/Services/location_service.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Core/Utils/common_widget.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Widgets/drawer_custom.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/book_ride_cubit.dart';
import 'package:riden_user_app/Features/Home/Domain/Entities/category.dart';
import 'package:riden_user_app/Features/Home/Presentation/Cubit/user_current_location_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Screens/loading_nearby_search_screen.dart';
import 'package:riden_user_app/Features/Map/Presentation/Screens/route_location_screen.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';
import 'package:riden_user_app/Core/Widgets/connectivity_wrapper.dart';
import 'package:riden_user_app/Features/Vehicle/Presentation/Cubit/general_cubit.dart';
import 'package:riden_user_app/Features/Profile/Presentation/Cubit/edit_profile_cubit.dart';
import 'package:riden_user_app/Features/Booking/Presentation/Cubit/update_ride_request_parameter.dart';
import 'package:riden_user_app/Features/Vehicle/Presentation/Cubit/get_vehicle_category_cubit.dart';
import 'package:riden_user_app/Features/Notifications/Presentation/Screens/notifications_screen.dart';

class ItemHomeScreen extends StatefulWidget {
  const ItemHomeScreen({super.key});

  @override
  State<ItemHomeScreen> createState() => _ItemHomeScreenState();
}

class _ItemHomeScreenState extends State<ItemHomeScreen> {
  final ValueNotifier<List<double>> _selectedLocation = ValueNotifier([0, 0]);
  static const List<double> _defaultLocation = [37.7749, -122.4194];

  Timer? _debounceTimer;
  bool showAlert = false;

  // ===== Promo Carousel (Auto scroll) =====
  late PageController _promoController;
  Timer? _promoTimer;
  int _promoIndex = 0;
  bool _userInteracting = false;

  final List<Map<String, String>> _promos = [
    {
      "title1": "Get 20% Off",
      "title2": "Your First Ride",
      "img": "assets/images/appIcon.png",
    },
    {
      "title1": "Free Delivery",
      "title2": "On First Order",
      "img": "assets/images/appIcon.png",
    },
    {
      "title1": "New Offers",
      "title2": "This Week Only",
      "img": "assets/images/appIcon.png",
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadRecentDropLocations();
    isNumeric = false;

    _promoController = PageController(viewportFraction: 0.92);
    // _startAutoScroll();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<MyImageCubit>().updateMyImage(myImage);

      context
          .read<BookRideRealTimeDataBaseCubit>()
          .updateUserImageUrl(userImageUrl: myImage);

      context
          .read<UpdateRideRequestParameterCubit>()
          .updateFirebaseUserParameter(
        rideId: context.read<BookRideRealTimeDataBaseCubit>().state.rideId,
        userParameter: {"userImageUrl": myImage},
      );

      context.read<NameCubit>().updateName(loginModel?.data?.firstName ?? "");
      context.read<EmailCubit>().updateEmail(loginModel?.data?.email ?? "");
      _initializeApp();
    });
  }

  // void _startAutoScroll() {
  //   _promoTimer?.cancel();
  //   _promoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
  //     if (!mounted) return; // ✅ يمنع أي شغل بعد dispose
  //     if (!_promoController.hasClients) return;
  //     if (_userInteracting) return;

  //     _promoIndex++;
  //     if (_promoIndex >= _promos.length) _promoIndex = 0;
  //     if (_promoController.positions.isEmpty) return;
  //     final position = _promoController.position;
  //     if (!position.hasContentDimensions) return;

  //     _promoController.animateToPage(
  //       _promoIndex,
  //       duration: const Duration(milliseconds: 450),
  //       curve: Curves.easeInOut,
  //     );
  //   });
  // }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _debounceTimer = null;

    _promoTimer?.cancel();
    _promoTimer = null;

    _selectedLocation.dispose();
    _promoController.dispose();

    super.dispose();
  }

  List<Map<String, String>> recentDropLocations = [];

  void _loadRecentDropLocations() {
    final storedList = sl<StorageService>().get('recent_drop_locations') ?? [];
    if (storedList is List) {
      recentDropLocations =
          storedList.map((e) => Map<String, String>.from(e)).toList();
    }
    if (mounted) setState(() {});
  }

  String _currentAddress = "";
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isInitialLocationLoaded = false;
  bool _isLoadingLocation = false;

  Future<void> _initializeApp() async {
    context.read<GetVehicleDataCubit>().getAllCategories();
    getCurrency(context);
    getUserDataLocallyToHandleTheState(context);
    await _loadInitialLocation();
  }

  Future<void> _loadInitialLocation() async {
    if (_isInitialLocationLoaded) return;

    // أول شيء: cached
    final cachedLocation = await _loadCachedLocation();
    if (cachedLocation != null) {
      _selectedLocation.value = cachedLocation;
      if (mounted) setState(() => _isInitialLocationLoaded = true);
    }

    // ثاني شيء: live GPS
    await startLiveLocationTracking(isInitialLoad: true);

    if (mounted) setState(() => _isInitialLocationLoaded = true);
  }

  Future<List<double>?> _loadCachedLocation() async {
    final lat = sl<StorageService>().get('last_latitude');
    final lng = sl<StorageService>().get('last_longitude');
    if (lat != null && lng != null) return [lat, lng];
    return null;
  }

  Future<void> startLiveLocationTracking({bool isInitialLoad = false}) async {
    if (_isLoadingLocation) return;

    try {
      if (mounted) setState(() => _isLoadingLocation = true);

      final locationAvailable =
          await LocationService().ensureLocationAvailable(context);
      if (!locationAvailable) {
        if (mounted) setState(() => showAlert = true);
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      );

      _selectedLocation.value = [position.latitude, position.longitude];

      // ✅ تخزين آخر موقع
      Hive.box('appBox').put('last_latitude', position.latitude);
      Hive.box('appBox').put('last_longitude', position.longitude);

      updateUserLocation(position);
    } catch (e) {
      showErrorToastMessage('Error getting location: $e');
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  void updateUserLocation(Position position) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      context.read<UpdateCurrentAddressCubit>().getAddressFromLatLng(
            latitude: position.latitude,
            longitude: position.longitude,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ConnectivityWrapper(
      showBanner: true,
      child: PopScope(
        // ignore: deprecated_member_use
        onPopInvoked: (v) async => dialogExit(context),
        canPop: false,
        child: Builder(
          builder: (context) {
            return Scaffold(
              extendBodyBehindAppBar: true,
              drawer: MyDrawer(),
              endDrawer: MyDrawer(),
              key: _scaffoldKey,
              appBar: PreferredSize(
                preferredSize: const Size.fromHeight(170),
                child: Container(
                  color: Colors.transparent,
                  child: SafeArea(
                    child: Column(
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 5),
                        _buildLocationInput(),
                      ],
                    ),
                  ),
                ),
              ),
              body: Container(
                height: double.maxFinite,
                width: double.maxFinite,
                color: Colors.white,
                child: SafeArea(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPromoBanner(),
                        const SizedBox(height: 20),
                        if (recentDropLocations.isNotEmpty)
                          _buildRecentSearches(),
                        const SizedBox(height: 20),
                        _buildExploreSection(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Helper to open drawer
  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  // ✅ Header: Drawer button بدل البروفايل
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          InkWell(
            onTap: _openDrawer,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.menu_outlined, color: Colors.black),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<NameCubit, String>(builder: (context, name) {
                  return Row(
                    children: [
                      Text("Hi".translate(context),
                          style: heading2Grey1(context)),
                      const SizedBox(width: 7),
                      Text(name, style: heading2Grey1(context)),
                    ],
                  );
                }),
                Text(
                  "Where do you want to go today?".translate(context),
                  style: heading3Grey1(context).copyWith(color: grey2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.notifications_outlined,
                      color: blackColor, size: 24),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: themeColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Location input فقط (بدون زر drawer هنا)
  Widget _buildLocationInput() {
    return BlocBuilder<UpdateCurrentAddressCubit, UpdateCurrentAddressState>(
      builder: (context, state) {
        if (state is UpdateCurrentAddresSuccess) {
          _currentAddress = state.currentAddress ?? '';
          context
              .read<BookRideRealTimeDataBaseCubit>()
              .updatePickupAddress(pickupAddress: _currentAddress);

          context.read<BookRideRealTimeDataBaseCubit>().updatePickupLatAndLng(
                pickupAddressLatitude: state.lat.toString(),
                pickupAddressLongitude: state.lng.toString(),
              );

          // context.read<UpdateCurrentAddressCubit>().removeAddress();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    context
                        .read<VehicleDataUpdateCubit>()
                        .updateVehicleTypeSelectedId(1);

                    context
                        .read<SelectedAddressCubit>()
                        .pickupAddressController
                        .text = _currentAddress;

                    context
                        .read<GetSuggestionAddressCubit>()
                        .getSuggestions("");

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            UserSearchLocation(currentAddress: _currentAddress),
                      ),
                    );

                    _loadRecentDropLocations();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.05),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.green),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _currentAddress.isEmpty
                                ? "Your Current Location".translate(context)
                                : _currentAddress,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Colors.grey[700],
                                  fontSize: 14,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

// ✅ Promo Banner: Modern Card + Shadow + Auto-scroll + pause while user scrolls
  Widget _buildPromoBanner() {
    return Column(
      children: [
        SizedBox(
          height: 140,
          child: NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              // وقف الأوتو أثناء سحب المستخدم
              if (notification.direction == ScrollDirection.idle) {
                _userInteracting = false;
              } else {
                _userInteracting = true;
              }
              return false;
            },
            child: PageView.builder(
              controller: _promoController,
              itemCount: _promos.length,
              onPageChanged: (i) => setState(() => _promoIndex = i),
              itemBuilder: (context, index) {
                final p = _promos[index];

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.06),
                          width: 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          children: [
                            // Accent strip
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              child: Container(
                                width: 8,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      themeColor.withValues(alpha: 0.95),
                                      themeColor.withValues(alpha: 0.55),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Soft background circles
                            Positioned(
                              right: -40,
                              top: -30,
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: themeColor.withValues(alpha: 0.10),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 20,
                              bottom: -35,
                              child: Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),

                            Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: [
                                    // IMAGE (على اليسار)
                                    Expanded(
                                      flex: 3,
                                      child: Container(
                                        height: 86,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.06),
                                              blurRadius: 12,
                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Image.asset(
                                            p["img"] ??
                                                "assets/images/appIcon.png",
                                            height: 56,
                                            width: 56,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 6,
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 4),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              (p["title1"] ?? "")
                                                  .translate(context),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: heading2Grey1(context)
                                                  .copyWith(
                                                color: Colors.black,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 16,
                                                height: 1.1,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              (p["title2"] ?? "")
                                                  .translate(context),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: regular(context).copyWith(
                                                color: Colors.black
                                                    .withValues(alpha: 0.65),
                                                fontSize: 13,
                                                height: 1.2,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 7,
                                              ),
                                              decoration: BoxDecoration(
                                                color: themeColor.withValues(
                                                    alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                border: Border.all(
                                                  color: themeColor.withValues(
                                                      alpha: 0.25),
                                                ),
                                              ),
                                              child: Text(
                                                "View offer".translate(context),
                                                style:
                                                    regular(context).copyWith(
                                                  color: themeColor,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                )),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_promos.length, (i) {
            final active = i == _promoIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color:
                    active ? themeColor : Colors.black.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildRecentSearches() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Recent Searches".translate(context),
              style: heading3Grey1(context).copyWith(fontSize: 14),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentDropLocations.length,
              itemBuilder: (context, index) {
                final item = recentDropLocations[index];
                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                  leading: Icon(Icons.history, color: themeColor),
                  title: Text(
                    item['address'] ?? "",
                    style: regular(context)
                        .copyWith(color: notifires.getGrey1whiteColor),
                  ),
                  onTap: () {
                    if (_currentAddress.isEmpty) {
                      showAlert = false;
                      startLiveLocationTracking();
                      setState(() {});
                      return;
                    }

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

                    final bookRide =
                        context.read<BookRideRealTimeDataBaseCubit>();

                    bookRide.updatePickupAddress(
                        pickupAddress: _currentAddress);
                    bookRide.updateDropOffAddress(
                      dropoffAddress: item['address'] ?? "",
                    );

                    if (bookRide.state.pickupAddress.isNotEmpty &&
                        bookRide.state.dropoffAddress.isNotEmpty &&
                        bookRide.state.pickupAddressLatitude.isNotEmpty &&
                        bookRide.state.pickupAddressLongitude.isNotEmpty &&
                        bookRide.state.dropoffAddressLatitude.isNotEmpty &&
                        bookRide.state.dropoffAddressLongitude.isNotEmpty) {
                      goTo(const LoadingNearbySearchScreen());
                    } else {}
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExploreSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Explore".translate(context), style: heading3Grey1(context)),
            ],
          ),
          BlocBuilder<GetVehicleDataCubit, GetVehicleDataState>(
            builder: (context, state) {
              List<ItemTypes> itemList = [];
              if (state is GetVehicleSuccess && state.itemTypes.isNotEmpty) {
                itemList = state.itemTypes;
                context
                    .read<SetVehicleCategoryCubit>()
                    .updateSetVehicleCategoryList(itemList);
              }
              bool isLoading = state is GetVehicleLoading;
              return _buildVehicleGrid(itemList, isLoading);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleGrid(List<ItemTypes> items, bool isLoading) {
    return items.isEmpty && isLoading == false
        ? Padding(
            padding: const EdgeInsets.only(top: 50),
            child: Center(
              child: InkWell(
                onTap: () {
                  context.read<GetVehicleDataCubit>().getAllCategories();
                  setState(() {});
                },
                child:
                    Text("Retry".translate(context), style: regular2(context)),
              ),
            ),
          )
        : GridView.builder(
            padding: const EdgeInsets.symmetric(vertical: 15),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: isLoading ? 4 : items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1,
              mainAxisExtent: 92,
            ),
            itemBuilder: (_, index) {
              if (isLoading) return ShimmerLoader();
              final item = items[index];

              return InkWell(
                onTap: () async {
                  context
                      .read<VehicleDataUpdateCubit>()
                      .updateVehicleTypeSelectedId(item.id);

                  context
                      .read<SelectedAddressCubit>()
                      .pickupAddressController
                      .text = _currentAddress;

                  context.read<GetSuggestionAddressCubit>().getSuggestions("");

                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          UserSearchLocation(currentAddress: _currentAddress),
                    ),
                  );

                  _loadRecentDropLocations();
                },
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.06),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.network(
                        item.image ?? "",
                        width: 45,
                        height: 45,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.image, size: 45),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.name ?? "",
                        style: heading3(context).copyWith(
                          color: blackColor,
                          fontSize: 11,
                          height: 1.1,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }
}

void getCurrency(BuildContext context) {
  context.read<GeneralCubit>().fetchGeneralSetting(context);
}

class DiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(size.width, 0);
    path.lineTo(size.width - 40, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
