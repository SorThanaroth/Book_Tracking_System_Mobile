import 'package:book_tracking_system_mobile/screens/dashboard/main.dart';
import 'package:book_tracking_system_mobile/screens/login/main.dart';
import 'package:book_tracking_system_mobile/screens/scanner/main.dart';
import 'package:book_tracking_system_mobile/screens/signup/main.dart';
import 'package:book_tracking_system_mobile/screens/welcome/main.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book Tracking',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/scanner': (context) => const ScannerScreen(),
      },
    );
  }
}
