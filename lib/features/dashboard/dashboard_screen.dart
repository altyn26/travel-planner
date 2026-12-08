import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/async_state_view.dart';
import '../trips/trip.dart';
import '../trips/trip_notifier.dart';
import '../auth/auth_notifier.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<TripNotifier>();

    return Scaffold(
      appBar: AppBar(title: const Text('Travel Dashboard')),
      body: AsyncStateView(
        isLoading: notifier.isLoading,
        error: notifier.error,
        onSignIn: () => unawaited(context.read<AuthNotifier>().logout()),
        isEmpty: notifier.items.isEmpty,
        onRetry: () => unawaited(notifier.load()),
        emptyMessage: 'Add trips to see your statistics',
        emptyActionLabel: 'Refresh',
        child: RefreshIndicator(
          onRefresh: notifier.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Your travel journey at a glance',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              _buildSummary(notifier),
              const SizedBox(height: 24),
              _sectionTitle(context, 'Trip status'),
              _buildStatus(context, notifier.items),
              const SizedBox(height: 24),
              _sectionTitle(context, 'Budget by country'),
              _buildBudget(context, notifier.items),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }

  Widget _buildSummary(TripNotifier notifier) {
    final countries = notifier.items
        .map((trip) => trip.countryCode)
        .toSet()
        .length;

    final travelDays = notifier.items.fold<int>(
      0,
      (sum, trip) => sum + trip.durationDays,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.count(
          crossAxisCount: constraints.maxWidth >= 600 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: 145,
          children: [
            _statCard(
              context,
              Icons.flight_takeoff,
              'Total trips',
              '${notifier.totalTrips}',
            ),
            _statCard(
              context,
              Icons.account_balance_wallet,
              'Total budget',
              notifier.totalBudget.toStringAsFixed(0),
            ),
            _statCard(context, Icons.public, 'Countries', '$countries'),
            _statCard(
              context,
              Icons.calendar_month,
              'Travel days',
              '$travelDays',
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            Text(label),
          ],
        ),
      ),
    );
  }

  Widget _buildStatus(BuildContext context, List<Trip> trips) {
    final planned = trips.where((trip) => trip.status == 'planned').length;

    final booked = trips.where((trip) => trip.status == 'booked').length;

    final completed = trips.where((trip) => trip.status == 'done').length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _progressRow('Planned', planned, trips.length, Colors.orange),
            _progressRow('Booked', booked, trips.length, Colors.blue),
            _progressRow('Completed', completed, trips.length, Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _progressRow(String label, int count, int total, Color color) {
    final progress = total == 0 ? 0.0 : count / total;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Row(children: [Text(label), const Spacer(), Text('$count / $total')]),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            color: color,
            minHeight: 10,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    );
  }

  Widget _buildBudget(BuildContext context, List<Trip> trips) {
    final budgets = <String, double>{};

    for (final trip in trips) {
      budgets[trip.countryName] =
          (budgets[trip.countryName] ?? 0) + trip.budget;
    }

    final entries = budgets.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final maxBudget = entries.isEmpty ? 0.0 : entries.first.value;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(entry.key)),
                      Text(entry.value.toStringAsFixed(0)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: maxBudget == 0 ? 0 : entry.value / maxBudget,
                    minHeight: 12,
                    borderRadius: BorderRadius.circular(8),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
