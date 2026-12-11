import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:restaurant_finder/core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // The Future is created ONCE here, not inside build() - otherwise every
  // rebuild would start a new request.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  String get _mode {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('О приложении')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '...'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(title: const Text('Версия'), subtitle: Text(version)),
              ListTile(
                title: const Text('Режим сборки'),
                subtitle: Text(_mode),
              ),
              const ListTile(
                title: Text('Окружение'),
                subtitle: Text(Env.name),
              ),
              const ListTile(
                title: Text('Сервер визитов'),
                subtitle: Text(Env.host),
              ),
              ListTile(
                title: const Text('Лицензии'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(context: context),
              ),
            ],
          );
        },
      ),
    );
  }
}
