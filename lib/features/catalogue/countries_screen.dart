import 'country_details_screen.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/async_state_view.dart';
import 'country.dart';
import 'country_notifier.dart';
import '../../core/widgets/offline_banner.dart';

class CountriesScreen extends StatefulWidget {
  const CountriesScreen({super.key});

  @override
  State<CountriesScreen> createState() => _CountriesScreenState();
}

class _CountriesScreenState extends State<CountriesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search() {
    unawaited(
      context.read<CountryNotifier>().load(query: _searchController.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CountryNotifier>();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore Countries')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search countries...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: notifier.isLoading ? null : _search,
                  icon: const Icon(Icons.arrow_forward),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          if (notifier.isOffline) const OfflineBanner(),
          Expanded(
            child: AsyncStateView(
              isLoading: notifier.isLoading,
              error: notifier.error?.message,
              isEmpty: notifier.items.isEmpty,
              onRetry: () => unawaited(notifier.load()),
              emptyMessage: 'No countries found',
              emptyActionLabel: 'Clear search',
              onEmptyAction: () {
                _searchController.clear();
                _search();
              },
              child: _buildCountries(notifier),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountries(CountryNotifier notifier) {
    return RefreshIndicator(
      onRefresh: () => notifier.load(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 600) {
            return GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 350,
                mainAxisExtent: 110,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: notifier.items.length,
              itemBuilder: (context, index) =>
                  _countryCard(notifier.items[index]),
            );
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: notifier.items.length,
            itemBuilder: (context, index) =>
                _countryCard(notifier.items[index]),
          );
        },
      ),
    );
  }

  Widget _countryCard(Country country) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Text(country.flag.emoji, style: const TextStyle(fontSize: 36)),
        title: Text(country.name.common),
        subtitle: Text(
          '${country.capital ?? "Unknown"}'
          ' • ${country.populationLabel}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CountryDetailsScreen(country: country),
            ),
          );
        },
      ),
    );
  }
}
