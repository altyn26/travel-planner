import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._secureStore);

  final ApiClient _api;
  final SecureStore _secureStore;

  @override
  Future<void> login(String username, String password) async {
    final json = await _api.post('/auth/login', {
      'username': username,
      'password': password,
      'expiresInMins': 60,
    });

    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('Invalid login response');
    }

    final token = json['accessToken'];

    if (token is! String || token.isEmpty) {
      throw const BadResponseException('Access token is missing');
    }

    await _secureStore.saveToken(token);
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await _secureStore.readToken();

    if (token == null || token.isEmpty) {
      return false;
    }

    try {
      await _api.get('/auth/me');

      return true;
    } on UnauthorizedException {
      await _secureStore.deleteToken();

      return false;
    } on NoConnectionException {
      // Keep the saved session when offline.
      return true;
    }
  }

  @override
  Future<void> logout() async {
    await _secureStore.deleteToken();
  }
}
