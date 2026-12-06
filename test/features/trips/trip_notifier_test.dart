import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_notifier.dart';

void main() {
  late FakeTripRepository repository;
  late TripNotifier notifier;

  final trip = Trip(
    id: '1',
    countryCode: 'KZ',
    countryName: 'Kazakhstan',
    startDate: DateTime(2027, 3, 10),
    endDate: DateTime(2027, 3, 14),
    budget: 300,
    notes: 'Visit Kolsai lakes',
    rating: 5,
    status: 'planned',
  );

  setUp(() {
    repository = FakeTripRepository(initialTrips: [trip]);
    notifier = TripNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  test('loads trips successfully', () async {
    await notifier.load();

    expect(notifier.items.length, 1);
    expect(notifier.error, isNull);
    expect(notifier.isLoading, false);
  });

  test('creates a new trip', () async {
    await notifier.load();

    final result = await notifier.create(trip.copyWith(id: ''));

    expect(result, true);
    expect(notifier.items.length, 2);
  });

  test('updates an existing trip', () async {
    await notifier.load();

    final result = await notifier.update(trip.copyWith(budget: 500));

    expect(result, true);
    expect(notifier.items.first.budget, 500);
  });

  test('deletes a trip', () async {
    await notifier.load();

    final result = await notifier.delete('1');

    expect(result, true);
    expect(notifier.items, isEmpty);
  });

  test('calculates dashboard statistics', () async {
    await notifier.load();

    expect(notifier.totalTrips, 1);
    expect(notifier.totalBudget, 300);
    expect(notifier.completedTrips, 0);
  });

  test('handles no internet connection', () async {
    repository.failure = const NoConnectionException();

    await notifier.load();

    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.isLoading, false);
  });
}
