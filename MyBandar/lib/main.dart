import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'widgets/main_layout.dart';
import 'services/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Try to initialize Firebase — falls back to mock data if not configured
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppState.firebaseAvailable = true;
  } catch (e) {
    debugPrint('Firebase not configured, using mock data: $e');
    AppState.firebaseAvailable = false;
  }

  runApp(const SmartCityDashboardApp());
}

class SmartCityDashboardApp extends StatelessWidget {
  const SmartCityDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart City Dashboard - Majlis Bandaraya',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const MainLayout(),
    );
  }
}
