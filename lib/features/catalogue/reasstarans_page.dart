import 'package:flutter/foundation.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';

@immutable
class ReasstaransPage {
  const ReasstaransPage({
    required this.items,
    this.fromCache = false,
    this.savedAt,
  });

  final List<ReasstaransList> items;

  final bool fromCache;
  final DateTime? savedAt;
}
