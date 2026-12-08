import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/async_state_view.dart';
import '../../core/widgets/offline_banner.dart';
import 'country.dart';
import 'country_details_screen.dart';
import 'country_notifier.dart';
import '../../core/api/error_message.dart';
import '../auth/auth_notifier.dart';

class CountriesScreen extends StatefulWidget {
  const CountriesScreen({super.key});

  @override
  State<CountriesScreen> createState() => _CountriesScreenState();
}

class _CountriesScreenState extends State<CountriesScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final notifier = context.read<CountryNotifier>();

    if (_scrollController.position.extentAfter < 300 &&
        notifier.hasMore &&
        !notifier.isLoading &&
        !notifier.isLoadingMore &&
        !notifier.isOffline &&
        notifier.paginationError == null) {
      unawaited(notifier.loadMore());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();

    super.dispose();
  }

  void _search() {
    final notifier = context.read<CountryNotifier>();

    if (notifier.isLoading || notifier.isLoadingMore) return;

    FocusScope.of(context).unfocus();

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }

    unawaited(notifier.load(query: _searchController.text));
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CountryNotifier>();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore Countries')),
      body: Column(
        children: [
          _buildSearch(notifier),
          if (notifier.isOffline) const OfflineBanner(),
          if (!notifier.isLoading &&
              notifier.error == null &&
              notifier.items.isNotEmpty)
            _buildCounter(notifier),
          Expanded(
            child: AsyncStateView(
              isLoading: notifier.isLoading,
              error: notifier.error,
              onSignIn: () =>
                  unawaited(context.read<AuthNotifier>().logout()),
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

  Widget _buildSearch(CountryNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        enabled: !notifier.isLoading && !notifier.isLoadingMore,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _search(),
        decoration: InputDecoration(
          hintText: 'Search countries...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            onPressed: notifier.isLoading || notifier.isLoadingMore
                ? null
                : _search,
            icon: const Icon(Icons.arrow_forward),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget _buildCounter(CountryNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          notifier.isOffline
              ? '${notifier.items.length} saved countries'
              : '${notifier.items.length} of '
                    '${notifier.total} countries',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }

  Widget _buildCountries(CountryNotifier notifier) {
    final countries = notifier.items;
    final showFooter =
        notifier.hasMore ||
        notifier.isLoadingMore ||
        notifier.paginationError != null;

    return RefreshIndicator(
      onRefresh: () => notifier.load(),
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                if (constraints.crossAxisExtent >= 568) {
                  return SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 350,
                          mainAxisExtent: 110,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _countryCard(countries[index]),
                      childCount: countries.length,
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _countryCard(countries[index]),
                    childCount: countries.length,
                  ),
                );
              },
            ),
          ),
          if (showFooter)
            SliverToBoxAdapter(child: _buildPaginationFooter(notifier)),
        ],
      ),
    );
  }

  Widget _buildPaginationFooter(CountryNotifier notifier) {
    if (notifier.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (notifier.paginationError != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              errorMessageOr(notifier.paginationError, 'Could not load more'),
            ),
            TextButton.icon(
              onPressed: () => unawaited(notifier.loadMore()),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Center(
      child: TextButton(
        onPressed: () => unawaited(notifier.loadMore()),
        child: const Text('Load more countries'),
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
