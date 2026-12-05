import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip.dart';

void main() {
  late Trip trip;

  setUp(() {
    final file = File('test/fixtures/trips.json');

    final json = jsonDecode(file.readAsStringSync()) as List<dynamic>;

    trip = Trip.fromJson(json.first as Map<String, dynamic>);
  });

  test('Trip parses JSON correctly', () {
    expect(trip.id, '1');
    expect(trip.countryCode, 'KZ');
    expect(trip.countryName, 'Kazakhstan');
    expect(trip.budget, 300.0);
    expect(trip.rating, 5);
    expect(trip.status, 'planned');
    expect(trip.notes, 'Charyn canyon and Kolsai lakes');
  });

  test('Trip parses dates correctly', () {
    expect(trip.startDate, DateTime.utc(2027, 3, 10));
    expect(trip.endDate, DateTime.utc(2027, 3, 14));
  });

  test('Trip durationDays works correctly', () {
    expect(trip.durationDays, 4);
  });

  test('Trip toJson and fromJson round trip', () {
    final restored = Trip.fromJson(trip.toJson());

    expect(restored.id, trip.id);
    expect(restored.countryCode, trip.countryCode);
    expect(restored.budget, trip.budget);
    expect(restored.startDate, trip.startDate);
    expect(restored.endDate, trip.endDate);
    expect(restored.status, trip.status);
  });

  test('Trip copyWith creates an updated copy', () {
    final updated = trip.copyWith(budget: 500.0, status: 'booked');

    expect(updated.budget, 500.0);
    expect(updated.status, 'booked');
    expect(updated.id, trip.id);

    expect(trip.budget, 300.0);
    expect(trip.status, 'planned');
  });
}
