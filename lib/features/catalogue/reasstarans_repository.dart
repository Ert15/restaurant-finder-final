import 'package:restaurant_finder/features/catalogue/reasstarans_page.dart';

abstract interface class ReasstaransRepository {
  Future<ReasstaransPage> fetchReasstarans({String query = ''});
}
