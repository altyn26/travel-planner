import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/auth/auth_notifier.dart';
import 'package:travel_planner/features/auth/fake_auth_repository.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trip_notifier.dart';
import 'package:travel_planner/features/trips/trips_screen.dart';

void main() {
  late FakeTripRepository repository;
  late TripNotifier trips;
  late AuthNotifier auth;

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: trips),
        ],
        child: const MaterialApp(home: TripsScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() async {
    repository = FakeTripRepository();
    trips = TripNotifier(repository);
    auth = AuthNotifier(FakeAuthRepository());
    await auth.login('emilys', 'emilyspass');
  });

  testWidgets('503 shows the status and Retry reloads the list', (
    tester,
  ) async {
    repository.failure = const ServerException(503);
    await trips.load();
    await pumpScreen(tester);

    expect(find.textContaining('503'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repository.failure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.textContaining('503'), findsNothing);
    expect(find.text('No trips yet'), findsOneWidget);
  });

  testWidgets('401 shows Sign in and signs the user out', (tester) async {
    repository.failure = const UnauthorizedException();
    await trips.load();
    await pumpScreen(tester);

    expect(auth.isLoggedIn, isTrue);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(auth.isLoggedIn, isFalse);
  });
}
