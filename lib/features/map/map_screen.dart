import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/routes.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/catalogue/restaurant_image.dart';
import 'package:restaurant_finder/features/catalogue/sandyq_list_controller.dart';
import 'package:restaurant_finder/features/map/geocoder.dart';
import 'package:restaurant_finder/features/map/map_places_controller.dart';

const Color _red = Color.fromRGBO(210, 49, 49, 1);

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _map = MapController();
  late final MapPlacesController _places = MapPlacesController(
    context.read<Geocoder>(),
  );

  List<ReasstaransList>? _shownItems;
  MapPlace? _selected;

  @override
  void dispose() {
    _places.dispose();
    _map.dispose();
    super.dispose();
  }

  void _syncWith(List<ReasstaransList> items) {
    if (identical(items, _shownItems)) return;
    _shownItems = items;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _selected = null;
      _places.show(items);
    });
  }

  void _fitAll() {
    final points = [for (final p in _places.places) p.point];
    if (points.isEmpty) return;
    if (points.length == 1) {
      _map.move(points.first, 15);
      return;
    }
    _map.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.fromLTRB(60, 100, 60, 180),
        maxZoom: 16,
      ),
    );
  }

  void _zoom(double delta) {
    final camera = _map.camera;
    _map.move(camera.center, camera.zoom + delta);
  }

  @override
  Widget build(BuildContext context) {
    _syncWith(context.watch<SandyqListController>().items);

    return Scaffold(
      body: ListenableBuilder(
        listenable: _places,
        builder: (context, _) {
          final selected = _selected;
          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: MapPlacesController.almaty,
                  initialZoom: 12,
                  onTap: (_, _) => setState(() => _selected = null),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.er15.restaurantfinder',
                  ),
                  MarkerLayer(
                    markers: [
                      for (final place in _places.places)
                        Marker(
                          point: place.point,
                          width: 48,
                          height: 56,
                          alignment: Alignment.topCenter,
                          child: GestureDetector(
                            onTap: () => setState(() => _selected = place),
                            child: _Pin(
                              active: place == selected,
                              exact: place.exact,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const RichAttributionWidget(
                    alignment: AttributionAlignment.bottomLeft,
                    attributions: [
                      TextSourceAttribution('© OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              if (_places.loading)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(child: LinearProgressIndicator(color: _red)),
                ),
              Positioned(
                right: 16,
                top: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      children: [
                        _RoundButton(
                          icon: Icons.add,
                          tooltip: 'Приблизить',
                          onPressed: () => _zoom(1),
                        ),
                        const SizedBox(height: 8),
                        _RoundButton(
                          icon: Icons.remove,
                          tooltip: 'Отдалить',
                          onPressed: () => _zoom(-1),
                        ),
                        const SizedBox(height: 8),
                        _RoundButton(
                          icon: Icons.zoom_out_map,
                          tooltip: 'Показать все рестораны',
                          onPressed: _fitAll,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (selected != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: _PlaceCard(
                    place: selected,
                    onOpen: () => Navigator.of(
                      context,
                    ).pushNamed(Routes.detal, arguments: selected.restaurant),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.active, required this.exact});

  final bool active;
  final bool exact;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.location_on,
      size: active ? 52 : 40,
      color: exact ? _red : Colors.grey,
      shadows: const [Shadow(blurRadius: 6, color: Colors.black38)],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(icon, color: Colors.black87),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.onOpen});

  final MapPlace place;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final restaurant = place.restaurant;
    return Card(
      elevation: 6,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Row(
          children: [
            RestaurantImage(url: restaurant.imageurl, width: 96, height: 96),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name ?? 'Ресторан',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      restaurant.address ?? 'Адрес не указан',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!place.exact)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'Точка примерная: адрес не найден',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
