import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/state/safe_notifier.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_repository.dart';

/// Replaces SandyqListBloc: owns loading / error / items of the catalogue (R17).
/// No BuildContext, no SnackBar, no Navigator in here.
class SandyqListController extends SafeNotifier {
  SandyqListController(this._repo);

  final ReasstaransRepository _repo;

  List<ReasstaransList> _items = const [];
  bool _loading = false;
  ApiException? _error;
  bool _fromCache = false;
  DateTime? _savedAt;
  String _query = '';

  // Fast typing starts several requests; only the LAST may change the screen.
  int _lastRequest = 0;

  List<ReasstaransList> get items => _items;
  bool get loading => _loading;
  ApiException? get error => _error;
  bool get fromCache => _fromCache;
  DateTime? get savedAt => _savedAt;

  /// Was FetchReasstarans in the old bloc.
  Future<void> load() async {
    final id = ++_lastRequest;
    _loading = true;
    _error = null;
    safeNotify();
    try {
      final page = await _repo.fetchReasstarans(query: _query);
      if (id != _lastRequest) return;
      _items = page.items;
      _fromCache = page.fromCache;
      _savedAt = page.savedAt;
    } on ApiException catch (e) {
      if (id != _lastRequest) return;
      _error = e;
    }
    _loading = false;
    safeNotify();
  }

  /// Was Searchrestaurant in the old bloc. As before, a search needs more
  /// than 2 letters; a shorter text means "show everything".
  Future<void> search(String text) async {
    final clean = text.trim();
    final effective = clean.length > 2 ? clean : '';
    if (effective == _query) return;
    _query = effective;
    await load();
  }
}
