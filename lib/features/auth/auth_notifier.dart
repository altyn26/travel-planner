import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository);

  final AuthRepository _repository;

  bool _isLoggedIn = false;
  bool _isLoading = false;
  bool _isInitializing = true;
  ApiException? _error;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  ApiException? get error => _error;

  Future<void> initialize() async {
    try {
      _isLoggedIn = await _repository.isLoggedIn();
    } on Exception {
      _isLoggedIn = false;
      _error = const BadResponseException('Could not restore session');
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    if (_isLoading) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.login(username, password);

      _isLoggedIn = true;
      return true;
    } on ApiException catch (error) {
      _error = error;
      return false;
    } on Exception {
      _error = const BadResponseException('Could not complete login');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.logout();
      _isLoggedIn = false;
    } on Exception {
      _error = const BadResponseException('Could not sign out');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
