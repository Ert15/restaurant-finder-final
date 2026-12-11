import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/features/collection/visit.dart';
import 'package:restaurant_finder/features/collection/visit_repository.dart';

/// In-memory fake. Deterministic, can fail on demand (R7).
class FakeVisitRepository implements VisitRepository {
  FakeVisitRepository({List<Visit>? seed, this.delay = Duration.zero})
    : _items = List<Visit>.of(seed ?? defaultSeed);

  final Duration delay;
  final List<Visit> _items;
  int _nextId = 100;

  /// Set this and every call throws it. Null = works again.
  ApiException? failWith;

  static final List<Visit> defaultSeed = [
    Visit(
      id: '1',
      restaurantId: '1',
      restaurantName: 'Бешбармак Хаус',
      address: 'Алматы, ул. Достык 100',
      visitDate: DateTime(2026, 11, 3),
      amount: 12000,
      rating: 5,
      notes: 'Очень вкусно',
    ),
    Visit(
      id: '2',
      restaurantId: '2',
      restaurantName: 'Сакура',
      address: 'Алматы, пр. Аль-Фараби 77',
      visitDate: DateTime(2026, 10, 15),
      amount: 8000,
      rating: 3,
      notes: 'Долго ждали',
    ),
  ];

  Future<void> _step() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    final problem = failWith;
    if (problem != null) throw problem;
  }

  @override
  Future<List<Visit>> getAll() async {
    await _step();
    return List<Visit>.of(_items);
  }

  @override
  Future<Visit> getById(String id) async {
    await _step();
    final index = _items.indexWhere((v) => v.id == id);
    if (index == -1) throw const NotFoundException();
    return _items[index];
  }

  @override
  Future<Visit> create(Visit visit) async {
    await _step();
    final saved = visit.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<Visit> update(Visit visit) async {
    await _step();
    final index = _items.indexWhere((v) => v.id == visit.id);
    if (index == -1) throw const NotFoundException();
    _items[index] = visit;
    return visit;
  }

  @override
  Future<void> delete(String id) async {
    await _step();
    final index = _items.indexWhere((v) => v.id == id);
    if (index == -1) throw const NotFoundException();
    _items.removeAt(index);
  }
}
