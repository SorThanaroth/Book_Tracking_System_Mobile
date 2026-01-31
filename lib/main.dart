import 'package:book_tracking_system_mobile/screens/admin/test_data.dart';
import 'package:book_tracking_system_mobile/screens/dashboard/main.dart';
import 'package:book_tracking_system_mobile/screens/login/main.dart';
import 'package:book_tracking_system_mobile/screens/scanner/main.dart';
import 'package:book_tracking_system_mobile/screens/signup/main.dart';
import 'package:book_tracking_system_mobile/screens/welcome/main.dart';
import 'package:book_tracking_system_mobile/services/api_service.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 Load JWT before app starts
  await ApiService().loadToken();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ApiService();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book Tracking',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),

      // 🔥 Decide start screen based on auth
      initialRoute: api.getAuthToken() != null ? '/dashboard' : '/',

      routes: {
        '/': (context) => const WelcomeScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/scanner': (context) => const ScannerScreen(),
        '/test-data': (context) => const TestDataScreen(),
      },
    );
  }
}
