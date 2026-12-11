import 'package:flutter/foundation.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/collection/visit.dart';

/// F5: ONE restaurant (catalogue API) joined with MY visits there
/// (collection API). The join lives in a model, not in a widget, so it
/// can be tested without a screen.
@immutable
class RestaurantWithVisits {
  const RestaurantWithVisits(this.restaurant, this.visits);

  /// Picks from [all] the visits that belong to [restaurant].
  factory RestaurantWithVisits.of(
    ReasstaransList restaurant,
    Iterable<Visit> all,
  ) => RestaurantWithVisits(restaurant, [
    for (final visit in all)
      if (visit.restaurantId == restaurant.id) visit,
  ]);

  final ReasstaransList restaurant;
  final List<Visit> visits;

  int get visitCount => visits.length;

  /// null when there are no visits (never divide by zero).
  double? get averageRating {
    if (visits.isEmpty) return null;
    final sum = visits.fold<int>(0, (total, v) => total + v.rating);
    return sum / visits.length;
  }

  Visit? get lastVisit {
    Visit? last;
    for (final visit in visits) {
      final current = last;
      if (current == null || visit.visitDate.isAfter(current.visitDate)) {
        last = visit;
      }
    }
    return last;
  }
}
