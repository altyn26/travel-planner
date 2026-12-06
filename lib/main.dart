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
import 'home_screen.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/trip_notifier.dart';
import 'features/trips/trip.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  const secureStore = SecureStore();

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
        ChangeNotifierProvider(
          create: (_) {
            final notifier = CountryNotifier(countryRepository);
            unawaited(notifier.load());
            return notifier;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final notifier = TripNotifier(tripRepository);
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
      home: const HomeScreen(),
    );
  }
}
