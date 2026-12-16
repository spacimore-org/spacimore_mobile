import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../features/auth/presentation/screens/marketplace_dashboard_router.dart';

class SpacimoreApp extends StatelessWidget {
  const SpacimoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple),
        scaffoldBackgroundColor: Colors.white,
        textTheme: GoogleFonts.ralewayTextTheme(),
        useMaterial3: true,
      ),
      home: const MarketplaceAppEntry(),
    );
  }
}
