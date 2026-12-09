import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';

class IndstoreScreen extends StatefulWidget {
  const IndstoreScreen({
    required this.storeName,
    required this.email,
    super.key,
  });

  final String storeName;
  final String email;

  @override
  State<IndstoreScreen> createState() => _IndstoreScreenState();
}

class _IndstoreScreenState extends State<IndstoreScreen> {
  static const _orders = [
    _StoreOrder(
      number: 'MP001245',
      summary: '2 items • 15 Sep, 2025 • 10:30 AM',
      status: 'Delivered',
      statusColor: Color(0xFFD8F5E5),
      statusTextColor: Color(0xFF168B4A),
      icon: Icons.checkroom_rounded,
      imageColor: Color(0xFFE9E2FC),
    ),
    _StoreOrder(
      number: 'MP001244',
      summary: '1 item • 14 Sep, 2025 • 4:15 PM',
      status: 'Processing',
      statusColor: Color(0xFFE2ECFF),
      statusTextColor: Color(0xFF2871D8),
      icon: Icons.shopping_bag_rounded,
      imageColor: Color(0xFFFFEEDC),
    ),
    _StoreOrder(
      number: 'MP001243',
      summary: '1 item • 13 Sep, 2025 • 1:20 PM',
      status: 'Shipped',
      statusColor: Color(0xFFF0E3FF),
      statusTextColor: Color(0xFF773BD4),
      icon: Icons.watch_rounded,
      imageColor: Color(0xFFE2ECF8),
    ),
  ];

  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFBFF),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTab,
          children: [
            _homeContent(),
            _simpleContent(
              title: 'Orders',
              subtitle: 'Keep track of your latest store orders.',
              icon: Icons.receipt_long_rounded,
            ),
            _simpleContent(
              title: 'Analytics',
              subtitle: 'Your store performance at a glance.',
              icon: Icons.bar_chart_rounded,
            ),
            _simpleContent(
              title: 'More',
              subtitle: 'Store tools and account settings.',
              icon: Icons.more_horiz_rounded,
            ),
          ],
        ),
      ),
      bottomNavigationBar: _StoreNavigationBar(
        selectedIndex: _selectedTab,
        onSelect: (index) => setState(() => _selectedTab = index),
        onCreate: () => showAppNotice(
          context,
          'Product creation will be available when your store is connected.',
        ),
      ),
    );
  }

  Widget _homeContent() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        _header(),
        const SizedBox(height: 18),
        const Text(
          'Welcome back,',
          style: TextStyle(
            color: AppColors.deepPurple,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Expanded(
              child: Text(
                widget.storeName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF17152D),
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Icon(
              Icons.verified,
              color: AppColors.onboardingPurple,
              size: 23,
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Here’s what’s happening with your store today.',
          style: TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 16),
        _statsCard(),
        const SizedBox(height: 16),
        _growthBanner(),
        const SizedBox(height: 20),
        _sectionHeader(
          'Quick Actions',
          onSeeAll: () => setState(() => _selectedTab = 3),
        ),
        const SizedBox(height: 10),
        _quickActions(),
        const SizedBox(height: 18),
        _sectionHeader(
          'Recent Orders',
          onSeeAll: () => setState(() => _selectedTab = 1),
        ),
        const SizedBox(height: 10),
        _recentOrders(),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Preview dashboard • sample store metrics and orders',
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.onboardingPurple,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.shopping_bag_rounded,
            color: Colors.white,
            size: 30,
          ),
        ),
        const SizedBox(width: 9),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  style: TextStyle(
                    color: Color(0xFF111126),
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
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
                  color: AppColors.deepPurple,
                  fontSize: 10,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => showAppNotice(
            context,
            'You’re all caught up on store notifications.',
          ),
          tooltip: 'Notifications',
          icon: const _NotificationIcon(),
        ),
        const SizedBox(width: 2),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.palePurple,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.storefront_rounded,
            color: AppColors.deepPurple,
            size: 26,
          ),
        ),
      ],
    );
  }

  Widget _statsCard() {
    const stats = [
      (Icons.lock_rounded, '₦250,000', 'Total Sales'),
      (Icons.shopping_cart_rounded, '48', 'Total Orders'),
      (Icons.groups_rounded, '12.5K', 'Store Views'),
      (Icons.star_rounded, '4.8', 'Store Rating'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          for (var index = 0; index < stats.length; index++) ...[
            if (index > 0)
              Container(
                width: 1,
                height: 54,
                color: AppColors.onboardingPurple.withValues(alpha: 0.55),
              ),
            Expanded(
              child: Column(
                children: [
                  Icon(stats[index].$1, color: AppColors.deepPurple, size: 22),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      stats[index].$2,
                      style: const TextStyle(
                        color: Color(0xFF17152D),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      stats[index].$3,
                      style: const TextStyle(
                        color: AppColors.deepPurple,
                        fontSize: 11,
                      ),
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

  Widget _growthBanner() {
    return Container(
      height: 138,
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5C22F1), Color(0xFF9A4BFA)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Grow Your Business',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Upgrade your store plan and unlock more features.',
                  maxLines: 2,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 9),
                SizedBox(
                  height: 32,
                  child: FilledButton(
                    onPressed: () => showAppNotice(
                      context,
                      'Store plan upgrades will be available soon.',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.deepPurple,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Upgrade Plan  →'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 2),
          const Expanded(flex: 4, child: _GrowthGraphic()),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, {required VoidCallback onSeeAll}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF111126),
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(
          onPressed: onSeeAll,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.deepPurple,
            padding: EdgeInsets.zero,
            minimumSize: const Size(40, 36),
          ),
          child: const Text(
            'See all  →',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _quickActions() {
    const actions = [
      (Icons.inventory_2_outlined, 'Manage\nProducts'),
      (Icons.assignment_outlined, 'View Orders'),
      (Icons.bar_chart_rounded, 'Check\nAnalytics'),
      (Icons.settings_rounded, 'Store\nSettings'),
    ];

    return Row(
      children: [
        for (var index = 0; index < actions.length; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: Material(
              color: const Color(0xFFF6F0FF),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => _onQuickAction(index),
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 92,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        actions[index].$1,
                        color: AppColors.deepPurple,
                        size: 27,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        actions[index].$2,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: const TextStyle(
                          color: Color(0xFF22203A),
                          fontSize: 11,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _onQuickAction(int index) {
    if (index == 1) {
      setState(() => _selectedTab = 1);
      return;
    }
    if (index == 2) {
      setState(() => _selectedTab = 2);
      return;
    }
    final message = index == 0
        ? 'Product management will be available when your store is connected.'
        : 'Store settings will be available when your account is connected.';
    showAppNotice(context, message);
  }

  Widget _recentOrders() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE7E1F2)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          for (var index = 0; index < _orders.length; index++) ...[
            if (index > 0) const Divider(height: 1, color: Color(0xFFE9E5EF)),
            _OrderRow(order: _orders[index]),
          ],
        ],
      ),
    );
  }

  Widget _simpleContent({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        _header(),
        const SizedBox(height: 28),
        Text(
          title,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 22),
        if (title == 'Orders')
          _recentOrders()
        else
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.palePurple,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(icon, color: AppColors.deepPurple, size: 58),
                const SizedBox(height: 10),
                Text(
                  title == 'More'
                      ? 'Store tools are coming soon'
                      : 'Sample analytics',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Connect your vendor account to manage live store data.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Align(
            alignment: Alignment.center,
            child: Icon(
              Icons.notifications_none_rounded,
              color: AppColors.deepPurple,
              size: 29,
            ),
          ),
          Positioned(
            top: -1,
            right: -1,
            child: Container(
              width: 17,
              height: 17,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFE92345),
                shape: BoxShape.circle,
              ),
              child: const Text(
                '3',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GrowthGraphic extends StatelessWidget {
  const _GrowthGraphic();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          const Positioned(
            right: 3,
            top: -10,
            child: Icon(
              Icons.trending_up_rounded,
              color: Colors.white,
              size: 66,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _bar(34),
              const SizedBox(width: 5),
              _bar(48),
              const SizedBox(width: 5),
              _bar(62),
              const SizedBox(width: 5),
              _bar(76),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(double height) {
    return Container(
      width: 22,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33801FEF),
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
    );
  }
}

class _StoreOrder {
  const _StoreOrder({
    required this.number,
    required this.summary,
    required this.status,
    required this.statusColor,
    required this.statusTextColor,
    required this.icon,
    required this.imageColor,
  });

  final String number;
  final String summary;
  final String status;
  final Color statusColor;
  final Color statusTextColor;
  final IconData icon;
  final Color imageColor;
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  final _StoreOrder order;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 78,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 48,
            decoration: BoxDecoration(
              color: order.imageColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(order.icon, color: AppColors.deepPurple, size: 28),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${order.number}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF17152D),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  order.summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: order.statusColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              order.status,
              style: TextStyle(
                color: order.statusTextColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.muted,
            size: 22,
          ),
        ],
      ),
    );
  }
}

class _StoreNavigationBar extends StatelessWidget {
  const _StoreNavigationBar({
    required this.selectedIndex,
    required this.onSelect,
    required this.onCreate,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 66,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEDEAF2))),
        ),
        child: Row(
          children: [
            _NavItem(
              label: 'Home',
              icon: Icons.home_outlined,
              selected: selectedIndex == 0,
              onTap: () => onSelect(0),
            ),
            _NavItem(
              label: 'Orders',
              icon: Icons.assignment_outlined,
              selected: selectedIndex == 1,
              onTap: () => onSelect(1),
            ),
            Expanded(
              child: Center(
                child: SizedBox(
                  width: 54,
                  height: 54,
                  child: FloatingActionButton(
                    onPressed: onCreate,
                    elevation: 1,
                    backgroundColor: AppColors.deepPurple,
                    foregroundColor: Colors.white,
                    child: const Icon(Icons.add, size: 32),
                  ),
                ),
              ),
            ),
            _NavItem(
              label: 'Analytics',
              icon: Icons.bar_chart_rounded,
              selected: selectedIndex == 2,
              onTap: () => onSelect(2),
            ),
            _NavItem(
              label: 'More',
              icon: Icons.more_horiz_rounded,
              selected: selectedIndex == 3,
              onTap: () => onSelect(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.deepPurple : const Color(0xFF76738B);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
