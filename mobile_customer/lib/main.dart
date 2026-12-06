import 'package:flutter/material.dart';
import 'core/api_service.dart';
import 'core/theme.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService().init();
  runApp(const BengkelCustomerApp());
}

class BengkelCustomerApp extends StatelessWidget {
  const BengkelCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bengkelin - Montir Darurat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: ApiService().isAuthenticated ? const MainNavigationScreen() : const LoginScreen(),
    );
  }
}
