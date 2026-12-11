import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/collection/visit.dart';

/// What we hand to the form screen: edit a [visit], or start from a [restaurant].
class VisitFormArgs {
  const VisitFormArgs({this.visit, this.restaurant});

  final Visit? visit;
  final ReasstaransList? restaurant;
}
