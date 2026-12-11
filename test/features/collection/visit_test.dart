import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_finder/features/collection/visit.dart';

void main() {
  final validJson = <String, dynamic>{
    'id': '7',
    'restaurantId': '1',
    'restaurantName': 'Бешбармак Хаус',
    'address': 'Алматы',
    'visitDate': '2026-11-03T00:00:00.000',
    'amount': 12000,
    'rating': 5,
    'notes': 'Вкусно',
  };

  test('fromJson reads a valid object (int amount is accepted)', () {
    final visit = Visit.fromJson(validJson);
    expect(visit.id, '7');
    expect(visit.amount, 12000.0);
    expect(visit.isGreat, isTrue);
  });

  test('fromJson throws FormatException naming the field on a wrong type', () {
    final broken = {...validJson, 'rating': 'five'};
    expect(
      () => Visit.fromJson(broken),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('rating'),
        ),
      ),
    );
  });

  test('toJson does not send an id for a new visit', () {
    final visit = Visit.fromJson(validJson).copyWith(rating: 3);
    expect(visit.isGreat, isFalse);
    final draft = Visit(
      restaurantId: '1',
      restaurantName: 'X',
      address: '',
      visitDate: DateTime(2026, 1, 1),
      amount: 1,
      rating: 3,
      notes: '',
    );
    expect(draft.toJson().containsKey('id'), isFalse);
  });
}
