import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/country.dart';

void main() {
  late Map<String, dynamic> json;
  late Country country;

  setUp(() {
    final file = File('test/fixtures/countries_kazakh.json');

    final response = jsonDecode(file.readAsStringSync());

    json = response['data']['objects'][0] as Map<String, dynamic>;

    country = Country.fromJson(json);
  });

  test('Country parses JSON correctly', () {
    expect(country.code, 'KZ');
    expect(country.name.common, 'Kazakhstan');
    expect(country.capital, 'Astana');
    expect(country.region, 'Asia');
    expect(country.population, 20633529);
    expect(country.currency?.code, 'KZT');
    expect(country.areaKm2, 2724900.0);
  });

  test('Country populationLabel works correctly', () {
    expect(country.populationLabel, '20.6 M');
  });

  test('Country toJson and fromJson round trip', () {
    final restored = Country.fromJson(country.toJson());

    expect(restored.code, country.code);
    expect(restored.name.common, country.name.common);
    expect(restored.population, country.population);
    expect(restored.capital, country.capital);
  });

  test('Country copyWith creates an updated copy', () {
    final updated = country.copyWith(population: 21000000);

    expect(updated.population, 21000000);
    expect(updated.populationLabel, '21.0 M');
    expect(updated.code, country.code);
    expect(country.population, 20633529);
  });
}
