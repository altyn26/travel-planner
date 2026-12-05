import 'country.dart';
import 'country_page.dart';

abstract interface class CountryRepository {
  Future<CountryPage> search({
    String query = '',
    int limit = 25,
    int offset = 0,
  });

  Future<Country> getByCode(String code);
}
