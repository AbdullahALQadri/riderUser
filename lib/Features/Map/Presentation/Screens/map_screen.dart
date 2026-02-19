import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/map_cubit.dart';
import 'package:riden_user_app/Features/Map/Presentation/Cubit/map_state.dart';

import 'map_result.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MapCubit(),
      child: const _MapView(),
    );
  }
}

class _MapView extends StatefulWidget {
  const _MapView();

  @override
  State<_MapView> createState() => _MapViewState();
}

class _MapViewState extends State<_MapView> {
  final MapController _controller = MapController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MapCubit>().init(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اختيار الموقع')),
      body: BlocConsumer<MapCubit, MapState>(
        listenWhen: (prev, curr) => prev.center != curr.center,
        listener: (context, state) {
          _controller.move(state.center, 15);
        },
        builder: (context, state) {
          return Stack(
            children: [
              FlutterMap(
                mapController: _controller,
                options: MapOptions(
                  initialCenter: state.center,
                  initialZoom: 15,
                  onTap: (tapPosition, latlng) {
                    context.read<MapCubit>().selectPoint(latlng);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    userAgentPackageName: 'com.ridenapp.user',
                  ),
                  if (state.selectedPoint != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: state.selectedPoint!,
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
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (state.status == MapStatus.loading)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: CircularProgressIndicator(),
                        ),
                      Text(
                        state.selectedAddress ??
                            'اضغطي على الخريطة لاختيار موقع',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: state.selectedPoint == null
                              ? null
                              : () {
                                  Navigator.pop(
                                    context,
                                    MapPickResult(
                                      point: state.selectedPoint!,
                                      address: state.selectedAddress,
                                    ),
                                  );
                                },
                          child: const Text('تأكيد الموقع'),
                        ),
                      ),
                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          state.errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        )
                      ],
                    ],
                  ),
                ),
              ),
              // ✅ Attribution
              Positioned(
                bottom: 150,
                left: 8,
                right: 8,
                child: IgnorePointer(
                  child: Directionality(
                    textDirection: TextDirection
                        .ltr, // مهم حتى بالعربي يبقى من اليسار لليمين
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "© Rayden  |  © OpenStreetMap",
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black.withOpacity(0.65),
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
