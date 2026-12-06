import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/country_cache.dart';
import 'country.dart';
import 'country_repository.dart';

class CountryNotifier extends ChangeNotifier {
  CountryNotifier(this._repository, {this.cache});

  final CountryRepository _repository;
  final CountryCache? cache;

  List<Country> _items = [];
  bool _isLoading = false;
  bool _isOffline = false;
  ApiException? _error;
  bool _disposed = false;
  String _query = '';

  List<Country> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  ApiException? get error => _error;
  String get query => _query;

  Future<void> load({String? query}) async {
    if (_isLoading || _disposed) return;

    _query = query ?? _query;
    _isLoading = true;
    _isOffline = false;
    _error = null;

    notifyListeners();

    try {
      final page = await _repository.search(query: _query);

      _items = page.items;

      if (_query.trim().isEmpty) {
        await _saveCache();
      }
    } on NoConnectionException catch (error) {
      final restored = await _restoreCache();

      if (!restored) {
        _error = error;
      }
    } on ApiException catch (error) {
      _error = error;
    } finally {
      _isLoading = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> _saveCache() async {
    if (cache == null) return;

    try {
      await cache!.save({
        'countries': _items.map((country) {
          return country.toJson();
        }).toList(),
      });
    } on Exception catch (error) {
      if (kDebugMode) {
        log('Could not save country cache: $error');
      }
    }
  }

  Future<bool> _restoreCache() async {
    if (cache == null) return false;

    try {
      final json = await cache!.read();

      if (json == null) return false;

      final countries = (json['countries'] as List<dynamic>)
          .map((item) => Country.fromJson(item as Map<String, dynamic>))
          .toList();

      final text = _query.trim().toLowerCase();

      _items = countries.where((country) {
        return country.name.common.toLowerCase().contains(text) ||
            country.name.official.toLowerCase().contains(text) ||
            country.code.toLowerCase() == text;
      }).toList();

      _isOffline = true;

      return true;
    } catch (error) {
      if (kDebugMode) {
        log('Could not restore country cache: $error');
      }

      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
