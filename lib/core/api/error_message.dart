import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'api_exception.dart';

/// One user-facing message per error type (F10).
/// There is no `default` branch: if a new ApiException subclass is added,
/// this switch stops compiling until the new case is handled here.
String errorMessage(ApiException error) {
  return switch (error) {
    NoConnectionException() =>
      'No internet connection. Check your network and tap Retry.',
    UnauthorizedException() =>
      'Your session has expired. Please sign in again.',
    NotFoundException() =>
      'This item no longer exists. Go back and refresh the list.',
    ClientException(:final statusCode) =>
      'The request was rejected ($statusCode).',
    ServerException(:final statusCode) =>
      'Server error ($statusCode). Please try again later.',
    BadResponseException() => _logAndHide(error),
  };
}

/// The same, but with a fallback text when there is no error object.
String errorMessageOr(ApiException? error, String fallback) {
  return error == null ? fallback : errorMessage(error);
}

/// Technical details (which field failed) go to the log, not to the user.
String _logAndHide(BadResponseException error) {
  if (kDebugMode) {
    log(error.message, name: 'api');
  }
  return 'Something went wrong. Please try again.';
}
