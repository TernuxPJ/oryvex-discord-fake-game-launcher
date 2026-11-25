import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'screens/launcher_screen.dart';
import 'services/net_client.dart';
import 'theme/oryvex_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NetClient.initialize();
  runApp(const OryvexLauncherApp());
}

class OryvexLauncherApp extends StatelessWidget {
  const OryvexLauncherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: OryvexTheme.build(),
      home: const LauncherScreen(),
    );
  }
}
