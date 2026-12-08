import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {required this.host, required this.secureStore});

  final http.Client _client;
  final String host;
  final SecureStore secureStore;

  static const _timeout = Duration(seconds: 10);

  Future<dynamic> get(String path, {Map<String, String>? query}) {
    return _send('GET', path, query: query);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) {
    return _send('POST', path, body: body);
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) {
    return _send('PUT', path, body: body);
  }

  Future<void> delete(String path) async {
    await _send('DELETE', path);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.https(host, path, query);
    final token = await secureStore.readToken();

    final request = http.Request(method, uri);

    request.headers['Accept'] = 'application/json';

    if (host == 'dummyjson.com' &&
        path != '/auth/login' &&
        token != null &&
        token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final stopwatch = Stopwatch()..start();

    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);

      if (kDebugMode) {
        log(
          '$method $path ${response.statusCode} '
          '${stopwatch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }

      _check(response.statusCode, method);

      return _decode(response);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      stopwatch.stop();
    }
  }

  void _check(int statusCode, String method) {
    if (statusCode == 401) {
      if (host == 'api.restcountries.com') {
        throw const BadResponseException(
          'Countries API authorization failed. '
          'Check the API configuration.',
        );
      }

      throw const UnauthorizedException();
    }

    if (statusCode == 404) {
      throw const NotFoundException();
    }

    if (statusCode >= 500) {
      throw ServerException(statusCode);
    }

    if (statusCode >= 400) {
      throw ClientException(statusCode);
    }

    final success = switch (method) {
      'POST' => statusCode == 200 || statusCode == 201,
      'DELETE' => statusCode == 200 || statusCode == 204,
      _ => statusCode >= 200 && statusCode < 300,
    };

    if (!success) {
      throw BadResponseException('Unexpected status: $statusCode');
    }
  }

  dynamic _decode(http.Response response) {
    if (response.body.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const BadResponseException('Invalid JSON');
    }
  }
}
