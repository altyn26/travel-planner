import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_with_country.dart';

void main() {
  final trip = Trip(
    id: '1',
    countryCode: 'KZ',
    countryName: 'Kazakhstan',
    startDate: DateTime(2027, 3, 10),
    endDate: DateTime(2027, 3, 14),
    budget: 300,
    notes: 'Charyn canyon',
    rating: 5,
    status: 'planned',
  );

  group('TripWithCountry', () {
    test('combines trip and country data', () async {
      final repository = FakeCountryRepository();
      final country = await repository.getByCode('KZ');

      final item = TripWithCountry(trip: trip, country: country);

      expect(item.countryName, 'Kazakhstan');
      expect(item.capital, 'Astana');
      expect(item.region, 'Asia');
      expect(item.currencyCode, 'KZT');
      expect(item.flag, '🇰🇿');
      expect(item.hasCountryDetails, isTrue);
    });

    test('calculates daily budget', () {
      final item = TripWithCountry(trip: trip);

      expect(item.dailyBudget, 75.0);
    });

    test('handles missing country details', () {
      final item = TripWithCountry(trip: trip);

      expect(item.countryName, 'Kazakhstan');
      expect(item.capital, 'Unknown');
      expect(item.currencyCode, 'Unknown');
      expect(item.flag, '🌍');
      expect(item.hasCountryDetails, isFalse);
    });

    test('handles zero duration without division by zero', () {
      final item = TripWithCountry(
        trip: trip.copyWith(endDate: trip.startDate),
      );

      expect(item.dailyBudget, 300.0);
    });

    test('copyWith preserves original object', () {
      final original = TripWithCountry(trip: trip);

      final updated = original.copyWith(trip: trip.copyWith(budget: 600));

      expect(original.dailyBudget, 75.0);
      expect(updated.dailyBudget, 150.0);
    });
  });
}
