import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_notifier.dart';

void main() {
  final trip = Trip(
    id: '1',
    countryCode: 'KZ',
    countryName: 'Kazakhstan',
    startDate: DateTime(2027, 3, 10),
    endDate: DateTime(2027, 3, 14),
    budget: 300,
    notes: 'Travel test',
    rating: 5,
    status: 'planned',
  );

  late FakeCountryRepository countryRepository;
  late TripNotifier notifier;

  setUp(() {
    countryRepository = FakeCountryRepository();

    notifier = TripNotifier(
      FakeTripRepository(initialTrips: [trip]),
      countryRepository: countryRepository,
    );
  });

  tearDown(() {
    notifier.dispose();
  });

  test('loads trips with country details', () async {
    await notifier.load();

    expect(notifier.enrichedItems.length, 1);
    expect(notifier.enrichedItems.first.capital, 'Astana');
    expect(notifier.enrichedItems.first.currencyCode, 'KZT');
    expect(notifier.enrichedItems.first.hasCountryDetails, isTrue);
    expect(notifier.error, isNull);
  });

  test('preserves trips when country API is unavailable', () async {
    countryRepository.failure = const NoConnectionException();

    await notifier.load();

    expect(notifier.items.length, 1);
    expect(notifier.enrichedItems.first.countryName, 'Kazakhstan');
    expect(notifier.enrichedItems.first.hasCountryDetails, isFalse);
    expect(notifier.error, isNull);
  });

  test('joins country details after creating a trip', () async {
    await notifier.load();

    final newTrip = trip.copyWith(
      id: '',
      countryCode: 'JP',
      countryName: 'Japan',
    );

    final success = await notifier.create(newTrip);

    expect(success, isTrue);
    expect(notifier.enrichedItems.length, 2);
    expect(notifier.enrichedItems.last.capital, 'Tokyo');
  });

  test('updates country details when country code changes', () async {
    await notifier.load();

    final updated = trip.copyWith(countryCode: 'JP', countryName: 'Japan');

    final success = await notifier.update(updated);

    expect(success, isTrue);
    expect(notifier.enrichedItems.first.countryName, 'Japan');
    expect(notifier.enrichedItems.first.capital, 'Tokyo');
  });

  test('removes joined item after deleting trip', () async {
    await notifier.load();

    final success = await notifier.delete('1');

    expect(success, isTrue);
    expect(notifier.enrichedItems, isEmpty);
  });
}
