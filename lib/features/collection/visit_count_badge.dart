import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/features/collection/collection_controller.dart';

/// Little badge with the number of visits (R18).
class VisitCountBadge extends StatelessWidget {
  const VisitCountBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // select (not watch): rebuild ONLY when the count changes, not when
    // loading / error or another field of the controller changes.
    final count = context.select<CollectionController, int>(
      (c) => c.items.length,
    );
    return Badge(
      label: Text('$count'),
      isLabelVisible: count > 0,
      child: child,
    );
  }
}
