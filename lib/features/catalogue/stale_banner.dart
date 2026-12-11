import 'package:flutter/material.dart';

/// "You are looking at old saved data" (R30).
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.savedAt});

  final DateTime? savedAt;

  String _age(DateTime saved) {
    final diff = DateTime.now().difference(saved);
    if (diff.inMinutes < 1) return 'только что';
    if (diff.inMinutes < 60) return '${diff.inMinutes} мин назад';
    if (diff.inHours < 24) return '${diff.inHours} ч назад';
    return '${diff.inDays} дн назад';
  }

  @override
  Widget build(BuildContext context) {
    final saved = savedAt;
    final when = saved == null ? '' : ' (сохранено: ${_age(saved)})';
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text('Нет сети - показаны сохранённые данные$when'),
    );
  }
}
