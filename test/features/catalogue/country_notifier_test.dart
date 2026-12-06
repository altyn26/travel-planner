import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/country_notifier.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';

void main() {
  late FakeCountryRepository repository;
  late CountryNotifier notifier;

  setUp(() {
    repository = FakeCountryRepository();
    notifier = CountryNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  test('loads countries successfully', () async {
    await notifier.load();

    expect(notifier.items.length, 3);
    expect(notifier.isLoading, false);
    expect(notifier.error, isNull);
  });

  test('searches countries by name', () async {
    await notifier.load(query: 'kazakh');

    expect(notifier.items.length, 1);
    expect(notifier.items.first.code, 'KZ');
  });

  test('returns empty list when nothing is found', () async {
    await notifier.load(query: 'unknown country');

    expect(notifier.items, isEmpty);
    expect(notifier.error, isNull);
  });

  test('handles no internet connection', () async {
    repository.failure = const NoConnectionException();

    await notifier.load();

    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.isLoading, false);
  });
}
