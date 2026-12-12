import 'package:latlong2/latlong.dart';
import 'package:restaurant_finder/features/map/geocoder.dart';

class FakeGeocoder implements Geocoder {
  FakeGeocoder({this.known = demo});

  final Map<String, LatLng> known;

  int calls = 0;

  static const Map<String, LatLng> demo = {
    'Алматы, ул. Достык 100': LatLng(43.2331, 76.9566),
    'Алматы, пр. Аль-Фараби 77': LatLng(43.2185, 76.9285),
    'Алматы, ул. Гоголя 20': LatLng(43.2573, 76.9411),
    'Алматы, ул. Жибек Жолы 50': LatLng(43.2619, 76.9453),
    'Алматы, ул. Байтурсынова 12': LatLng(43.2547, 76.9405),
    'Алматы, ул. Толе би 59': LatLng(43.2537, 76.9267),
  };

  @override
  Future<LatLng?> locate(String address) async {
    calls++;
    return known[address];
  }
}
