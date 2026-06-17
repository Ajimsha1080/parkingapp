import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'models/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/lot_owner_dashboard.dart';
import 'screens/slot_manager_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // Check if configuration exists before trying to initialize
    // This avoids the 'Assertion failed: options != null' mark in the console
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase not connected. App running in Safe Mode.");
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const ParkEaseApp(),
    ),
  );
}

class ParkEaseApp extends StatelessWidget {
  const ParkEaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ParkEase',
      theme: buildTheme(isDarkMode: false),
      darkTheme: buildTheme(isDarkMode: true),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false, // This removes the red banner
      home: _RootRouter(),
    );
  }
}

class _RootRouter extends StatelessWidget {
  // const _RootRouter(); - removed const because build uses context.watch

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (state.user == null) return const LoginScreen();
    switch (state.userRole) {
      case UserRole.admin:
        return const AdminDashboardScreen();
      case UserRole.owner:
        return const LotOwnerDashboard();
      case UserRole.manager:
        return const SlotManagerDashboard();
      default:
        return MainShell();
    }
  }
}
