/// SHA-1 fingerprints of the TLS certificates we trust.
///
/// To obtain a fingerprint, run:
/// ```
/// openssl s_client -connect rideon.unibooker.app:443 -servername rideon.unibooker.app \
///   </dev/null 2>/dev/null | openssl x509 -fingerprint -sha1 -noout
/// ```
///
/// Update this list whenever certificates are rotated.
class PinnedCertificates {
  PinnedCertificates._();

  /// Set of trusted SHA-1 certificate fingerprints for the API host.
  ///
  /// Add multiple fingerprints during certificate rotation to avoid
  /// locking out users on the old cert before the rollover completes.
  /// **BEFORE RELEASE**: Replace the placeholder below with actual fingerprints.
  ///
  /// How to obtain the SHA-1 fingerprint:
  /// 1. Run in terminal:
  ///    ```
  ///    openssl s_client -connect rideon.unibooker.app:443 \
  ///      -servername rideon.unibooker.app </dev/null 2>/dev/null \
  ///      | openssl x509 -fingerprint -sha1 -noout
  ///    ```
  /// 2. Copy the output (e.g. `SHA1 Fingerprint=AA:BB:CC:...`) and add it below.
  /// 3. During certificate rotation, keep both old and new fingerprints
  ///    to avoid locking out users before the rollover completes.
  static const List<String> sha1Fingerprints = [
    // TODO(security): Add SHA-1 fingerprint(s) for rideon.unibooker.app before release.
    // 'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD',
  ];

  /// The expected host name for certificate validation.
  static const String expectedHost = 'rideon.unibooker.app';
}
