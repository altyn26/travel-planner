import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:travel_planner/main.dart';
import 'package:travel_planner/features/auth/auth_notifier.dart';
import 'package:travel_planner/features/auth/fake_auth_repository.dart';
import 'package:travel_planner/features/catalogue/country_notifier.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';
import 'package:travel_planner/features/trips/trip_notifier.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_planner/features/settings/settings_notifier.dart';

void main() {
  testWidgets('login opens country catalogue', (tester) async {
    SharedPreferences.setMockInitialValues({});

    final prefs = await SharedPreferences.getInstance();
    final authNotifier = AuthNotifier(FakeAuthRepository());

    final countryNotifier = CountryNotifier(FakeCountryRepository());

    await authNotifier.initialize();
    await countryNotifier.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsNotifier(prefs)),
          ChangeNotifierProvider(create: (_) => authNotifier),
          ChangeNotifierProvider(create: (_) => countryNotifier),
          ChangeNotifierProvider(
            create: (_) => TripNotifier(FakeTripRepository()),
          ),
        ],
        child: const MyApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Explore Countries'), findsNothing);

    await authNotifier.login('emilys', 'emilyspass');

    await tester.pumpAndSettle();

    expect(find.text('Explore Countries'), findsOneWidget);
    expect(find.text('Kazakhstan'), findsOneWidget);

    await authNotifier.logout();

    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
  });
}
