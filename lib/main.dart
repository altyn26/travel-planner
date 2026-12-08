import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';

import 'features/catalogue/country_repository.dart';
import 'features/catalogue/fake_country_repository.dart';
import 'features/catalogue/http_country_repository.dart';
import 'features/catalogue/country_notifier.dart';

import 'features/trips/trip_repository.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/trip_notifier.dart';
import 'features/trips/trip.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/http_auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/auth/auth_notifier.dart';
import 'features/auth/auth_gate.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'features/settings/settings_notifier.dart';

import 'package:flutter/foundation.dart';

import 'core/storage/country_cache.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  const secureStore = SecureStore();

  final AuthRepository authRepository = Env.useFakes
      ? FakeAuthRepository()
      : HttpAuthRepository(
          ApiClient(
            http.Client(),
            host: Env.authHost,
            secureStore: secureStore,
          ),
          secureStore,
        );

  final CountryRepository countryRepository = Env.useFakes
      ? FakeCountryRepository()
      : HttpCountryRepository(
          ApiClient(http.Client(), host: Env.host, secureStore: secureStore),
        );

  final TripRepository tripRepository = Env.useFakes
      ? FakeTripRepository(
          initialTrips: [
            Trip(
              id: '1',
              countryCode: 'KZ',
              countryName: 'Kazakhstan',
              startDate: DateTime(2027, 3, 10),
              endDate: DateTime(2027, 3, 14),
              budget: 300,
              notes: 'Charyn canyon and Kolsai lakes',
              rating: 5,
              status: 'planned',
            ),
            Trip(
              id: '2',
              countryCode: 'JP',
              countryName: 'Japan',
              startDate: DateTime(2027, 4, 5),
              endDate: DateTime(2027, 4, 12),
              budget: 1500,
              notes: 'Explore Tokyo and Kyoto',
              rating: 4,
              status: 'booked',
            ),
          ],
        )
      : HttpTripRepository(
          ApiClient(
            http.Client(),
            host: Env.tripsHost,
            secureStore: secureStore,
          ),
        );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsNotifier(prefs)),
        ChangeNotifierProvider(
          create: (_) {
            final notifier = AuthNotifier(authRepository);
            unawaited(notifier.initialize());
            return notifier;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final notifier = CountryNotifier(
              countryRepository,
              cache: kIsWeb || Env.useFakes ? null : CountryCache(),
            );

            unawaited(notifier.load());

            return notifier;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final notifier = TripNotifier(
              tripRepository,
              countryRepository: countryRepository,
            );
            unawaited(notifier.load());
            return notifier;
          },
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return MaterialApp(
      title: 'Travel Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF326B53)),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF326B53),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: settings.themeMode,
      home: const AuthGate(),
    );
  }
}
