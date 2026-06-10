import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const SiteInspectionApp());
}

class SiteInspectionApp extends StatelessWidget {
  const SiteInspectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Site Inspection',
      home: LoginScreen(),
    );
  }
}
