import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/date_text.dart';
import 'package:restaurant_finder/core/routes.dart';
import 'package:restaurant_finder/core/widgets/error_message.dart';
import 'package:restaurant_finder/core/widgets/list_state_view.dart';
import 'package:restaurant_finder/features/collection/collection_controller.dart';
import 'package:restaurant_finder/features/collection/visit.dart';
import 'package:restaurant_finder/features/collection/visit_form_args.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  Future<void> _openForm(BuildContext context, {Visit? visit}) async {
    final saved = await Navigator.of(context).pushNamed<Visit>(
      Routes.visitForm,
      arguments: VisitFormArgs(visit: visit),
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Сохранено: ${saved.restaurantName}')),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Visit visit) async {
    final controller = context.read<CollectionController>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить визит?'),
        content: Text('${visit.restaurantName} будет удалён.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    final id = visit.id;
    if (yes != true || id == null) return;
    try {
      await controller.delete(id);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(messageFor(e))));
    }
  }

  Widget _visitTile(BuildContext context, Visit visit) {
    return ListTile(
      leading: Icon(
        visit.isGreat ? Icons.favorite : Icons.restaurant,
        color: const Color.fromRGBO(210, 49, 49, 1),
      ),
      title: Text(visit.restaurantName),
      subtitle: Text(
        '${dateText(visit.visitDate)} · ${visit.amount.toStringAsFixed(0)} ₸ · '
        '${visit.rating}/5',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'edit') unawaited(_openForm(context, visit: visit));
          if (value == 'delete') unawaited(_confirmDelete(context, visit));
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'edit', child: Text('Изменить')),
          PopupMenuItem(value: 'delete', child: Text('Удалить')),
        ],
      ),
      onTap: () => _openForm(context, visit: visit),
    );
  }

  Widget _visitList(BuildContext context, CollectionController controller) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 440,
              mainAxisExtent: 180,
            ),
            itemCount: controller.items.length,
            itemBuilder: (context, index) =>
                Card(child: _visitTile(context, controller.items[index])),
          );
        }
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: controller.items.length,
          itemBuilder: (context, index) =>
              _visitTile(context, controller.items[index]),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CollectionController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Мои визиты')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListStateView(
        loading: c.loading,
        // With saved visits on screen the error becomes a banner (F9).
        error: c.items.isEmpty ? c.error : null,
        isEmpty: c.items.isEmpty,
        emptyText: 'Пока нет визитов.',
        emptyActionLabel: 'Добавить визит',
        onEmptyAction: () => unawaited(_openForm(context)),
        onRetry: () => c.load(),
        builder: (context) => Column(
          children: [
            if (c.error case final problem?)
              _OfflineBanner(error: problem, onRetry: () => c.load()),
            Expanded(
              child: RefreshIndicator(
                onRefresh: c.load,
                child: _visitList(context, c),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The visits on screen are the last ones we got; the reload failed (F9).
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text('Показаны сохранённые визиты. ${messageFor(error)}'),
          ),
          TextButton(onPressed: onRetry, child: const Text('Повторить')),
        ],
      ),
    );
  }
}
