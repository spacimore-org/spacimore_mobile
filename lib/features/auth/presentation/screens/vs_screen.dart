import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';

class VsScreen extends StatelessWidget {
  const VsScreen({
    required this.onBack,
    required this.onSelectIndividual,
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onSelectIndividual;

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(26, 16, 26, 28),
        children: [
          SizedBox(
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/images/marketplace-logo.png',
                  width: 220,
                  height: 60,
                  fit: BoxFit.contain,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: _BackButton(onPressed: onBack),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          const _VendorCategoryIllustration(),
          const SizedBox(height: 18),
          const Text.rich(
            TextSpan(
              style: TextStyle(
                color: Colors.black,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
              children: [
                TextSpan(text: 'Vendor '),
                TextSpan(
                  text: 'Category',
                  style: TextStyle(color: AppColors.onboardingPurple),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose your vendor seller category',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 26),
          _VendorCategoryCard(
            title: 'Individual Vendor',
            subtitle: 'I want to create my store\nand sell to customers',
            onTap: onSelectIndividual,
          ),
          const SizedBox(height: 16),
          _VendorCategoryCard(
            title: 'Business Vendor',
            subtitle: 'I am a registered business\nand want to sell',
            onTap: () => showAppNotice(
              context,
              'Business vendor registration is coming soon.',
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(
        color: AppColors.palePurple,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: 'Back',
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: AppColors.onboardingPurple,
          size: 18,
        ),
      ),
    );
  }
}

class _VendorCategoryIllustration extends StatelessWidget {
  const _VendorCategoryIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: Center(
        child: SizedBox(
          width: 320,
          height: 214,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 300,
                height: 170,
                decoration: BoxDecoration(
                  color: AppColors.palePurple,
                  borderRadius: BorderRadius.circular(120),
                ),
              ),
              const Icon(
                Icons.storefront_rounded,
                color: AppColors.onboardingPurple,
                size: 148,
              ),
              Positioned(
                right: 32,
                bottom: 28,
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: AppColors.onboardingPurple,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VendorCategoryCard extends StatelessWidget {
  const _VendorCategoryCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.palePurple,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  color: Color(0xFFE1D5FD),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.storefront_outlined,
                  color: AppColors.onboardingPurple,
                  size: 34,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.onboardingPurple,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.onboardingPurple,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
