import 'package:flutter_test/flutter_test.dart';

import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/country.dart';
import 'package:travel_planner/features/catalogue/country_page.dart';
import 'package:travel_planner/features/catalogue/country_repository.dart';
import 'package:travel_planner/features/catalogue/country_notifier.dart';
import 'package:travel_planner/features/catalogue/country_name.dart';
import 'package:travel_planner/features/catalogue/country_flag.dart';

class PaginationRepository implements CountryRepository {
  bool shouldFail = false;

  final List<Country> countries = List.generate(
    60,
    (index) => Country(
      code: 'C$index',
      name: CountryName(common: 'Country $index', official: 'Country $index'),
      flag: const CountryFlag(png: '', emoji: '🌍'),
      region: 'Asia',
      population: 1000000,
    ),
  );

  @override
  Future<CountryPage> search({
    String query = '',
    int limit = 25,
    int offset = 0,
  }) async {
    if (shouldFail) {
      throw const NoConnectionException();
    }

    final filtered = countries.where((country) {
      return country.name.common.toLowerCase().contains(query.toLowerCase());
    }).toList();

    final items = filtered.skip(offset).take(limit).toList();

    return CountryPage(
      items: items,
      total: filtered.length,
      hasMore: offset + items.length < filtered.length,
    );
  }

  @override
  Future<Country> getByCode(String code) async {
    return countries.firstWhere((country) => country.code == code);
  }
}

void main() {
  late PaginationRepository repository;
  late CountryNotifier notifier;

  setUp(() {
    repository = PaginationRepository();
    notifier = CountryNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  test('loads first page of 25 countries', () async {
    await notifier.load();

    expect(notifier.items.length, 25);
    expect(notifier.total, 60);
    expect(notifier.hasMore, isTrue);
  });

  test('loads next page without removing previous items', () async {
    await notifier.load();
    await notifier.loadMore();

    expect(notifier.items.length, 50);
    expect(notifier.items.first.code, 'C0');
    expect(notifier.items.last.code, 'C49');
  });

  test('stops pagination after the last page', () async {
    await notifier.load();
    await notifier.loadMore();
    await notifier.loadMore();

    expect(notifier.items.length, 60);
    expect(notifier.hasMore, isFalse);

    await notifier.loadMore();

    expect(notifier.items.length, 60);
  });

  test('pagination does not duplicate countries', () async {
    await notifier.load();
    await notifier.loadMore();
    await notifier.loadMore();

    final codes = notifier.items.map((country) => country.code).toSet();

    expect(codes.length, notifier.items.length);
  });

  test('new search resets pagination', () async {
    await notifier.load();
    await notifier.loadMore();

    await notifier.load(query: 'Country 1');

    expect(notifier.items.length, 11);
    expect(notifier.total, 11);
    expect(notifier.hasMore, isFalse);
    expect(notifier.query, 'Country 1');
  });

  test(
    'pagination failure preserves loaded countries and allows retry',
    () async {
      await notifier.load();

      repository.shouldFail = true;

      await notifier.loadMore();

      expect(notifier.items.length, 25);
      expect(notifier.paginationError, isA<NoConnectionException>());
      expect(notifier.error, isNull);

      repository.shouldFail = false;

      await notifier.loadMore();

      expect(notifier.items.length, 50);
      expect(notifier.paginationError, isNull);
    },
  );
}
