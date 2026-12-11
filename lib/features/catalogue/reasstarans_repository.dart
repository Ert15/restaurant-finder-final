import 'package:restaurant_finder/features/catalogue/reasstarans_page.dart';

/// The contract (R7). Screens and the controller only know THIS.
abstract interface class ReasstaransRepository {
  /// [query] goes to the API itself (server-side search, R22).
  Future<ReasstaransPage> fetchReasstarans({String query = ''});
}
