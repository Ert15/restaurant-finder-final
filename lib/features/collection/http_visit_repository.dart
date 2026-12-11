import 'package:restaurant_finder/core/api/api_client.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/json_fields.dart';
import 'package:restaurant_finder/features/collection/visit.dart';
import 'package:restaurant_finder/features/collection/visit_repository.dart';

class HttpVisitRepository implements VisitRepository {
  HttpVisitRepository(this._api, {required this.basePath});

  final ApiClient _api;

  final String basePath;

  String get _visits => '$basePath/visits';

  @override
  Future<List<Visit>> getAll() async {
    final json = await _api.get(_visits);
    if (json is! List<dynamic>) {
      throw const BadResponseException('Visit list: expected a JSON array');
    }
    try {
      return [
        for (final item in json) Visit.fromJson(asJsonMap(item, 'Visit')),
      ];
    } on FormatException catch (e) {
      throw BadResponseException('Visit: ${e.message}');
    }
  }

  @override
  Future<Visit> getById(String id) async =>
      _one(await _api.get('$_visits/$id'));

  @override
  Future<Visit> create(Visit visit) async =>
      _one(await _api.post(_visits, visit.toJson()));

  @override
  Future<Visit> update(Visit visit) async =>
      _one(await _api.put('$_visits/${visit.id}', visit.toJson()));

  @override
  Future<void> delete(String id) async {
    await _api.delete('$_visits/$id');
  }

  Visit _one(dynamic json) {
    try {
      return Visit.fromJson(asJsonMap(json, 'Visit'));
    } on FormatException catch (e) {
      throw BadResponseException('Visit: ${e.message}');
    }
  }
}
