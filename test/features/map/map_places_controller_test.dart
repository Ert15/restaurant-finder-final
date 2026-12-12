import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:restaurant_finder/features/catalogue/fake_reasstarans_repository.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/map/fake_geocoder.dart';
import 'package:restaurant_finder/features/map/map_places_controller.dart';

void main() {
  const found = LatLng(43.25, 76.95);

  test('a found address gives an exact place', () async {
    final c = MapPlacesController(
      FakeGeocoder(known: {'Алматы, ул. Достык 100': found}),
    );
    await c.show([FakeReasstaransRepository.data.first]);
    expect(c.places.single.point, found);
    expect(c.places.single.exact, isTrue);
    expect(c.loading, isFalse);
  });

  test('an unknown address gets a placeholder near Almaty', () async {
    final c = MapPlacesController(FakeGeocoder(known: const {}));
    await c.show([FakeReasstaransRepository.data.first]);
    expect(c.places.single.exact, isFalse);
    expect(c.places.single.point, MapPlacesController.almaty);
  });

  test('"Неизвестный адрес" is not sent to the geocoder', () async {
    final geocoder = FakeGeocoder();
    final c = MapPlacesController(geocoder);
    await c.show(const [
      ReasstaransList(
        id: '9',
        name: 'Без адреса',
        address: 'Неизвестный адрес',
      ),
      ReasstaransList(id: '10', name: 'Пусто'),
    ]);
    expect(geocoder.calls, 0);
    expect(c.places.length, 2);
    expect(c.places.every((p) => !p.exact), isTrue);
  });

  test('the same address is geocoded once', () async {
    final geocoder = FakeGeocoder();
    final c = MapPlacesController(geocoder);
    final first = FakeReasstaransRepository.data.first;
    await c.show([first]);
    await c.show([first]);
    expect(geocoder.calls, 1);
  });

  test('no more than maxPlaces places are shown', () async {
    final c = MapPlacesController(FakeGeocoder(known: const {}));
    await c.show([
      for (var i = 0; i < 40; i++)
        ReasstaransList(id: '$i', name: 'R$i', address: 'Адрес $i'),
    ]);
    expect(c.places.length, MapPlacesController.maxPlaces);
  });

  test('the demo geocoder knows every fake restaurant', () async {
    final c = MapPlacesController(FakeGeocoder());
    await c.show(FakeReasstaransRepository.data);
    expect(c.places.every((p) => p.exact), isTrue);
  });
}
