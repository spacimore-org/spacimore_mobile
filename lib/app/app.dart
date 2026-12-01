import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../features/onboarding/presentation/screens/splash_screen.dart';

class SpacimoreApp extends StatelessWidget {
  const SpacimoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
