import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/date_text.dart';
import 'package:restaurant_finder/core/widgets/error_message.dart';
import 'package:restaurant_finder/features/collection/collection_controller.dart';
import 'package:restaurant_finder/features/collection/visit.dart';
import 'package:restaurant_finder/features/collection/visit_form_args.dart';

/// Create AND edit in one screen (R24, R25).
class VisitFormScreen extends StatefulWidget {
  const VisitFormScreen({super.key, required this.args});

  final VisitFormArgs args;

  @override
  State<VisitFormScreen> createState() => _VisitFormScreenState();
}

class _VisitFormScreenState extends State<VisitFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers live in State and are disposed below.
  late final TextEditingController _name;
  late final TextEditingController _date;
  late final TextEditingController _amount;
  late final TextEditingController _notes;

  String _restaurantId = '';
  String _address = '';
  DateTime? _visitDate;
  int _rating = 3;
  bool _dirty = false; // did the user change anything?
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final visit = widget.args.visit;
    final restaurant = widget.args.restaurant;
    _restaurantId = visit?.restaurantId ?? restaurant?.id ?? '';
    _address = visit?.address ?? restaurant?.address ?? '';
    _visitDate = visit?.visitDate;
    _rating = visit?.rating ?? 3;
    _name = TextEditingController(
      text: visit?.restaurantName ?? restaurant?.name ?? '',
    );
    _date = TextEditingController(
      text: _visitDate == null ? '' : dateText(_visitDate ?? DateTime.now()),
    );
    _amount = TextEditingController(
      text: visit == null ? '' : visit.amount.toStringAsFixed(0),
    );
    _notes = TextEditingController(text: visit?.notes ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _date.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now, // a visit cannot be in the future
    );
    if (picked == null) return; // user pressed Cancel
    setState(() {
      _visitDate = picked;
      _date.text = dateText(picked);
      _dirty = true;
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final date = _visitDate;
    if (date == null) return;

    final controller = context.read<CollectionController>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final draft = Visit(
      id: widget.args.visit?.id,
      restaurantId: _restaurantId,
      restaurantName: _name.text.trim(),
      address: _address,
      visitDate: date,
      amount: double.tryParse(_amount.text.trim()) ?? 0,
      rating: _rating,
      notes: _notes.text.trim(),
    );

    setState(() => _saving = true);
    try {
      final saved = await controller.save(draft);
      if (!mounted) return;
      navigator.pop(saved); // Save NEVER asks "discard?"
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(messageFor(e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _askDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Отменить изменения?'),
        content: const Text('Введённые данные будут потеряны.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Продолжить'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Отменить'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  List<Widget> _fields() => [
    TextFormField(
      controller: _name,
      decoration: const InputDecoration(labelText: 'Ресторан'),
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? 'Введите название' : null,
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _date,
      readOnly: true,
      decoration: const InputDecoration(
        labelText: 'Дата визита',
        suffixIcon: Icon(Icons.calendar_today),
      ),
      onTap: _pickDate,
      validator: (v) => (v == null || v.isEmpty) ? 'Выберите дату' : null,
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _amount,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Сумма чека (₸)'),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (v) {
        final value = double.tryParse((v ?? '').trim());
        if (value == null) return 'Введите число';
        if (value < 0) return 'Сумма не может быть отрицательной';
        return null;
      },
    ),
    const SizedBox(height: 12),
    DropdownButtonFormField<int>(
      initialValue: _rating,
      decoration: const InputDecoration(labelText: 'Оценка'),
      items: [
        for (var i = 1; i <= 5; i++)
          DropdownMenuItem(value: i, child: Text('$i / 5')),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _rating = value);
        _markDirty();
      },
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _notes,
      maxLines: 3,
      textInputAction: TextInputAction.done,
      decoration: const InputDecoration(labelText: 'Заметки'),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
  ];

  Widget _saveButton() => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: _saving ? null : _save,
      child: _saving
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Сохранить'),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.args.visit != null;

    // A clean form closes at once. A dirty form asks first.
    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        unawaited(_askDiscard());
      },
      child: Scaffold(
        appBar: AppBar(title: Text(isEdit ? 'Изменить визит' : 'Новый визит')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: _markDirty,
            child: Column(
              children: [
                ..._fields(),
                const SizedBox(height: 24),
                _saveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
