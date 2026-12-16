import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../../../auth/presentation/screens/auth_session_navigation.dart';
import '../models/business_vendor_product.dart';
import 'business_vendor_components.dart';
import 'business_vendor_product_management_screen.dart';

class BusinessVendorDashboardScreen extends StatefulWidget {
  const BusinessVendorDashboardScreen({required this.storeName, super.key});

  final String storeName;

  @override
  State<BusinessVendorDashboardScreen> createState() =>
      _BusinessVendorDashboardScreenState();
}

class _BusinessVendorDashboardScreenState
    extends State<BusinessVendorDashboardScreen> {
  static const _products = [
    BusinessVendorProduct(
      name: 'Air Force Sneakers',
      category: 'Fashion & Clothing',
      price: 45000,
      stock: 50,
    ),
    BusinessVendorProduct(
      name: 'Leather Handbag',
      category: 'Fashion & Clothing',
      price: 75000,
      stock: 30,
      isActive: false,
    ),
    BusinessVendorProduct(
      name: 'Smart Watch',
      category: 'Electronics',
      price: 120000,
      stock: 0,
    ),
    BusinessVendorProduct(
      name: 'Designer Shades',
      category: 'Fashion & Clothing',
      price: 35000,
      stock: 40,
    ),
  ];

  int _selectedTab = 0;

  void _openProducts({bool addProduct = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BusinessVendorProductManagementScreen(
          storeName: widget.storeName,
          initialProducts: _products,
          openAddProductOnStart: addProduct,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFBFF),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            const BusinessVendorHeader(),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: BusinessVendorStoreCard(storeName: widget.storeName),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () =>
                      showAppNotice(context, 'You have no new notifications.'),
                  tooltip: 'Notifications',
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
                IconButton.filledTonal(
                  onPressed: () => signOutToWelcome(context),
                  tooltip: 'Sign out',
                  icon: const Icon(Icons.logout_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _metrics(),
            const SizedBox(height: 20),
            _growthCard(),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Quick Actions',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: () => _openProducts(),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.inventory_2_outlined,
                    label: 'Add\nProducts',
                    onTap: () => _openProducts(addProduct: true),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: _QuickAction(
                    icon: Icons.assignment_outlined,
                    label: 'Manage\nOrders',
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: _QuickAction(
                    icon: Icons.sell_outlined,
                    label: 'Manage\nPromotions',
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: _QuickAction(
                    icon: Icons.bar_chart_rounded,
                    label: 'View\nAnalytics',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Recent Orders',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: () => showAppNotice(
                    context,
                    'Order management is not connected in this prototype.',
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const _RecentOrders(),
            const SizedBox(height: 18),
            _supportCard(context),
          ],
        ),
      ),
      bottomNavigationBar: BusinessVendorBottomNavigation(
        selectedIndex: _selectedTab,
        onSelect: (index) {
          setState(() => _selectedTab = index);
          if (index == 1) {
            _openProducts();
          } else if (index != 0) {
            showAppNotice(
              context,
              '${index == 2 ? 'Analytics' : 'Settings'} is coming soon.',
            );
          }
        },
      ),
    );
  }

  Widget _metrics() {
    const metrics = [
      (Icons.shopping_bag_outlined, '₦450,000', 'Total Sales'),
      (Icons.shopping_cart_outlined, '124', 'Total Orders'),
      (Icons.visibility_outlined, '8.5K', 'Store Views'),
      (Icons.star_outline_rounded, '4.7', 'Store Rating'),
    ];
    return Row(
      children: [
        for (var index = 0; index < metrics.length; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.palePurple,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    metrics[index].$1,
                    color: AppColors.deepPurple,
                    size: 26,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    metrics[index].$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF171044),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    metrics[index].$3,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.deepPurple,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _growthCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5420EA), Color(0xFFA14AFF)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Grow Your Store',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Boost your sales with our marketing tools and promotions.',
                  style: TextStyle(color: Colors.white, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.trending_up_rounded, color: Colors.white, size: 56),
        ],
      ),
    );
  }

  Widget _supportCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.support_agent_rounded,
            color: AppColors.deepPurple,
            size: 32,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Need Help?\nOur support team is here for you.',
              style: TextStyle(color: AppColors.deepPurple, height: 1.3),
            ),
          ),
          TextButton(
            onPressed: () =>
                showAppNotice(context, 'Support is not connected yet.'),
            child: const Text('Contact'),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.palePurple,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap:
            onTap ??
            () => showAppNotice(context, 'This business tool is coming soon.'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 3),
          child: Column(
            children: [
              Icon(icon, color: AppColors.deepPurple, size: 28),
              const SizedBox(height: 7),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.deepPurple,
                  fontSize: 11,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentOrders extends StatelessWidget {
  const _RecentOrders();

  static const _orders = [
    ('MP001245', '2 items • 15 Sep, 2025 • 10:30 AM', 'Delivered'),
    ('MP001244', '1 item • 14 Sep, 2025 • 4:15 PM', 'Processing'),
    ('MP001243', '1 item • 13 Sep, 2025 • 1:20 PM', 'Shipped'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE9E0FA)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (var index = 0; index < _orders.length; index++) ...[
            if (index > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.palePurple,
                    child: Icon(
                      index == 0
                          ? Icons.checkroom_rounded
                          : index == 1
                          ? Icons.shopping_bag_rounded
                          : Icons.watch_rounded,
                      color: AppColors.deepPurple,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${_orders[index].$1}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          _orders[index].$2,
                          style: const TextStyle(
                            color: AppColors.deepPurple,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.deepPurple),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
