import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/catalogue/restaurant_with_visits.dart';
import 'package:restaurant_finder/features/collection/visit.dart';

Visit visit(String restaurantId, int rating, DateTime date) => Visit(
  restaurantId: restaurantId,
  restaurantName: 'X',
  address: '',
  visitDate: date,
  amount: 1000,
  rating: rating,
  notes: '',
);

void main() {
  const sakura = ReasstaransList(id: '2', name: 'Сакура');

  test('the join keeps only the visits of THIS restaurant', () {
    final joined = RestaurantWithVisits.of(sakura, [
      visit('2', 5, DateTime(2026, 1, 1)),
      visit('1', 1, DateTime(2026, 1, 2)),
      visit('2', 3, DateTime(2026, 1, 3)),
    ]);
    expect(joined.visitCount, 2);
    expect(joined.averageRating, 4.0);
    expect(joined.lastVisit?.visitDate, DateTime(2026, 1, 3));
  });

  test('no visits: count 0, no average, no last visit', () {
    final joined = RestaurantWithVisits.of(sakura, const []);
    expect(joined.visitCount, 0);
    expect(joined.averageRating, isNull);
    expect(joined.lastVisit, isNull);
  });
}
