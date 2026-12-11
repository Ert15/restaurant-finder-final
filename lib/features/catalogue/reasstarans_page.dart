import 'package:flutter/foundation.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';

/// What the repository returns: the list + "is it an old saved copy?".
@immutable
class ReasstaransPage {
  const ReasstaransPage({
    required this.items,
    this.fromCache = false,
    this.savedAt,
  });

  final List<ReasstaransList> items;

  /// true only when we were offline and show the saved copy (R30).
  final bool fromCache;
  final DateTime? savedAt;
}
