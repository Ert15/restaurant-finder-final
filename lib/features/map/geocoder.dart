import 'dart:async';

import 'package:geocoding/geocoding.dart' as geo;
import 'package:latlong2/latlong.dart';

abstract interface class Geocoder {
  Future<LatLng?> locate(String address);
}

class PlatformGeocoder implements Geocoder {
  const PlatformGeocoder();

  @override
  Future<LatLng?> locate(String address) async {
    try {
      final found = await geo
          .locationFromAddress('$address, Казахстан')
          .timeout(const Duration(seconds: 5));
      if (found.isEmpty) return null;
      return LatLng(found.first.latitude, found.first.longitude);
    } on Exception {
      return null;
    }
  }
}
