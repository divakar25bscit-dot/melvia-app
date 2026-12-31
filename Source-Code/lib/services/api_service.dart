import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

typedef ApiJsonDecoder<T> = T Function(Object? json);

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.responseBody,
    this.cause,
  });

  final String message;
  final int? statusCode;
  final String? responseBody;
  final Object? cause;

  @override
  String toString() => statusCode == null
      ? 'ApiException: $message'
      : 'ApiException ($statusCode): $message';
}

class ApiService extends ChangeNotifier {
  ApiService({
    required Uri baseUri,
    http.Client? client,
    this.timeout = const Duration(seconds: 30),
    Map<String, String> defaultHeaders = const {},
  }) : _baseUri = _withTrailingSlash(baseUri),
       _client = client ?? http.Client(),
       _ownsClient = client == null,
       _defaultHeaders = Map.unmodifiable(defaultHeaders);

  final Uri _baseUri;
  final http.Client _client;
  final bool _ownsClient;
  final Map<String, String> _defaultHeaders;

  final Duration timeout;
  int _activeRequests = 0;
  ApiException? _lastError;

  bool get isLoading => _activeRequests > 0;
  int get activeRequests => _activeRequests;
  ApiException? get lastError => _lastError;

  Future<T?> get<T>(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiJsonDecoder<T>? decode,
  }) {
    return _request<T>(
      'GET',
      path,
      queryParameters: queryParameters,
      headers: headers,
      decode: decode,
    );
  }

  Future<T?> post<T>(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiJsonDecoder<T>? decode,
  }) {
    return _request<T>(
      'POST',
      path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      decode: decode,
    );
  }

  Future<T?> put<T>(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiJsonDecoder<T>? decode,
  }) {
    return _request<T>(
      'PUT',
      path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      decode: decode,
    );
  }

  Future<T?> delete<T>(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiJsonDecoder<T>? decode,
  }) {
    return _request<T>(
      'DELETE',
      path,
      queryParameters: queryParameters,
      headers: headers,
      decode: decode,
    );
  }

  void clearError() {
    if (_lastError == null) return;
    _lastError = null;
    notifyListeners();
  }

  Future<T?> _request<T>(
    String method,
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    ApiJsonDecoder<T>? decode,
  }) async {
    _activeRequests++;
    _lastError = null;
    notifyListeners();

    try {
      final request = http.Request(method, _resolveUri(path, queryParameters));
      request.headers.addAll(_defaultHeaders);
      request.headers['accept'] ??= 'application/json';
      if (headers != null) request.headers.addAll(headers);
      if (body != null) {
        request.headers['content-type'] ??= 'application/json; charset=utf-8';
        request.body = jsonEncode(body);
      }

      final streamed = await _client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed)
          .timeout(timeout);
      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
      Object? json;
      if (response.body.trim().isNotEmpty) {
        try {
          json = jsonDecode(response.body);
        } on FormatException catch (error) {
          if (isSuccess) {
            throw ApiException(
              message: 'The server returned invalid JSON.',
              statusCode: response.statusCode,
              responseBody: response.body,
              cause: error,
            );
          }
        }
      }

      if (!isSuccess) {
        throw ApiException(
          message: _errorMessage(json, response.body, response.statusCode),
          statusCode: response.statusCode,
          responseBody: response.body,
        );
      }
      if (response.body.trim().isEmpty) return null;
      return decode == null ? json as T? : decode(json);
    } on ApiException catch (error) {
      _lastError = error;
      rethrow;
    } on TimeoutException catch (error) {
      final apiError = ApiException(
        message: 'The request timed out.',
        cause: error,
      );
      _lastError = apiError;
      throw apiError;
    } on http.ClientException catch (error) {
      final apiError = ApiException(
        message: 'Unable to reach the server.',
        cause: error,
      );
      _lastError = apiError;
      throw apiError;
    } on FormatException catch (error) {
      final apiError = ApiException(
        message: 'The server returned invalid JSON.',
        cause: error,
      );
      _lastError = apiError;
      throw apiError;
    } finally {
      _activeRequests--;
      notifyListeners();
    }
  }

  Uri _resolveUri(String endpoint, Map<String, String>? queryParameters) {
    final normalizedEndpoint = endpoint.startsWith('/')
        ? endpoint.substring(1)
        : endpoint;
    final uri = _baseUri.resolve(normalizedEndpoint);
    if (queryParameters == null || queryParameters.isEmpty) return uri;
    return uri.replace(queryParameters: queryParameters);
  }

  String _errorMessage(Object? json, String body, int statusCode) {
    if (json is Map<String, dynamic>) {
      for (final key in ['message', 'error', 'detail']) {
        final value = json[key];
        if (value is String && value.trim().isNotEmpty) return value;
      }
    }
    final plainText = body.trim();
    if (plainText.isNotEmpty && json == null) return plainText;
    return 'Request failed with status $statusCode.';
  }

  static Uri _withTrailingSlash(Uri uri) {
    if (uri.path.endsWith('/')) return uri;
    return uri.replace(path: '${uri.path}/');
  }

  @override
  void dispose() {
    if (_ownsClient) _client.close();
    super.dispose();
  }
}
