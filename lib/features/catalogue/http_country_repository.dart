import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/env.dart';
import 'country.dart';
import 'country_page.dart';
import 'country_repository.dart';

class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this._api);

  final ApiClient _api;

  @override
  Future<CountryPage> search({
    String query = '',
    int limit = 25,
    int offset = 0,
  }) async {
    final text = query.trim();

    final path = text.isEmpty ? '/countries/v5' : '/countries/v5/names.common';

    final json = await _api.get(
      path,
      query: {
        'api-key': Env.countriesApiKey,
        if (text.isNotEmpty) 'q': text,
        'limit': '$limit',
        'offset': '$offset',
      },
    );

    return _parsePage(json);
  }

  @override
  Future<Country> getByCode(String code) async {
    final json = await _api.get(
      '/countries/v5/codes.alpha_2',
      query: {'api-key': Env.countriesApiKey, 'q': code.toUpperCase()},
    );

    final page = _parsePage(json);

    for (final country in page.items) {
      if (country.code == code.toUpperCase()) {
        return country;
      }
    }

    throw const NotFoundException();
  }

  CountryPage _parsePage(dynamic json) {
    try {
      return CountryPage.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (error) {
      throw BadResponseException('Countries: invalid response: $error');
    } on FormatException catch (error) {
      throw BadResponseException('Countries: invalid format: $error');
    }
  }
}
