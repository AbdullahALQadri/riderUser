import 'dart:async';

import 'package:dio/dio.dart';

import 'package:riden_user_app/Core/Error/app_exception.dart';
import 'package:riden_user_app/Core/Network/i_api_client.dart';
import 'package:riden_user_app/Core/Services/dio_client.dart';
import 'package:riden_user_app/Core/Session/session_manager.dart';
import 'package:riden_user_app/Core/Types/result.dart';
import 'package:riden_user_app/Core/Network/token_service.dart';

/// Central HTTP client that replaces the global `httpPost` / `httpGet`
/// functions. No [BuildContext] dependency — suitable for injection into
/// repositories and data sources.
class ApiClient implements IApiClient {
  final DioClient _dioClient;
  final SessionManager _session;
  final TokenService _tokenService;

  ApiClient(this._dioClient, this._session, this._tokenService);

  /// POST [path] with [data] body. Returns typed [Result].
  @override
  Future<Result<Map<String, dynamic>>> post(
    String path,
    Map<String, dynamic> data,
  ) async {
    try {
      await _ensureBearerToken();

      final response = await _dioClient.dio.post(path, data: data);
      return _handleResponse(response);
    } on DioException catch (e) {
      return Failure(_mapDioException(e));
    } on TimeoutException {
      return const Failure(
        NetworkException('Request timed out. Please try again.'),
      );
    } catch (e) {
      return Failure(UnknownException('Something went wrong.', e));
    }
  }

  /// GET [path] with [queryParams]. Returns typed [Result].
  @override
  Future<Result<Map<String, dynamic>>> get(
    String path,
    Map<String, dynamic> queryParams,
  ) async {
    try {
      await _ensureBearerToken();

      final response = await _dioClient.dio.get(
        path,
        queryParameters:
            queryParams.map((key, value) => MapEntry(key, value.toString())),
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      return Failure(_mapDioException(e));
    } on TimeoutException {
      return const Failure(
        NetworkException('Request timed out. Please try again.'),
      );
    } catch (e) {
      return Failure(UnknownException('Something went wrong.', e));
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Ensure a bearer token exists before the first request.
  Future<void> _ensureBearerToken() async {
    if (_session.bearerToken.isEmpty) {
      final token = await _tokenService.generateBearerToken();
      if (token != null) {
        _session.setBearerToken(token);
      }
    }
  }

  /// Map a successful Dio [Response] to a [Result].
  Result<Map<String, dynamic>> _handleResponse(Response response) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return Success(data);
    }
    return const Failure(
      ServerException('Unexpected response format.'),
    );
  }

  /// Map a [DioException] to the appropriate [AppException].
  AppException _mapDioException(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;

      if (statusCode == 419) {
        return const SessionExpiredException();
      }
      if (statusCode == 498) {
        return const TokenExpiredException();
      }

      String message = 'Something went wrong.';
      if (data is Map<String, dynamic>) {
        message =
            data['error']?.toString() ?? data['message']?.toString() ?? message;
      }
      return ServerException(
        message,
        statusCode: statusCode,
        data: data is Map<String, dynamic> ? data : null,
      );
    }

    // No response — network-level failure.
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException('Request timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const NetworkException(
          'No internet connection. Please check your network.',
        );
      default:
        return NetworkException(
          e.message ?? 'Something went wrong. Please try again.',
        );
    }
  }
}
