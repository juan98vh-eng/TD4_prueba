import 'package:flutter/material.dart';
import 'config/supabase_config.dart';
import 'screens/main_navigation_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const ControlEquiposApp());
}

class ControlEquiposApp extends StatelessWidget {
  const ControlEquiposApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Equipos · Salón 317',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const MainNavigationScreen(),
    );
  }
}