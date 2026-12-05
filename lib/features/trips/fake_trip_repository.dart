import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class FakeTripRepository implements TripRepository {
  FakeTripRepository({List<Trip> initialTrips = const [], this.failure})
    : _trips = List.of(initialTrips);

  final List<Trip> _trips;

  ApiException? failure;

  int _nextId = 1000;

  void _checkFailure() {
    final error = failure;

    if (error != null) {
      throw error;
    }
  }

  @override
  Future<List<Trip>> getAll() async {
    _checkFailure();

    return List.unmodifiable(_trips);
  }

  @override
  Future<Trip> getById(String id) async {
    _checkFailure();

    return _trips.firstWhere(
      (trip) => trip.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<Trip> create(Trip trip) async {
    _checkFailure();

    while (_trips.any((t) => t.id == 'fake-$_nextId')) {
      _nextId++;
    }

    final created = trip.copyWith(id: 'fake-${_nextId++}');

    _trips.add(created);

    return created;
  }

  @override
  Future<Trip> update(Trip trip) async {
    _checkFailure();

    final index = _trips.indexWhere((item) => item.id == trip.id);

    if (index == -1) {
      throw const NotFoundException();
    }

    _trips[index] = trip;

    return trip;
  }

  @override
  Future<void> delete(String id) async {
    _checkFailure();

    final index = _trips.indexWhere((trip) => trip.id == id);

    if (index == -1) {
      throw const NotFoundException();
    }

    _trips.removeAt(index);
  }
}
