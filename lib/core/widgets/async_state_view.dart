import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../api/error_message.dart';

/// The four states of every list: loading, error, empty, data.
class AsyncStateView extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.isLoading,
    required this.error,
    required this.isEmpty,
    required this.onRetry,
    required this.child,
    this.onSignIn,
    this.emptyMessage = 'No data found',
    this.onEmptyAction,
    this.emptyActionLabel = 'Try again',
  });

  final bool isLoading;
  final ApiException? error;
  final bool isEmpty;
  final VoidCallback onRetry;
  final Widget child;

  /// Called when the error is 401: the user goes back to the login screen.
  final VoidCallback? onSignIn;

  final String emptyMessage;
  final VoidCallback? onEmptyAction;
  final String emptyActionLabel;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final currentError = error;
    if (currentError != null) {
      return _buildError(currentError);
    }

    if (isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 48),
            const SizedBox(height: 12),
            Text(emptyMessage),
            TextButton(
              onPressed: onEmptyAction ?? onRetry,
              child: Text(emptyActionLabel),
            ),
          ],
        ),
      );
    }

    return child;
  }

  Widget _buildError(ApiException error) {
    final signIn = onSignIn;
    final needsSignIn = error is UnauthorizedException && signIn != null;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              error is NoConnectionException
                  ? Icons.wifi_off
                  : Icons.error_outline,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(errorMessage(error), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: needsSignIn ? signIn : onRetry,
              child: Text(needsSignIn ? 'Sign in' : 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
