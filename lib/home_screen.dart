import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/catalogue/countries_screen.dart';
import 'features/trips/trips_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/trips/trip_notifier.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const _screens = [
    CountriesScreen(),
    TripsScreen(),
    DashboardScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // select: the badge rebuilds only when the number of trips changes,
    // not on every TripNotifier change (loading flag, errors, countries).
    final tripCount = context.select<TripNotifier, int>(
      (notifier) => notifier.totalTrips,
    );

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.public),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: tripCount > 0,
              label: Text('$tripCount'),
              child: const Icon(Icons.flight_takeoff),
            ),
            label: 'My Trips',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
