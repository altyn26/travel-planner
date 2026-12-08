import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/auth/auth_notifier.dart';
import 'package:travel_planner/features/auth/fake_auth_repository.dart';
import 'package:travel_planner/features/catalogue/countries_screen.dart';
import 'package:travel_planner/features/catalogue/country_notifier.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';

void main() {
  testWidgets('offline without cache shows error, Retry loads countries', (
    tester,
  ) async {
    final repository = FakeCountryRepository(
      failure: const NoConnectionException(),
    );
    final countries = CountryNotifier(repository); // no cache
    await countries.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthNotifier(FakeAuthRepository()),
          ),
          ChangeNotifierProvider.value(value: countries),
        ],
        child: const MaterialApp(home: CountriesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('No internet'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);

    repository.failure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Kazakhstan'), findsOneWidget);
  });
}
