import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/widgets/list_state_view.dart';
import 'package:restaurant_finder/features/catalogue/sandyq_list_controller.dart';
import 'package:restaurant_finder/features/catalogue/stale_banner.dart';
import 'package:restaurant_finder/features/catalogue/tapew.dart';

/// Your "Tape" screen: search + the list of restaurants.
class Tape extends StatefulWidget {
  const Tape({super.key});

  @override
  State<Tape> createState() => _TapeState();
}

class _TapeState extends State<Tape> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  // Wait until the user stops typing for 400 ms, then ask the API (R22).
  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      unawaited(context.read<SandyqListController>().search(text));
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    unawaited(context.read<SandyqListController>().search(''));
  }

  Widget _searchField() => Padding(
    padding: const EdgeInsets.only(left: 10, right: 10),
    child: Stack(
      alignment: Alignment.centerLeft,
      children: [
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          style: const TextStyle(
            color: Color.fromRGBO(0, 0, 0, 1),
            fontSize: 16.0,
            fontWeight: FontWeight.w300,
          ),
          decoration: const InputDecoration(
            hintText: 'Поиск',
            hintStyle: TextStyle(
              color: Color.fromRGBO(167, 166, 166, 1),
              fontSize: 16.0,
              fontWeight: FontWeight.w300,
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 14),
            filled: true,
            fillColor: Color.fromARGB(255, 255, 255, 255),
          ),
          onChanged: _onChanged,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
        ),
        const Icon(Icons.search, color: Color.fromRGBO(195, 195, 195, 1)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SandyqListController>();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 10.0,
        automaticallyImplyLeading: false,
        backgroundColor: const Color.fromARGB(255, 250, 249, 249),
      ),
      body: Column(
        children: [
          _searchField(),
          if (c.fromCache) StaleBanner(savedAt: c.savedAt),
          Expanded(
            child: ListStateView(
              loading: c.loading,
              error: c.error,
              isEmpty: c.items.isEmpty,
              emptyText: 'Рестораны не найдены.',
              emptyActionLabel: 'Сбросить поиск',
              onEmptyAction: _clearSearch,
              onRetry: () => c.load(),
              builder: (context) => RefreshIndicator(
                onRefresh: c.load,
                child: Tapew(users: c.items),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
