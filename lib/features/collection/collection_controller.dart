import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/state/safe_notifier.dart';
import 'package:restaurant_finder/features/collection/visit.dart';
import 'package:restaurant_finder/features/collection/visit_repository.dart';

/// Owns loading / error / items of "My visits" (R17).
/// The list always reflects what the SERVER answered, never a local guess (R23).
class CollectionController extends SafeNotifier {
  CollectionController(this._repo);

  final VisitRepository _repo;

  List<Visit> _items = const [];
  bool _loading = false;
  ApiException? _error;

  List<Visit> get items => _items;
  bool get loading => _loading;
  ApiException? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    safeNotify();
    try {
      _items = await _repo.getAll();
    } on ApiException catch (e) {
      _error = e;
    }
    _loading = false;
    safeNotify();
  }

  /// Create (no id yet) or update. Throws ApiException - the screen shows it.
  Future<Visit> save(Visit visit) async {
    final isNew = visit.id == null;
    final saved = isNew ? await _repo.create(visit) : await _repo.update(visit);
    _items = isNew
        ? [..._items, saved]
        : [for (final v in _items) v.id == saved.id ? saved : v];
    safeNotify();
    return saved;
  }

  /// The item disappears only AFTER the server said OK.
  Future<void> delete(String id) async {
    await _repo.delete(id);
    _items = _items.where((v) => v.id != id).toList();
    safeNotify();
  }
}
