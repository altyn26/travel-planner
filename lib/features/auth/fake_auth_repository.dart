import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.failure});

  ApiException? failure;
  bool _loggedIn = false;

  @override
  Future<void> login(String username, String password) async {
    final error = failure;

    if (error != null) {
      throw error;
    }

    if (username != 'emilys' || password != 'emilyspass') {
      throw const UnauthorizedException();
    }

    _loggedIn = true;
  }

  @override
  Future<bool> isLoggedIn() async {
    return _loggedIn;
  }

  @override
  Future<void> logout() async {
    _loggedIn = false;
  }
}
