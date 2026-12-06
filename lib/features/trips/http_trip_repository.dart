import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api);

  final ApiClient _api;

  static const _path = '/api/v1/trips';

  @override
  Future<List<Trip>> getAll() async {
    final json = await _api.get(_path);

    try {
      return (json as List<dynamic>).map(_parseTrip).toList();
    } on TypeError catch (error) {
      throw BadResponseException('Trips: invalid list: $error');
    }
  }

  @override
  Future<Trip> getById(String id) async {
    final json = await _api.get('$_path/$id');

    return _parseTrip(json);
  }

  @override
  Future<Trip> create(Trip trip) async {
    final body = trip.toJson()..remove('id');

    final json = await _api.post(_path, body);

    return _parseTrip(json);
  }

  @override
  Future<Trip> update(Trip trip) async {
    final body = trip.toJson()..remove('id');

    final json = await _api.put('$_path/${trip.id}', body);

    return _parseTrip(json);
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('$_path/$id');
  }

  Trip _parseTrip(dynamic json) {
    try {
      return Trip.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (error) {
      throw BadResponseException('Trip: invalid field: $error');
    } on FormatException catch (error) {
      throw BadResponseException('Trip: invalid format: $error');
    }
  }
}
