import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/routes.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/catalogue/restaurant_image.dart';
import 'package:restaurant_finder/features/catalogue/restaurant_with_visits.dart';
import 'package:restaurant_finder/features/collection/collection_controller.dart';
import 'package:restaurant_finder/features/collection/visit.dart';
import 'package:restaurant_finder/features/collection/visit_form_args.dart';

/// Your original list of restaurant cards (R20, R21).
/// One column on a phone, a grid when the screen is >= 600 px wide (R29).
class Tapew extends StatelessWidget {
  const Tapew({super.key, required this.users});

  final List<ReasstaransList> users;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 420,
              mainAxisExtent: 440,
            ),
            itemCount: users.length,
            itemBuilder: (context, i) => _RestaurantCard(restaurant: users[i]),
          );
        }
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: users.length,
          itemBuilder: (context, i) => _RestaurantCard(restaurant: users[i]),
        );
      },
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({required this.restaurant});

  final ReasstaransList restaurant;

  @override
  Widget build(BuildContext context) {
    // select: this card rebuilds only when the visits list is replaced.
    final visits = context.select<CollectionController, List<Visit>>(
      (c) => c.items,
    );
    final joined = RestaurantWithVisits.of(restaurant, visits);
    return Card(
      key: ValueKey(restaurant.id), // stable identity (R20)
      color: const Color.fromRGBO(254, 254, 254, 1),
      elevation: 10,
      margin: const EdgeInsets.all(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        splashColor: Colors.blue.withAlpha(30),
        onTap: () => Navigator.of(
          context,
        ).pushNamed(Routes.detal, arguments: restaurant),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RestaurantImage(
              url: restaurant.imageurl,
              width: double.infinity,
              height: 200,
            ),
            const SizedBox(height: 10),
            _CardText(restaurant: restaurant, visitCount: joined.visitCount),
          ],
        ),
      ),
    );
  }
}

/// The text under the picture: name + "I was here" button, description,
/// address and how many times I have been there (F5).
class _CardText extends StatelessWidget {
  const _CardText({required this.restaurant, required this.visitCount});

  final ReasstaransList restaurant;
  final int visitCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  restaurant.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // The old "like" heart became "add a visit" (R9).
              IconButton(
                tooltip: 'Я был здесь',
                onPressed: () => Navigator.of(context).pushNamed(
                  Routes.visitForm,
                  arguments: VisitFormArgs(restaurant: restaurant),
                ),
                icon: const Icon(Icons.favorite_border_sharp),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            restaurant.detal ?? '',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 5),
          Text(
            restaurant.address ?? '',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          if (visitCount > 0) ...[
            const SizedBox(height: 5),
            Text(
              'Мои визиты: $visitCount',
              style: const TextStyle(
                fontSize: 14,
                color: Color.fromRGBO(210, 49, 49, 1),
              ),
            ),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
