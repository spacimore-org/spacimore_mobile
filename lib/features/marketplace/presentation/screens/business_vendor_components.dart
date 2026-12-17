import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class BusinessVendorHeader extends StatelessWidget {
  const BusinessVendorHeader({this.onBack, super.key});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 66,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            'assets/images/marketplace-logo.png',
            width: 220,
            height: 60,
            fit: BoxFit.contain,
          ),
          if (onBack != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.palePurple,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: onBack,
                  tooltip: 'Back',
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: AppColors.onboardingPurple,
                    size: 19,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class BusinessVendorBottomNavigation extends StatelessWidget {
  const BusinessVendorBottomNavigation({
    required this.selectedIndex,
    required this.onSelect,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const _items = [
    (Icons.home_rounded, 'Dashboard'),
    (Icons.inventory_2_outlined, 'Products'),
    (Icons.bar_chart_rounded, 'Analytics'),
    (Icons.settings_outlined, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelect,
      backgroundColor: Colors.white,
      indicatorColor: AppColors.palePurple,
      destinations: [
        for (final item in _items)
          NavigationDestination(icon: Icon(item.$1), label: item.$2),
      ],
    );
  }
}

class BusinessVendorStoreCard extends StatelessWidget {
  const BusinessVendorStoreCard({
    required this.storeName,
    this.subtitle,
    this.verified = false,
    super.key,
  });

  final String storeName;
  final String? subtitle;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.onboardingPurple,
              size: 38,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        storeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF171044),
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (verified) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified,
                        color: AppColors.deepPurple,
                        size: 18,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: AppColors.deepPurple,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BusinessVendorPageTitle extends StatelessWidget {
  const BusinessVendorPageTitle({
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF171044),
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.deepPurple,
            fontSize: 16,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
