import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';

class CountryNotifier extends ChangeNotifier {
  CountryNotifier(this._repository);

  final CountryRepository _repository;

  List<Country> _items = [];
  bool _isLoading = false;
  ApiException? _error;
  bool _disposed = false;
  String _query = '';

  List<Country> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  String get query => _query;

  Future<void> load({String? query}) async {
    if (_isLoading || _disposed) return;

    _query = query ?? _query;
    _isLoading = true;
    _error = null;

    notifyListeners();

    try {
      final page = await _repository.search(query: _query);

      _items = page.items;
    } on ApiException catch (error) {
      _error = error;
    } finally {
      _isLoading = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
