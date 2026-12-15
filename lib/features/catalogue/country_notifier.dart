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

  static const int _pageSize = 25;

  List<Country> _items = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isOffline = false;
  bool _hasMore = true;
  bool _disposed = false;

  int _offset = 0;
  int _total = 0;

  ApiException? _error;
  ApiException? _paginationError;

  String _query = '';

  List<Country> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isOffline => _isOffline;
  bool get hasMore => _hasMore;
  int get total => _total;

  ApiException? get error => _error;
  ApiException? get paginationError => _paginationError;

  String get query => _query;

  Future<void> load({String? query}) async {
    if (_isLoading || _isLoadingMore || _disposed) return;

    _query = query ?? _query;
    _isLoading = true;
    _isOffline = false;
    _error = null;
    _paginationError = null;

    _offset = 0;
    _total = 0;
    _hasMore = true;

    notifyListeners();

    try {
      final page = await _repository.search(
        query: _query,
        limit: _pageSize,
        offset: 0,
      );

      if (_disposed) return;

      _items = page.items;
      _offset = page.items.length;
      _total = page.total;
      _hasMore = page.hasMore && page.items.isNotEmpty;

      if (_query.trim().isEmpty) {
        await _saveCache();
      }
    } on NoConnectionException catch (error) {
      final restored = await _restoreCache();

      if (!restored) {
        _error = error;
        _hasMore = false;
      }
    } on ApiException catch (error) {
      _error = error;
      _hasMore = false;
    } finally {
      _isLoading = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (_disposed ||
        _isLoading ||
        _isLoadingMore ||
        !_hasMore ||
        _isOffline ||
        _error != null) {
      return;
    }

    _isLoadingMore = true;
    _paginationError = null;

    notifyListeners();

    try {
      final page = await _repository.search(
        query: _query,
        limit: _pageSize,
        offset: _offset,
      );

      if (_disposed) return;

      final existingCodes = _items.map((country) => country.code).toSet();

      final newCountries = page.items.where(
        (country) => existingCodes.add(country.code),
      );

      _items = [..._items, ...newCountries];

      _offset += page.items.length;
      _total = page.total;
      _hasMore = page.hasMore && page.items.isNotEmpty;

      if (_query.trim().isEmpty) {
        await _saveCache();
      }
    } on ApiException catch (error) {
      _paginationError = error;
    } finally {
      _isLoadingMore = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> _saveCache() async {
    final cache = this.cache;
    if (cache == null) return;

    try {
      await cache.save({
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
    final cache = this.cache;
    if (cache == null) return false;

    try {
      final json = await cache.read();

      if (json == null || _disposed) return false;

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
      _hasMore = false;
      _total = _items.length;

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
