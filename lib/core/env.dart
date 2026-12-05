class Env {
  const Env._();

  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');

  static const host = String.fromEnvironment(
    'COUNTRIES_HOST',
    defaultValue: 'api.restcountries.com',
  );

  static const tripsHost = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: '6b12dde9346a7b14ea7575d0.mockapi.io',
  );

  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  static const countriesApiKey = String.fromEnvironment('COUNTRIES_API_KEY');

  static const useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: false,
  );
}
