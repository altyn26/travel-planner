import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class HttpTripRepository implements TripRepository {
  const HttpTripRepository(this._api);

  final ApiClient _api;

  static const _path = '/api/v1/trips';

  Trip _parseTrip(dynamic json) {
    try {
      return Trip.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (error) {
      throw BadResponseException('Trip: invalid field type: $error');
    } on FormatException catch (error) {
      throw BadResponseException('Trip: invalid field format: $error');
    }
  }

  @override
  Future<List<Trip>> getAll() async {
    final data = await _api.get(_path);

    if (data is! List) {
      throw const BadResponseException('Trips: expected a JSON list');
    }

    return data.map(_parseTrip).toList();
  }

  @override
  Future<Trip> getById(String id) async {
    final data = await _api.get('$_path/$id');

    return _parseTrip(data);
  }

  @override
  Future<Trip> create(Trip trip) async {
    final body = trip.toJson()..remove('id');

    final data = await _api.post(_path, body);

    return _parseTrip(data);
  }

  @override
  Future<Trip> update(Trip trip) async {
    final body = trip.toJson()..remove('id');

    final data = await _api.put('$_path/${trip.id}', body);

    return _parseTrip(data);
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('$_path/$id');
  }
}
