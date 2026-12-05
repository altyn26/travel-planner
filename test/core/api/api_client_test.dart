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

  ApiClient createClient(MockClient mockClient) {
    return ApiClient(
      mockClient,
      host: 'example.com',
      secureStore: const SecureStore(),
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

  test('401 throws UnauthorizedException', () async {
    final client = createClient(
      MockClient((request) async {
        return http.Response('Unauthorized', 401);
      }),
    );

    await expectLater(
      client.get('/countries'),
      throwsA(isA<UnauthorizedException>()),
    );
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
