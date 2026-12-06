import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_name.dart';
import 'country_flag.dart';
import 'country_currency.dart';
import 'country_page.dart';
import 'country_repository.dart';

class FakeCountryRepository implements CountryRepository {
  FakeCountryRepository({this.failure});

  ApiException? failure;

  static const _countries = [
    Country(
      code: 'KZ',
      name: CountryName(
        common: 'Kazakhstan',
        official: 'Republic of Kazakhstan',
      ),
      flag: CountryFlag(
        png: 'https://flags.restcountries.com/v5/w640/kz.png',
        emoji: '🇰🇿',
      ),
      region: 'Asia',
      subregion: 'Central Asia',
      population: 20633529,
      capital: 'Astana',
      areaKm2: 2724900,
      currency: CountryCurrency(
        code: 'KZT',
        name: 'Kazakhstani tenge',
        symbol: '₸',
      ),
      mapsUrl: 'https://goo.gl/maps/8VohJGu7ShuzZYyeA',
    ),
    Country(
      code: 'TR',
      name: CountryName(common: 'Turkey', official: 'Republic of Türkiye'),
      flag: CountryFlag(
        png: 'https://flags.restcountries.com/v5/w640/tr.png',
        emoji: '🇹🇷',
      ),
      region: 'Asia',
      population: 85000000,
      capital: 'Ankara',
      currency: CountryCurrency(code: 'TRY', name: 'Turkish lira', symbol: '₺'),
    ),
    Country(
      code: 'JP',
      name: CountryName(common: 'Japan', official: 'Japan'),
      flag: CountryFlag(
        png: 'https://flags.restcountries.com/v5/w640/jp.png',
        emoji: '🇯🇵',
      ),
      region: 'Asia',
      population: 124000000,
      capital: 'Tokyo',
      currency: CountryCurrency(code: 'JPY', name: 'Japanese yen', symbol: '¥'),
    ),
  ];

  void _checkFailure() {
    final error = failure;

    if (error != null) {
      throw error;
    }
  }

  @override
  Future<CountryPage> search({
    String query = '',
    int limit = 25,
    int offset = 0,
  }) async {
    _checkFailure();

    final text = query.trim().toLowerCase();

    final filtered = _countries.where((country) {
      return country.name.common.toLowerCase().contains(text) ||
          country.name.official.toLowerCase().contains(text) ||
          country.code.toLowerCase() == text;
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
    _checkFailure();

    return _countries.firstWhere(
      (country) => country.code == code.toUpperCase(),
      orElse: () => throw const NotFoundException(),
    );
  }
}
