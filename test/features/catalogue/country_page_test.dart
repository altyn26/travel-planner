import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/country_page.dart';

void main() {
  late CountryPage page;

  setUp(() {
    final file = File('test/fixtures/countries_kazakh.json');

    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

    page = CountryPage.fromJson(json);
  });

  test('CountryPage parses countries correctly', () {
    expect(page.items.length, 1);
    expect(page.items.first.code, 'KZ');
    expect(page.items.first.name.common, 'Kazakhstan');
  });

  test('CountryPage parses pagination correctly', () {
    expect(page.total, 1);
    expect(page.hasMore, false);
  });
}
