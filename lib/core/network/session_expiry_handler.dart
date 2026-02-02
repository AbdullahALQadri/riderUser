/// Abstraction that decouples the network layer from UI navigation.
///
/// The [SessionExpiryInterceptor] calls [onSessionExpired] when a 419
/// response is received. The concrete implementation (registered in
/// `main.dart`) handles showing a toast and navigating to the login screen.
abstract class SessionExpiryHandler {
  /// Called when the server responds with HTTP 419 (session expired).
  void onSessionExpired();
}
