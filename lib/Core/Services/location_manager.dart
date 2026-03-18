import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Error types for location failures.
enum LocationError {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unknown,
}

/// Represents the current state of the location manager.
class LocationState {
  final Position? position;
  final bool hasFirstFix;
  final LocationError? error;
  final bool isLoading;

  const LocationState({
    this.position,
    this.hasFirstFix = false,
    this.error,
    this.isLoading = false,
  });

  LocationState copyWith({
    Position? position,
    bool? hasFirstFix,
    LocationError? error,
    bool? isLoading,
  }) {
    return LocationState(
      position: position ?? this.position,
      hasFirstFix: hasFirstFix ?? this.hasFirstFix,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Production-grade location manager using geolocator.
///
/// Flow:
/// 1) Check location service enabled
/// 2) Check/request permission
/// 3) Immediately emit lastKnownPosition if exists
/// 4) Start getPositionStream
/// 5) Wait for FIRST FIX
/// 6) If first fix not received within 12 seconds -> retry up to 3 times
/// 7) Provide clear error states
/// 8) Properly dispose streams & timers
/// 9) Works on problematic Android devices
class LocationManager {
  static final LocationManager _instance = LocationManager._internal();
  factory LocationManager() => _instance;
  LocationManager._internal();

  final StreamController<LocationState> _stateController =
      StreamController<LocationState>.broadcast();

  Stream<LocationState> get stateStream => _stateController.stream;
  LocationState _currentState = const LocationState();
  LocationState get currentState => _currentState;

  StreamSubscription<Position>? _positionSubscription;
  Timer? _firstFixTimer;
  int _retryCount = 0;
  static const int _maxRetries = 3;
  static const Duration _firstFixTimeout = Duration(seconds: 12);
  bool _isStarted = false;

  void _emit(LocationState state) {
    _currentState = state;
    if (!_stateController.isClosed) {
      _stateController.add(state);
    }
  }

  /// Start the location system. Call this once when the app/screen initializes.
  Future<void> start() async {
    if (_isStarted) return;
    _isStarted = true;
    _retryCount = 0;

    _emit(const LocationState(isLoading: true));

    // Step 1: Check location service
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _emit(const LocationState(error: LocationError.serviceDisabled));
      _isStarted = false;
      return;
    }

    // Step 2: Check/request permission
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _emit(const LocationState(error: LocationError.permissionDenied));
        _isStarted = false;
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      _emit(
          const LocationState(error: LocationError.permissionDeniedForever));
      _isStarted = false;
      return;
    }

    // Step 3: Emit last known position immediately
    try {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        _emit(LocationState(
          position: lastKnown,
          hasFirstFix: false,
          isLoading: true,
        ));
      }
    } catch (e) {
      debugPrint('LocationManager: getLastKnownPosition failed: $e');
    }

    // Step 4: Start position stream
    await _startStream();
  }

  Future<void> _startStream() async {
    await _positionSubscription?.cancel();
    _firstFixTimer?.cancel();

    bool gotFirstFix = false;

    // Step 5: Start stream
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen(
      (position) {
        if (!gotFirstFix) {
          gotFirstFix = true;
          _firstFixTimer?.cancel();
          _retryCount = 0;
        }
        _emit(LocationState(
          position: position,
          hasFirstFix: true,
          isLoading: false,
        ));
      },
      onError: (error) {
        debugPrint('LocationManager: stream error: $error');
        if (!gotFirstFix) {
          _handleFirstFixFailure();
        }
      },
    );

    // Step 6: First fix timeout with retry
    _firstFixTimer = Timer(_firstFixTimeout, () {
      if (!gotFirstFix) {
        _handleFirstFixFailure();
      }
    });
  }

  void _handleFirstFixFailure() {
    _retryCount++;
    debugPrint(
        'LocationManager: first fix timeout (attempt $_retryCount/$_maxRetries)');

    if (_retryCount < _maxRetries) {
      // Retry
      _startStream();
    } else {
      // All retries exhausted — try getCurrentPosition as last resort
      _fallbackGetCurrentPosition();
    }
  }

  Future<void> _fallbackGetCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _emit(LocationState(
        position: position,
        hasFirstFix: true,
        isLoading: false,
      ));
      // Restart stream for continuous updates
      _retryCount = 0;
      _startStream();
    } catch (e) {
      debugPrint('LocationManager: fallback getCurrentPosition failed: $e');
      _emit(LocationState(
        position: _currentState.position,
        hasFirstFix: false,
        isLoading: false,
        error: LocationError.timeout,
      ));
      _isStarted = false;
    }
  }

  /// Force a single position fetch (for locate-me button).
  Future<Position?> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (e) {
      debugPrint('LocationManager: getCurrentPosition failed: $e');
      return null;
    }
  }

  /// Restart the location system (e.g., after enabling GPS).
  Future<void> restart() async {
    _isStarted = false;
    await dispose();
    await start();
  }

  /// Dispose all streams and timers.
  Future<void> dispose() async {
    _firstFixTimer?.cancel();
    _firstFixTimer = null;
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    _isStarted = false;
  }
}
