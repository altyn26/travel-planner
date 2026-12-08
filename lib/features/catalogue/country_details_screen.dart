import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'country.dart';

import 'package:provider/provider.dart';

import '../trips/trip.dart';
import '../trips/trip_form_screen.dart';
import '../trips/trip_notifier.dart';
import '../../core/api/error_message.dart';

class CountryDetailsScreen extends StatelessWidget {
  const CountryDetailsScreen({super.key, required this.country});

  final Country country;

  Future<void> _planTrip(BuildContext context) async {
    final notifier = context.read<TripNotifier>();

    final trip = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(builder: (_) => TripFormScreen(country: country)),
    );

    if (trip == null || !context.mounted) return;

    final success = await notifier.create(trip);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Trip added to My Trips'
              : errorMessageOr(notifier.error, 'Could not create trip'),
        ),
      ),
    );
  }

  Future<void> _openMap(BuildContext context) async {
    final url = country.mapsUrl;
    if (url == null) return;

    final uri = Uri.tryParse(url);

    final opened =
        uri != null &&
        uri.scheme == 'https' &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the map')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(country.name.common)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildHeader(context),
          const SizedBox(height: 24),
          _infoTile(
            Icons.location_city,
            'Capital',
            country.capital ?? 'Unknown',
          ),
          _infoTile(Icons.public, 'Region', country.region),
          _infoTile(Icons.map, 'Subregion', country.subregion ?? 'Unknown'),
          _infoTile(Icons.people, 'Population', country.populationLabel),
          _infoTile(
            Icons.landscape,
            'Area',
            '${country.areaKm2 ?? "Unknown"} km²',
          ),
          _infoTile(
            Icons.currency_exchange,
            'Currency',
            country.currency?.name ?? 'Unknown',
          ),
          _infoTile(
            Icons.payments,
            'Currency code',
            country.currency?.code ?? 'Unknown',
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: context.watch<TripNotifier>().isLoading
                ? null
                : () => _planTrip(context),
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Plan a Trip'),
          ),
          const SizedBox(height: 12),
          if (country.mapsUrl != null)
            FilledButton.icon(
              onPressed: () => _openMap(context),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Open in Google Maps'),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Text(country.flag.emoji, style: const TextStyle(fontSize: 100)),
        const SizedBox(height: 12),
        Text(
          country.name.common,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(country.name.official, textAlign: TextAlign.center),
      ],
    );
  }

  Widget _infoTile(IconData icon, String title, String value) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}
