import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';

void main() {
  final validJson = <String, dynamic>{
    'id': 5,
    'name': 'Сакура',
    'description': 'Суши',
    'address': 'Алматы',
    'images': [
      {'path': 'https://example.com/a.jpg'},
    ],
  };

  test('fromJson reads the nested images and a numeric id', () {
    final r = ReasstaransList.fromJson(validJson);
    expect(r.id, '5');
    expect(r.imageurl, 'https://example.com/a.jpg');
    expect(r.detal, 'Суши');
  });

  test('missing fields get the same fallbacks as your original code', () {
    final r = ReasstaransList.fromJson({'id': '1'});
    expect(r.name, 'Неизвестное название');
    expect(r.detal, 'Нет описания');
    expect(r.imageurl, isNull); // no more crash on json["images"][0]
  });

  test('a wrong type throws FormatException naming the field', () {
    expect(
      () => ReasstaransList.fromJson({...validJson, 'name': 42}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('name'),
        ),
      ),
    );
  });
}
