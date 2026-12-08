import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/storage/secure_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  ApiClient createClient(
    MockClient mockClient, {
    bool sendToken = false,
    Duration timeout = ApiClient.defaultTimeout,
  }) {
    return ApiClient(
      mockClient,
      host: 'example.com',
      secureStore: const SecureStore(),
      sendToken: sendToken,
      timeout: timeout,
    );
  }

  test('GET returns decoded JSON', () async {
    final client = createClient(
      MockClient((request) async {
        return http.Response('{"name":"Kazakhstan"}', 200);
      }),
    );

    final result = await client.get('/countries');

    expect(result['name'], 'Kazakhstan');
  });

  test('empty body returns null', () async {
    final client = createClient(
      MockClient((request) async => http.Response('', 200)),
    );

    final result = await client.get('/trips/1');

    expect(result, isNull);
  });

  test('404 throws NotFoundException', () async {
    final client = createClient(
      MockClient((request) async {
        return http.Response('Not found', 404);
      }),
    );

    await expectLater(
      client.get('/countries'),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('500 throws ServerException', () async {
    final client = createClient(
      MockClient((request) async {
        return http.Response('Server error', 500);
      }),
    );

    await expectLater(
      client.get('/countries'),
      throwsA(isA<ServerException>()),
    );
  });

  test('SocketException throws NoConnectionException', () async {
    final client = createClient(
      MockClient((request) async {
        throw const SocketException('No internet');
      }),
    );

    await expectLater(
      client.get('/countries'),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('server that never answers throws NoConnectionException', () async {
    final client = createClient(
      // this Future never completes, so the timeout fires
      MockClient((request) => Completer<http.Response>().future),
      timeout: const Duration(milliseconds: 50),
    );

    await expectLater(
      client.get('/countries'),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('401 with token throws UnauthorizedException', () async {
    final client = createClient(
      MockClient((request) async => http.Response('Unauthorized', 401)),
      sendToken: true,
    );

    await expectLater(
      client.get('/auth/me'),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('401 without token throws BadResponseException', () async {
    final client = createClient(
      MockClient((request) async => http.Response('Unauthorized', 401)),
    );

    await expectLater(
      client.get('/countries'),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('sends Bearer token when sendToken is true', () async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'abc123'});
    String? header;

    final client = createClient(
      MockClient((request) async {
        header = request.headers['Authorization'];
        return http.Response('{}', 200);
      }),
      sendToken: true,
    );

    await client.get('/auth/me');

    expect(header, 'Bearer abc123');
  });

  test('does not send token when sendToken is false', () async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'abc123'});
    String? header;

    final client = createClient(
      MockClient((request) async {
        header = request.headers['Authorization'];
        return http.Response('{}', 200);
      }),
    );

    await client.get('/countries');

    expect(header, isNull);
  });

  test('Invalid JSON throws BadResponseException', () async {
    final client = createClient(
      MockClient((request) async {
        return http.Response('Invalid JSON', 200);
      }),
    );

    await expectLater(
      client.get('/countries'),
      throwsA(isA<BadResponseException>()),
    );
  });
}
