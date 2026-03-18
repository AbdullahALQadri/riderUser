import 'dart:math';

/// Configuration for the partial mocking system.
///
/// Enable mock mode after login to test the app offline while keeping
/// authentication connected to the real API.
///
/// ## Quick Start - Enable Full Mock Mode:
/// ```dart
/// // In main.dart or after login:
/// MockConfig.instance.enableFullMockMode();
/// ```
///
/// ## Features:
/// - Mock all API endpoints (except auth)
/// - Mock Firebase data sources (drivers, bookings, map)
/// - Simulate network delays
/// - Inject errors for testing error handling
class MockConfig {
  MockConfig._();
  static final MockConfig _instance = MockConfig._();
  static MockConfig get instance => _instance;

  // -------------------------------------------------------------------------
  // Mock Mode Flags
  // -------------------------------------------------------------------------

  /// Whether API mock mode is enabled. When true, all non-auth API calls
  /// return fake data instead of hitting the real server.
  bool _mockEnabled = false;
  bool get isMockEnabled => _mockEnabled;

  /// Whether Firebase mock mode is enabled. When true, Firebase data sources
  /// return fake data instead of connecting to Firebase.
  bool _firebaseMockEnabled = false;
  bool get isFirebaseMockEnabled => _firebaseMockEnabled;

  /// Enable API mock mode (call after successful login).
  void enableMock() => _mockEnabled = true;

  /// Disable API mock mode (returns to real API calls).
  void disableMock() => _mockEnabled = false;

  /// Enable Firebase mock mode.
  void enableFirebaseMock() => _firebaseMockEnabled = true;

  /// Disable Firebase mock mode.
  void disableFirebaseMock() => _firebaseMockEnabled = false;

  /// Enable full mock mode (both API and Firebase).
  /// Call this to test the app completely offline.
  void enableFullMockMode() {
    _mockEnabled = true;
    _firebaseMockEnabled = true;
  }

  /// Disable full mock mode.
  void disableFullMockMode() {
    _mockEnabled = false;
    _firebaseMockEnabled = false;
  }

  /// Toggle mock mode on/off.
  void toggleMockMode() {
    if (_mockEnabled && _firebaseMockEnabled) {
      disableFullMockMode();
    } else {
      enableFullMockMode();
    }
  }

  /// Simulated network delay range in milliseconds.
  int _minDelayMs = 300;
  int _maxDelayMs = 1500;

  void setDelayRange({required int minMs, required int maxMs}) {
    _minDelayMs = minMs;
    _maxDelayMs = maxMs;
  }

  /// Get a random delay duration within the configured range.
  Duration getRandomDelay() {
    final delay = _minDelayMs + Random().nextInt(_maxDelayMs - _minDelayMs);
    return Duration(milliseconds: delay);
  }

  /// Error simulation configuration.
  /// Set to non-null to force a specific error on next request.
  MockError? _forcedError;
  MockError? get forcedError => _forcedError;

  /// Force a specific error on the next mock request.
  /// The error is cleared after being triggered once.
  void forceError(MockError error) => _forcedError = error;

  /// Force errors randomly with a given probability (0.0 to 1.0).
  double _errorProbability = 0.0;
  double get errorProbability => _errorProbability;

  void setErrorProbability(double probability) {
    _errorProbability = probability.clamp(0.0, 1.0);
  }

  /// Clear any forced error.
  void clearForcedError() => _forcedError = null;

  /// Check if a random error should be triggered based on probability.
  bool shouldTriggerRandomError() {
    if (_errorProbability <= 0) return false;
    return Random().nextDouble() < _errorProbability;
  }

  /// Consume the forced error (returns it and clears it).
  MockError? consumeForcedError() {
    final error = _forcedError;
    _forcedError = null;
    return error;
  }

  /// Reset all mock configuration to defaults.
  void reset() {
    _mockEnabled = false;
    _firebaseMockEnabled = false;
    _minDelayMs = 300;
    _maxDelayMs = 1500;
    _forcedError = null;
    _errorProbability = 0.0;
  }

  /// Get a summary of the current mock configuration.
  Map<String, dynamic> get status => {
        'apiMockEnabled': _mockEnabled,
        'firebaseMockEnabled': _firebaseMockEnabled,
        'delayRange': '$_minDelayMs-$_maxDelayMs ms',
        'errorProbability': _errorProbability,
        'forcedError': _forcedError?.name,
      };

  @override
  String toString() =>
      'MockConfig(api: $_mockEnabled, firebase: $_firebaseMockEnabled)';
}

/// Types of mock errors that can be simulated.
enum MockError {
  /// HTTP 401 Unauthorized
  unauthorized(401, 'Unauthorized access. Please login again.'),

  /// HTTP 404 Not Found
  notFound(404, 'Resource not found.'),

  /// HTTP 500 Internal Server Error
  serverError(500, 'Internal server error. Please try again later.'),

  /// HTTP 503 Service Unavailable
  serviceUnavailable(503, 'Service temporarily unavailable.'),

  /// Network timeout
  timeout(null, 'Request timed out. Please try again.'),

  /// No internet connection
  noConnection(null, 'No internet connection. Please check your network.');

  final int? statusCode;
  final String message;

  const MockError(this.statusCode, this.message);
}
