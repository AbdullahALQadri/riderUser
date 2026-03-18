import 'dart:async';
import 'dart:convert';

// Uses http package directly to bypass Dio interceptors and avoid
// circular token-refresh loops.
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import 'package:riden_user_app/Config/Constants/app_config.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';

/// Consolidated service for generating and refreshing bearer tokens.
///
/// Replaces the duplicate token generation logic that previously existed
/// in both `http.dart` (`generateToken()`) and
/// `token_refresh_interceptor.dart` (`_regenerateToken()`).
///
/// Uses the `http` package directly (not Dio) because Dio interceptors
/// call this service, and using Dio would create a circular dependency.
class TokenService {
  final StorageService _storage;

  /// The user's auth token, read from [SessionManager] at call time.
  /// We accept a callback instead of the full SessionManager to avoid
  /// circular imports.
  final String Function() _getUserToken;

  TokenService({
    required StorageService storage,
    required String Function() getUserToken,
  })  : _storage = storage,
        _getUserToken = getUserToken;

  // Prevent concurrent token generation requests.
  Future<String?>? _inflightRequest;

  /// Generate (or refresh) the bearer token. Returns `null` on failure.
  ///
  /// Concurrent calls are coalesced — only one HTTP request is made
  /// and all callers receive the same result.
  Future<String?> generateBearerToken() async {
    if (_inflightRequest != null) {
      return _inflightRequest;
    }

    final completer = Completer<String?>();
    _inflightRequest = completer.future;

    try {
      const String url = '${Config.baseUrlForBearer}${Config.generateToken}';

      final response = await http.post(
        Uri.parse(url),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'secret': Config.secretKey,
          'user_token': _getUserToken(),
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        final newToken = data['data']['token'].toString();
        await _storage.putString('bearerToken', newToken);
        completer.complete(newToken);
      } else {
        if (kDebugMode) {
          debugPrint(
              'TokenService: generation failed — ${response.statusCode}');
        }
        completer.complete(null);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('TokenService: generation error — $e');
      }
      completer.complete(null);
    } finally {
      _inflightRequest = null;
    }

    return completer.future;
  }
}
