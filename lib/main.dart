import 'package:flutter/material.dart';

import 'core/firebase_bootstrap.dart';
import 'core/session_manager.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initializeIfConfigured();
  await SessionManager.instance.initialize();
  runApp(const EventHubApp());
}

class EventHubApp extends StatelessWidget {
  const EventHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EventHub Campus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: ValueListenableBuilder(
        valueListenable: SessionManager.instance.currentUser,
        builder: (context, user, _) {
          if (user == null) {
            return const LoginScreen();
          }
          return const HomeScreen();
        },
      ),
    );
  }
}
