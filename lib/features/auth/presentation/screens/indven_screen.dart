import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import 'vendor_registration_components.dart';

class IndvenScreen extends StatelessWidget {
  const IndvenScreen({
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBack,
              tooltip: 'Back',
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.onboardingPurple,
              ),
            ),
          ),
          const VendorIllustration(
            icon: Icons.storefront_rounded,
            secondaryIcon: Icons.handshake_rounded,
            height: 210,
          ),
          const SizedBox(height: 12),
          const Text.rich(
            TextSpan(
              style: TextStyle(
                color: Colors.black,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
              children: [
                TextSpan(text: 'Welcome '),
                TextSpan(
                  text: 'Vendor!',
                  style: TextStyle(color: AppColors.onboardingPurple),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Join MarketPlace and grow your store with thousands of customers',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.deepPurple,
              fontSize: 16,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          const _VendorBenefits(),
          const SizedBox(height: 24),
          const Text(
            'What You’ll Need',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final item in const [
            'Store Information',
            'Store Logo & Banner',
            'Store Category',
            'Bank Details',
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.onboardingPurple,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Text(item, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          const SizedBox(height: 18),
          VendorContinueButton(label: 'Continue', onPressed: onContinue),
          const SizedBox(height: 8),
          VendorSkipButton(label: 'Cancel Registration', onPressed: onBack),
        ],
      ),
    );
  }
}

class _VendorBenefits extends StatelessWidget {
  const _VendorBenefits();

  @override
  Widget build(BuildContext context) {
    const benefits = [
      (Icons.trending_up_rounded, 'Grow Your\nStore'),
      (Icons.groups_rounded, 'Reach More\nCustomers'),
      (Icons.shopping_bag_rounded, 'Manage Your\nStore Easily'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          for (var index = 0; index < benefits.length; index++) ...[
            if (index > 0)
              Container(
                width: 1,
                height: 68,
                color: AppColors.onboardingPurple,
              ),
            Expanded(
              child: Column(
                children: [
                  Icon(
                    benefits[index].$1,
                    color: AppColors.onboardingPurple,
                    size: 40,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    benefits[index].$2,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.deepPurple,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
