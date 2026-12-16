import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../marketplace/presentation/screens/business_vendor_dashboard_screen.dart';
import '../../../marketplace/presentation/screens/customer_dashboard_screen.dart';
import '../../../../core/backend/supabase_config.dart';
import '../../../onboarding/presentation/screens/splash_screen.dart';
import 'welcome_screen.dart';

Widget dashboardForUser(User user) {
  final metadata = user.userMetadata ?? const <String, dynamic>{};
  final role = metadata['account_role'];

  if (role == 'buyer') {
    final firstName = metadata['first_name'] as String? ?? '';
    final lastName = metadata['last_name'] as String? ?? '';
    final fullName = '$firstName $lastName'.trim();
    return CustomerDashboardScreen(
      customerName: fullName.isEmpty ? user.email ?? 'Customer' : fullName,
      email: user.email ?? '',
    );
  }

  if (role == 'seller') {
    final storeName =
        metadata['store_name'] as String? ??
        metadata['business_name'] as String? ??
        'Your Store';
    return BusinessVendorDashboardScreen(storeName: storeName);
  }

  return const AuthWelcomeScreen();
}

class MarketplaceAppEntry extends StatelessWidget {
  const MarketplaceAppEntry({super.key});

  @override
  Widget build(BuildContext context) {
    if (SupabaseConfig.isConfigured) {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) return dashboardForUser(user);
    }
    return const SplashScreen();
  }
}
