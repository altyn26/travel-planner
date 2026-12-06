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
import 'features/catalogue/countries_screen.dart';

import 'features/trips/trip_repository.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/trip_notifier.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  const secureStore = SecureStore();

  final CountryRepository countryRepository = Env.useFakes
      ? FakeCountryRepository()
      : HttpCountryRepository(
          ApiClient(http.Client(), host: Env.host, secureStore: secureStore),
        );

  final TripRepository tripRepository = Env.useFakes
      ? FakeTripRepository()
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
        ChangeNotifierProvider(
          create: (_) {
            final notifier = CountryNotifier(countryRepository);
            unawaited(notifier.load());
            return notifier;
          },
        ),
        ChangeNotifierProvider(create: (_) => TripNotifier(tripRepository)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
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
      themeMode: ThemeMode.system,
      home: const CountriesScreen(),
    );
  }
}
