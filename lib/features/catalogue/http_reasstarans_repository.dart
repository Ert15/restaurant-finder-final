import 'dart:convert';
import 'dart:io';

import 'package:restaurant_finder/core/api/api_client.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/json_fields.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_page.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_repository.dart';

/// The real catalogue: your Sandyq API (replaces the old PostRepository).
/// The answer looks like {"data": [ {id, name, description, address, images:[{path}]} ]}.
class HttpReasstaransRepository implements ReasstaransRepository {
  HttpReasstaransRepository(this._api, this._cacheDir, {required this.path});

  final ApiClient _api;

  /// Folder for the cache file (documents folder in the app, a temp one in tests).
  final Future<Directory> Function() _cacheDir;

  /// e.g. "/api/items"
  final String path;

  /// Name of the query parameter the API uses for searching.
  /// CHECK IT IN POSTMAN and change it here if your API uses another one.
  static const String searchParam = 'search';
  static const String _cacheFile = 'restaurants_cache.json';

  @override
  Future<ReasstaransPage> fetchReasstarans({String query = ''}) async {
    final text = query.trim();
    try {
      final json = await _api.get(
        path,
        query: {if (text.isNotEmpty) searchParam: text},
      );
      final items = _parse(json);
      if (text.isEmpty) await _writeCache(items);
      return ReasstaransPage(items: items);
    } on NotFoundException {
      return const ReasstaransPage(items: []); // nothing found is not an error
    } on NoConnectionException {
      if (text.isNotEmpty) rethrow;
      final cached = await _readCache();
      if (cached == null) rethrow; // honest offline view
      return cached;
    }
  }

  List<ReasstaransList> _parse(dynamic json) {
    final data = json is Map<String, dynamic> ? json['data'] : null;
    if (data is! List<dynamic>) {
      throw const BadResponseException('Ошибка в структуре данных');
    }
    try {
      return [
        for (final item in data)
          ReasstaransList.fromJson(asJsonMap(item, 'Restaurant')),
      ];
    } on FormatException catch (e) {
      throw BadResponseException('Restaurant: ${e.message}');
    }
  }

  Future<void> _writeCache(List<ReasstaransList> items) async {
    final dir = await _cacheDir();
    final data = {
      'savedAt': DateTime.now().toIso8601String(),
      'items': items.map((r) => r.toJson()).toList(),
    };
    await File('${dir.path}/$_cacheFile').writeAsString(jsonEncode(data));
  }

  Future<ReasstaransPage?> _readCache() async {
    final dir = await _cacheDir();
    final file = File('${dir.path}/$_cacheFile');
    if (!await file.exists()) return null;
    try {
      final data = asJsonMap(jsonDecode(await file.readAsString()), 'Cache');
      final list = requiredField<List<dynamic>>(data, 'items');
      return ReasstaransPage(
        items: [
          for (final e in list)
            ReasstaransList.fromJson(asJsonMap(e, 'Restaurant')),
        ],
        fromCache: true,
        savedAt: dateField(data, 'savedAt'),
      );
    } on FormatException {
      return null; // a broken cache file = no cache
    }
  }
}
