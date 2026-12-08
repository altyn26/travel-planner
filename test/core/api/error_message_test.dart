import 'package:flutter_test/flutter_test.dart';

import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/api/error_message.dart';

void main() {
  test('every error type has its own message', () {
    const errors = <ApiException>[
      NoConnectionException(),
      UnauthorizedException(),
      NotFoundException(),
      ClientException(422),
      ServerException(503),
      BadResponseException('Trip: invalid field budget'),
    ];

    final messages = errors.map(errorMessage).toSet();

    expect(messages.length, errors.length);
  });

  test('server error shows its status code', () {
    expect(errorMessage(const ServerException(503)), contains('503'));
  });

  test('bad response hides technical details from the user', () {
    final message = errorMessage(
      const BadResponseException('Trip: invalid field budget'),
    );

    expect(message, isNot(contains('budget')));
  });

  test('errorMessageOr uses fallback when there is no error', () {
    expect(errorMessageOr(null, 'Could not save trip'), 'Could not save trip');
  });
}
