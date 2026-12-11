import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/routes.dart';
import 'package:restaurant_finder/features/auth/auth_controller.dart';
import 'package:restaurant_finder/features/settings/photo_outcome.dart';
import 'package:restaurant_finder/features/settings/photo_service.dart';
import 'package:restaurant_finder/features/settings/settings_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PhotoService _photoService = PhotoService();
  bool _photoBusy = false;

  Future<void> _changePhoto() async {
    if (_photoBusy) return;
    final settings = context.read<SettingsController>();
    setState(() => _photoBusy = true);
    final (outcome, path) = await _photoService.takePhoto();
    if (!mounted) return;
    setState(() => _photoBusy = false);

    switch (outcome) {
      case PhotoOutcome.saved:
        if (path != null) await settings.setPhotoPath(path);
      case PhotoOutcome.cancelled:
        break; // nothing to do
      case PhotoOutcome.denied:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Для фото нужен доступ к камере.')),
        );
      case PhotoOutcome.permanentlyDenied:
        await _askOpenSettings();
    }
  }

  Future<void> _askOpenSettings() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Камера заблокирована'),
        content: const Text(
          'Разрешите камеру для приложения в настройках телефона.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Открыть настройки'),
          ),
        ],
      ),
    );
    if (open == true) await openAppSettings();
  }

  Future<void> _signOut() async {
    final auth = context.read<AuthController>();
    final navigator = Navigator.of(context);
    await auth.logout();
    unawaited(
      navigator.pushNamedAndRemoveUntil(Routes.login, (route) => false),
    );
  }

  List<Widget> _photoSection(String? photo) => [
    const SizedBox(height: 16),
    Center(
      child: CircleAvatar(
        radius: 48,
        backgroundImage: photo == null ? null : FileImage(File(photo)),
        child: photo == null ? const Icon(Icons.person, size: 48) : null,
      ),
    ),
    const SizedBox(height: 8),
    Center(
      child: TextButton.icon(
        onPressed: _photoBusy ? null : _changePhoto,
        icon: _photoBusy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.photo_camera),
        label: const Text('Сделать фото профиля'),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final photo = settings.photoPath;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        backgroundColor: const Color.fromRGBO(243, 244, 246, 1),
      ),
      body: ListView(
        children: [
          ..._photoSection(photo),
          const Divider(),
          SwitchListTile(
            title: const Text('Тёмная тема'),
            value: settings.darkMode,
            onChanged: (value) => settings.setDarkMode(value),
          ),
          ListTile(
            title: const Text('Открывать при запуске'),
            trailing: DropdownButton<int>(
              value: settings.startTab,
              items: const [
                DropdownMenuItem(value: 0, child: Text('Рестораны')),
                DropdownMenuItem(value: 1, child: Text('Мои визиты')),
              ],
              onChanged: (value) {
                if (value != null) unawaited(settings.setStartTab(value));
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('О приложении'),
            onTap: () => Navigator.of(context).pushNamed(Routes.about),
          ),
          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Color.fromRGBO(236, 58, 77, 1),
            ),
            title: const Text(
              'ВЫЙТИ',
              style: TextStyle(color: Color.fromRGBO(236, 58, 77, 1)),
            ),
            onTap: _signOut,
          ),
        ],
      ),
    );
  }
}
