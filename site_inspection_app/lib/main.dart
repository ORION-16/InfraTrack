import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(const SiteInspectionApp());
}

class SiteInspectionApp extends StatelessWidget {
  const SiteInspectionApp({super.key});

  Future<Widget> getStartScreen() async {
    final prefs =
        await SharedPreferences.getInstance();

    final token =
        prefs.getString('jwt_token');

    final email =
        prefs.getString('user_email') ?? '';

    if (token != null && token.isNotEmpty) {
      return DashboardScreen(
        email: email,
      );
    }

    return LoginScreen();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Site Inspection',
      home: FutureBuilder<Widget>(
        future: getStartScreen(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(
                child:
                    CircularProgressIndicator(),
              ),
            );
          }

          return snapshot.data!;
        },
      ),
    );
  }
}
