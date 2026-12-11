import 'package:restaurant_finder/features/collection/visit.dart';

/// Full CRUD contract for "my visits" (R7, R8).
abstract interface class VisitRepository {
  Future<List<Visit>> getAll();
  Future<Visit> getById(String id);
  Future<Visit> create(Visit visit);
  Future<Visit> update(Visit visit);
  Future<void> delete(String id);
}
