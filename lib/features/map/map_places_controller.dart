import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:restaurant_finder/core/storage/state/safe_notifier.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/map/geocoder.dart';

@immutable
class MapPlace {
  const MapPlace({
    required this.restaurant,
    required this.point,
    required this.exact,
  });

  final ReasstaransList restaurant;
  final LatLng point;

  /// false: the address was not found, the point is only a placeholder.
  final bool exact;
}

class MapPlacesController extends SafeNotifier {
  MapPlacesController(this._geocoder);

  static const LatLng almaty = LatLng(43.2389, 76.8897);
  static const int maxPlaces = 30;
  static const String _noAddress = 'Неизвестный адрес';

  final Geocoder _geocoder;
  final Map<String, LatLng?> _cache = {};

  List<MapPlace> _places = const [];
  bool _loading = false;
  int _lastRun = 0;

  List<MapPlace> get places => _places;
  bool get loading => _loading;

  Future<void> show(List<ReasstaransList> restaurants) async {
    final run = ++_lastRun;
    _loading = true;
    _places = const [];
    safeNotify();

    final shown = restaurants.take(maxPlaces).toList();
    final result = <MapPlace>[];
    for (var i = 0; i < shown.length; i++) {
      final found = await _find(shown[i].address);
      if (run != _lastRun) return;
      result.add(
        MapPlace(
          restaurant: shown[i],
          point: found ?? _placeholder(i),
          exact: found != null,
        ),
      );
      _places = List.unmodifiable(result);
      safeNotify();
    }
    _loading = false;
    safeNotify();
  }

  Future<LatLng?> _find(String? address) async {
    final clean = address?.trim() ?? '';
    if (clean.isEmpty || clean == _noAddress) return null;
    if (_cache.containsKey(clean)) return _cache[clean];
    final point = await _geocoder.locate(clean);
    _cache[clean] = point;
    return point;
  }

  LatLng _placeholder(int index) =>
      LatLng(almaty.latitude + index * 0.005, almaty.longitude + index * 0.005);
}
