import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/env.dart';
import 'country.dart';
import 'country_page.dart';
import 'country_repository.dart';

class HttpCountryRepository implements CountryRepository {
  const HttpCountryRepository(this._api);

  final ApiClient _api;

  CountryPage _parsePage(dynamic json) {
    try {
      return CountryPage.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (error) {
      throw BadResponseException('Country: invalid field type: $error');
    } on FormatException catch (error) {
      throw BadResponseException('Country: invalid field format: $error');
    }
  }

  @override
  Future<CountryPage> search({
    String query = '',
    int limit = 25,
    int offset = 0,
  }) async {
    final data = await _api.get(
      '/countries/v5/names.common',
      query: {
        'q': query.trim(),
        'api-key': Env.countriesApiKey,
        'limit': '$limit',
        'offset': '$offset',
      },
    );

    return _parsePage(data);
  }

  @override
  Future<Country> getByCode(String code) async {
    final data = await _api.get(
      '/countries/v5/codes.alpha_2',
      query: {'q': code.toUpperCase(), 'api-key': Env.countriesApiKey},
    );

    final page = _parsePage(data);

    if (page.items.isEmpty) {
      throw const NotFoundException();
    }

    return page.items.first;
  }
}
