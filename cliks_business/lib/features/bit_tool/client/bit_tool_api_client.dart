import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/token_service.dart';

class BitToolApiConfig {
  static const String bnxBaseUrl = 'https://api.bnxmail.com/api';
  static const String bitToolBaseUrl = 'https://api.bit-tool.com/api';
  static const String openMeteoBaseUrl = 'https://api.open-meteo.com/v1';
  static const String geocodingBaseUrl = 'https://api.bigdatacloud.net/data';
  static const String frankfurterBaseUrl = 'https://api.frankfurter.dev/v2';
  static const Duration timeout = Duration(seconds: 15);
}

class BitToolApiException implements Exception {
  final int? statusCode;
  final String message;

  const BitToolApiException(this.message, {this.statusCode});

  @override
  String toString() => statusCode != null
      ? 'BitToolApiException($statusCode): $message'
      : message;
}

class BitToolUnauthorizedException extends BitToolApiException {
  const BitToolUnauthorizedException(super.message) : super(statusCode: 401);
}

class BitToolForbiddenException extends BitToolApiException {
  const BitToolForbiddenException(super.message) : super(statusCode: 403);
}

class BitToolNotFoundException extends BitToolApiException {
  const BitToolNotFoundException(super.message) : super(statusCode: 404);
}

class BitToolValidationException extends BitToolApiException {
  const BitToolValidationException(super.message, {super.statusCode = 400});
}

class BitToolServerException extends BitToolApiException {
  const BitToolServerException(super.message, {super.statusCode = 500});
}

typedef AccessTokenReader = Future<String?> Function();

class BitToolApiClient {
  final http.Client _httpClient;
  final AccessTokenReader _tokenReader;

  BitToolApiClient({http.Client? httpClient, AccessTokenReader? tokenReader})
    : _httpClient = httpClient ?? http.Client(),
      _tokenReader = tokenReader ?? TokenService.getAccessToken;

  Future<Map<String, String>> _buildHeaders({bool includeAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (includeAuth) {
      final token = (await _tokenReader())?.trim();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<dynamic> get(String url, {bool includeAuth = true}) async {
    final headers = await _buildHeaders(includeAuth: includeAuth);
    final res = await _httpClient
        .get(Uri.parse(url), headers: headers)
        .timeout(BitToolApiConfig.timeout);
    return _handleResponse(res);
  }

  Future<dynamic> post(
    String url, {
    Object? body,
    bool includeAuth = true,
  }) async {
    final headers = await _buildHeaders(includeAuth: includeAuth);
    final res = await _httpClient
        .post(
          Uri.parse(url),
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(BitToolApiConfig.timeout);
    return _handleResponse(res);
  }

  Future<dynamic> put(
    String url, {
    Object? body,
    bool includeAuth = true,
  }) async {
    final headers = await _buildHeaders(includeAuth: includeAuth);
    final res = await _httpClient
        .put(
          Uri.parse(url),
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(BitToolApiConfig.timeout);
    return _handleResponse(res);
  }

  Future<dynamic> delete(String url, {bool includeAuth = true}) async {
    final headers = await _buildHeaders(includeAuth: includeAuth);
    final res = await _httpClient
        .delete(Uri.parse(url), headers: headers)
        .timeout(BitToolApiConfig.timeout);
    return _handleResponse(res);
  }

  dynamic _handleResponse(http.Response res) {
    final code = res.statusCode;
    final trimmed = res.body.trim();

    if (code >= 200 && code < 300) {
      if (code == 204 || trimmed.isEmpty) {
        return <String, dynamic>{'success': true, 'statusCode': 204};
      }
      return jsonDecode(trimmed);
    }

    String errMsg = 'Request failed with status $code';
    if (trimmed.isNotEmpty) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic>) {
          final m = decoded['message'] ?? decoded['error'] ?? decoded['msg'];
          final details = decoded['errors'] ?? decoded['details'];
          if (m != null && m.toString().trim().isNotEmpty) {
            errMsg = m.toString().trim();
          }
          if (details != null) {
            errMsg = '$errMsg ($details)';
          }
        }
      } catch (_) {
        errMsg = trimmed;
      }
    }

    if (code == 401) {
      throw BitToolUnauthorizedException(errMsg);
    }
    if (code == 403) {
      throw BitToolForbiddenException(errMsg);
    }
    if (code == 404) {
      throw BitToolNotFoundException(errMsg);
    }
    if (code == 400 || code == 422) {
      throw BitToolValidationException(errMsg, statusCode: code);
    }
    if (code >= 500) {
      throw BitToolServerException(errMsg, statusCode: code);
    }
    throw BitToolApiException(errMsg, statusCode: code);
  }
}
