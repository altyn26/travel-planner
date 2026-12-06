import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class TripNotifier extends ChangeNotifier {
  TripNotifier(this._repository);

  final TripRepository _repository;

  List<Trip> _items = [];
  bool _isLoading = false;
  ApiException? _error;
  bool _disposed = false;

  List<Trip> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  ApiException? get error => _error;

  int get totalTrips => _items.length;

  double get totalBudget =>
      _items.fold<double>(0, (sum, trip) => sum + trip.budget);

  int get completedTrips =>
      _items.where((trip) => trip.status == 'done').length;

  Future<void> load() async {
    await _run(() async {
      _items = await _repository.getAll();
    });
  }

  Future<bool> create(Trip trip) async {
    return _run(() async {
      final created = await _repository.create(trip);
      _items = [..._items, created];
    });
  }

  Future<bool> update(Trip trip) async {
    return _run(() async {
      final updated = await _repository.update(trip);

      _items = _items.map((item) {
        return item.id == updated.id ? updated : item;
      }).toList();
    });
  }

  Future<bool> delete(String id) async {
    return _run(() async {
      await _repository.delete(id);

      _items = _items.where((trip) => trip.id != id).toList();
    });
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (_isLoading || _disposed) return false;

    _isLoading = true;
    _error = null;

    notifyListeners();

    try {
      await action();
      return true;
    } on ApiException catch (error) {
      _error = error;
      return false;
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
