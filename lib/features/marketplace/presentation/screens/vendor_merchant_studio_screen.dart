import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/backend/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';

class VendorMerchantStudioScreen extends StatelessWidget {
  const VendorMerchantStudioScreen({super.key});

  Future<void> _open(BuildContext context, String path) async {
    final uri = Uri.parse('${SupabaseConfig.apiBaseUrl}$path');
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
          context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('The web page could not be opened.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('The web page could not be opened: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Merchant Studio')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(
          Icons.store_mall_directory_outlined,
          size: 64,
          color: AppColors.deepPurple,
        ),
        const SizedBox(height: 12),
        Text(
          'More vendor tools',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text(
          'Subscription and Merchant Studio billing are managed on the SpaciMore web app. It may ask you to sign in again in your browser.',
        ),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Open Merchant Studio'),
            subtitle: const Text('Business tools and account overview'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _open(context, '/vendor/merchant-studio'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.credit_card_outlined),
            title: const Text('Manage subscription'),
            subtitle: const Text('Plans, billing, and subscription status'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _open(context, '/vendor/merchant-studio/subscription'),
          ),
        ),
      ],
    ),
  );
}
