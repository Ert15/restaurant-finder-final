import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/date_text.dart';
import 'package:restaurant_finder/core/routes.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/catalogue/restaurant_image.dart';
import 'package:restaurant_finder/features/catalogue/restaurant_with_visits.dart';
import 'package:restaurant_finder/features/collection/collection_controller.dart';
import 'package:restaurant_finder/features/collection/visit_form_args.dart';

/// Your detail screen (R19). Gets the restaurant from the route arguments.
class Detal extends StatelessWidget {
  const Detal({super.key, required this.restaurant});

  final ReasstaransList restaurant;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 240.0,
            floating: true,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: _Header(restaurant: restaurant),
            ),
          ),
          SliverToBoxAdapter(child: _Body(restaurant: restaurant)),
        ],
      ),
    );
  }
}

void _openVisitForm(BuildContext context, ReasstaransList restaurant) {
  Navigator.of(context).pushNamed(
    Routes.visitForm,
    arguments: VisitFormArgs(restaurant: restaurant),
  );
}

/// Picture, name, back arrow and the "I was here" heart.
class _Header extends StatelessWidget {
  const _Header({required this.restaurant});

  final ReasstaransList restaurant;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RestaurantImage(
          url: restaurant.imageurl,
          width: double.infinity,
          height: double.infinity,
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 15.0),
            child: Text(
              restaurant.name ?? '',
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topLeft,
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: const Color.fromRGBO(255, 255, 255, 1),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        Align(
          alignment: Alignment.topRight,
          child: IconButton(
            tooltip: 'Я был здесь',
            icon: const Icon(Icons.favorite_border_sharp),
            color: Colors.white,
            onPressed: () => _openVisitForm(context, restaurant),
          ),
        ),
      ],
    );
  }
}

/// Description, address, my visits here (F5) and the button.
class _Body extends StatelessWidget {
  const _Body({required this.restaurant});

  final ReasstaransList restaurant;

  @override
  Widget build(BuildContext context) {
    const black = Color.fromRGBO(0, 0, 0, 1);
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Описание',
            style: TextStyle(
              color: Color.fromRGBO(146, 146, 146, 1),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            restaurant.detal ?? '',
            style: const TextStyle(color: black, fontSize: 16),
          ),
          const SizedBox(height: 16),
          const Divider(height: 0),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.place),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  restaurant.address ?? '',
                  style: const TextStyle(color: black, fontSize: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _VisitsSummary(restaurant: restaurant),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openVisitForm(context, restaurant),
              icon: const Icon(Icons.add),
              label: const Text('Добавить визит'),
            ),
          ),
        ],
      ),
    );
  }
}

/// One restaurant joined with my visits there (F5).
class _VisitsSummary extends StatelessWidget {
  const _VisitsSummary({required this.restaurant});

  final ReasstaransList restaurant;

  @override
  Widget build(BuildContext context) {
    final joined = RestaurantWithVisits.of(
      restaurant,
      context.watch<CollectionController>().items,
    );
    final average = joined.averageRating;
    final last = joined.lastVisit;
    if (average == null || last == null) {
      return const Text('Вы здесь ещё не были');
    }
    return Text(
      'Мои визиты: ${joined.visitCount}'
      ' · средняя оценка ${average.toStringAsFixed(1)}'
      ' · последний: ${dateText(last.visitDate)}',
    );
  }
}
