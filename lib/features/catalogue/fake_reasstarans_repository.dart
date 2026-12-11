import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_image.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_page.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_repository.dart';

/// Deterministic fake, no network. Can fail on demand (R7).
/// Used with --dart-define=USE_FAKES=true and in tests.
class FakeReasstaransRepository implements ReasstaransRepository {
  FakeReasstaransRepository({this.delay = Duration.zero});

  final Duration delay;

  /// Set this and the next calls throw it. Null = works again.
  ApiException? failWith;

  /// true -> the answer is marked as an old saved copy.
  bool pretendOffline = false;

  static const List<ReasstaransList> data = [
    ReasstaransList(
      id: '1',
      images: [
        ReasstaransImage(path: 'https://picsum.photos/seed/beshbarmak/800/400'),
      ],
      name: 'Бешбармак Хаус',
      detal: 'Национальная кухня: бешбармак, баурсаки, шубат.',
      address: 'Алматы, ул. Достык 100',
    ),
    ReasstaransList(
      id: '2',
      images: [
        ReasstaransImage(path: 'https://picsum.photos/seed/sakura/800/400'),
      ],
      name: 'Сакура',
      detal: 'Суши, роллы и рамен в центре города.',
      address: 'Алматы, пр. Аль-Фараби 77',
    ),
    ReasstaransList(
      id: '3',
      images: [
        ReasstaransImage(path: 'https://picsum.photos/seed/trattoria/800/400'),
      ],
      name: 'Траттория',
      detal: 'Итальянская паста и пицца из дровяной печи.',
      address: 'Алматы, ул. Гоголя 20',
    ),
    ReasstaransList(
      id: '4',
      images: [
        ReasstaransImage(path: 'https://picsum.photos/seed/grill/800/400'),
      ],
      name: 'Гриль у Арбата',
      detal: 'Шашлык, люля и овощи на углях.',
      address: 'Алматы, ул. Жибек Жолы 50',
    ),
    ReasstaransList(
      id: '5',
      images: [
        ReasstaransImage(path: 'https://picsum.photos/seed/coffee/800/400'),
      ],
      name: 'Кофейня Утро',
      detal: 'Завтраки, выпечка и кофе всю неделю.',
      address: 'Алматы, ул. Байтурсынова 12',
    ),
    ReasstaransList(
      id: '6',
      images: [
        ReasstaransImage(path: 'https://picsum.photos/seed/nan/800/400'),
      ],
      name: 'Нан и Чай',
      detal: 'Лагман, самса и чай в уютном зале.',
      address: 'Алматы, ул. Толе би 59',
    ),
  ];

  @override
  Future<ReasstaransPage> fetchReasstarans({String query = ''}) async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    final problem = failWith;
    if (problem != null) throw problem;

    final text = query.trim().toLowerCase();
    final items = data.where((r) {
      final name = (r.name ?? '').toLowerCase();
      return text.isEmpty || name.contains(text);
    }).toList();

    return ReasstaransPage(
      items: items,
      fromCache: pretendOffline,
      savedAt: pretendOffline
          ? DateTime.now().subtract(const Duration(hours: 2))
          : null,
    );
  }
}
