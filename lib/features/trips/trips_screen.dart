import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/async_state_view.dart';
import 'trip.dart';
import 'trip_notifier.dart';
import 'trip_form_screen.dart';
import 'trip_with_country.dart';
import '../../core/api/error_message.dart';
import '../auth/auth_notifier.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  Future<void> _openForm(BuildContext context, {Trip? trip}) async {
    final notifier = context.read<TripNotifier>();

    final result = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(builder: (_) => TripFormScreen(trip: trip)),
    );

    if (result == null || !context.mounted) return;

    final success = trip == null
        ? await notifier.create(result)
        : await notifier.update(result);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (trip == null ? 'Trip created' : 'Trip updated')
              : errorMessageOr(notifier.error, 'Could not save trip'),
        ),
      ),
    );
  }

  Future<void> _deleteTrip(BuildContext context, Trip trip) async {
    final notifier = context.read<TripNotifier>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text(
          'Are you sure you want to delete your trip '
          'to ${trip.countryName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final success = await notifier.delete(trip.id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Trip deleted'
              : errorMessageOr(notifier.error, 'Could not delete trip'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<TripNotifier>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      floatingActionButton: FloatingActionButton(
        onPressed: notifier.isLoading ? null : () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: AsyncStateView(
        isLoading: notifier.isLoading,
        error: notifier.error,
        onSignIn: () => unawaited(context.read<AuthNotifier>().logout()),
        isEmpty: notifier.items.isEmpty,
        onRetry: () => unawaited(notifier.load()),
        emptyMessage: 'No trips yet',
        emptyActionLabel: 'Add your first trip',
        onEmptyAction: () => _openForm(context),
        child: RefreshIndicator(
          onRefresh: notifier.load,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: notifier.enrichedItems.length,
            itemBuilder: (context, index) {
              return _tripCard(context, notifier.enrichedItems[index]);
            },
          ),
        ),
      ),
    );
  }

  Widget _tripCard(BuildContext context, TripWithCountry item) {
    final trip = item.trip;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(item.flag, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.countryName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (item.hasCountryDetails)
                        Text(
                          '${item.capital} · ${item.region}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                Chip(label: Text(trip.status)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${_formatDate(trip.startDate)} — '
              '${_formatDate(trip.endDate)}',
            ),
            const SizedBox(height: 8),
            Text('Duration: ${trip.durationDays} days'),
            Text('Budget: ${trip.budget.toStringAsFixed(0)}'),
            Text('Daily budget: ${item.dailyBudget.toStringAsFixed(2)}'),
            if (item.hasCountryDetails)
              Text('Local currency: ${item.currencyCode}'),
            Text('Rating: ${trip.rating}/5'),
            const SizedBox(height: 8),
            Text(trip.notes),
            if (!item.hasCountryDetails)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Country details unavailable',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Edit trip',
                  onPressed: () => _openForm(context, trip: trip),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete trip',
                  onPressed: () => _deleteTrip(context, trip),
                  icon: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}
