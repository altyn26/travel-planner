import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:travel_planner/main.dart';
import 'package:travel_planner/features/catalogue/country_notifier.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';
import 'package:travel_planner/features/trips/trip_notifier.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';

void main() {
  testWidgets('displays countries from fake repository', (tester) async {
    final countryNotifier = CountryNotifier(FakeCountryRepository());

    await countryNotifier.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => countryNotifier),
          ChangeNotifierProvider(
            create: (_) => TripNotifier(FakeTripRepository()),
          ),
        ],
        child: const MyApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Explore Countries'), findsOneWidget);
    expect(find.text('Kazakhstan'), findsOneWidget);
    expect(find.text('Japan'), findsOneWidget);
    expect(find.byType(ListTile), findsWidgets);

    await tester.tap(find.text('My Trips'));
    await tester.pumpAndSettle();

    expect(find.text('No trips yet'), findsOneWidget);
  });
}
