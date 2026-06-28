import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../screens/home_screen.dart';

class PaintDashApp extends StatelessWidget {
  const PaintDashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7E57C2)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
