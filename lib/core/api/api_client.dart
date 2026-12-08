import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    required this.secureStore,
    this.sendToken = false,
    this.timeout = defaultTimeout,
  });

  /// For main.dart: the http.Client is created here,
  /// so main.dart does not import package:http (R10).
  factory ApiClient.create({
    required String host,
    required SecureStore secureStore,
    bool sendToken = false,
  }) {
    return ApiClient(
      http.Client(),
      host: host,
      secureStore: secureStore,
      sendToken: sendToken,
    );
  }

  /// The timeout is changed in one place.
  static const defaultTimeout = Duration(seconds: 10);

  final http.Client _client;
  final String host;
  final SecureStore secureStore;

  /// true — add the user token (Authorization: Bearer).
  /// Only the auth API (dummyjson) needs it.
  final bool sendToken;
  final Duration timeout;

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
    final request = http.Request(method, Uri.https(host, path, query));
    request.headers['Accept'] = 'application/json';

    if (sendToken) {
      final token = await secureStore.readToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }

    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    final stopwatch = Stopwatch()..start();

    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);

      if (kDebugMode) {
        // method, path, status, time — the token is never logged
        log(
          '$method $path ${response.statusCode} '
          '${stopwatch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }

      _check(response.statusCode);
      return _decode(response);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(int statusCode) {
    if (statusCode == 401) {
      // 401 means "session expired" only if we sent a token.
      // Otherwise it is a configuration error, e.g. a wrong countries API key.
      if (sendToken) throw const UnauthorizedException();
      throw const BadResponseException('API key rejected (401)');
    }
    if (statusCode == 404) throw const NotFoundException();
    if (statusCode >= 500) throw ServerException(statusCode);
    if (statusCode >= 400) throw ClientException(statusCode);
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null; // e.g. 204 No Content
    try {
      // utf8: Cyrillic and Kazakh letters are decoded correctly
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const BadResponseException('Invalid JSON');
    }
  }
}
