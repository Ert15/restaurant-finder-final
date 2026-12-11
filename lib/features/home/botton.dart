import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/features/catalogue/tape.dart';
import 'package:restaurant_finder/features/collection/collection_screen.dart';
import 'package:restaurant_finder/features/collection/visit_count_badge.dart';
import 'package:restaurant_finder/features/settings/settings_controller.dart';
import 'package:restaurant_finder/features/settings/settings_screen.dart';

/// Your `Botton` shell with the bottom bar. The Map tab is gone,
/// "Like" became "Мои визиты", "Profil" became settings + profile.
class Botton extends StatefulWidget {
  const Botton({super.key});

  @override
  State<Botton> createState() => _BottonState();
}

class _BottonState extends State<Botton> {
  // The start tab comes from the saved settings (R32).
  late int _index = context.read<SettingsController>().startTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [Tape(), CollectionScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: const Color.fromRGBO(210, 49, 49, 1),
        unselectedItemColor: Colors.black,
        backgroundColor: const Color.fromRGBO(152, 41, 41, 1),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: VisitCountBadge(child: Icon(Icons.favorite)),
            label: 'Визиты',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
