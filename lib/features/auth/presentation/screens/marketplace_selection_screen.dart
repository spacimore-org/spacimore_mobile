import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';

class MarketplaceSelectionScreen extends StatelessWidget {
  const MarketplaceSelectionScreen({
    required this.onBack,
    required this.onSelect,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(26, 16, 26, 32),
        children: [
          SizedBox(
            height: 69,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const _MarketplaceBrand(),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE9E1FC),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: onBack,
                      color: AppColors.onboardingPurple,
                      tooltip: 'Back',
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Center(
            child: Image.asset(
              'assets/images/welcome-hero.png',
              width: 317,
              height: 230,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 14),
          const Text.rich(
            TextSpan(
              style: TextStyle(
                color: Colors.black,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
              children: [
                TextSpan(text: 'How would you\n'),
                TextSpan(
                  text: 'like to join ?',
                  style: TextStyle(color: AppColors.onboardingPurple),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose an option below to get started\nwith your market place account.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 14),
          _MarketplaceOption(
            title: 'Register as a customer',
            description: 'Shop your favourite product\ntrack orders & more.',
            icon: Icons.person_outline,
            selected: true,
            onTap: () => onSelect('customer'),
          ),
          const SizedBox(height: 22),
          _MarketplaceOption(
            title: 'Register as a vendor',
            description: 'Sell your products and grow\nyour business.',
            icon: Icons.storefront_outlined,
            onTap: () => onSelect('vendor'),
          ),
        ],
      ),
    );
  }
}

class _MarketplaceBrand extends StatelessWidget {
  const _MarketplaceBrand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.shopping_bag_rounded,
          color: AppColors.deepPurple,
          size: 54,
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text.rich(
              TextSpan(
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
                children: [
                  TextSpan(text: 'Market'),
                  TextSpan(
                    text: 'Place',
                    style: TextStyle(color: AppColors.deepPurple),
                  ),
                ],
              ),
            ),
            Text(
              'Shop · Sell · Grow',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 10,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MarketplaceOption extends StatelessWidget {
  const _MarketplaceOption({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    this.selected = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? Colors.transparent : const Color(0xFFDDDDE6);

    return Material(
      color: selected ? const Color(0xFFF0EAFD) : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: Color(0xFFDFD3FD),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.onboardingPurple, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.onboardingPurple,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
