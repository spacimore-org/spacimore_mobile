import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/backend/marketplace_repository.dart';
import '../../../../core/backend/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../../../auth/presentation/screens/auth_session_navigation.dart';
import '../models/business_vendor_product.dart';
import '../models/vendor_order.dart';
import 'business_vendor_components.dart';
import 'business_vendor_product_management_screen.dart';
import 'customer_account_screens.dart';
import 'vendor_orders_screen.dart';
import 'vendor_analytics_screen.dart';
import 'vendor_merchant_studio_screen.dart';
import 'vendor_profile_screen.dart';

class BusinessVendorDashboardScreen extends StatefulWidget {
  const BusinessVendorDashboardScreen({required this.storeName, super.key});

  final String storeName;

  @override
  State<BusinessVendorDashboardScreen> createState() =>
      _BusinessVendorDashboardScreenState();
}

class _BusinessVendorDashboardScreenState
    extends State<BusinessVendorDashboardScreen> {
  static const _sampleProducts = [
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

  final int _selectedTab = 0;
  final _repository = MarketplaceRepository();
  List<BusinessVendorProduct> _products = _sampleProducts;
  List<Map<String, dynamic>> _orders = [];
  String _storeName = '';
  String? _accountStatus;
  String? _sellerType;
  String? _loadError;
  bool _loading = false;
  int _unreadNotifications = 0;
  String? _notificationError;

  @override
  void initState() {
    super.initState();
    _storeName = widget.storeName;
    if (SupabaseConfig.isConfigured) {
      _products = [];
      _loadVendorDashboard();
    }
  }

  Future<void> _loadVendorDashboard() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final profile = await _repository.getVendorProfile();
      final status = profile['verification_status'] as String;
      final products = await _repository.getVendorProducts();
      final orders = await _repository.getVendorOrders();
      var unreadNotifications = 0;
      String? notificationError;
      try {
        unreadNotifications = await _repository.getUnreadNotificationCount();
      } catch (error) {
        notificationError = error.toString();
      }
      if (!mounted) return;
      setState(() {
        _accountStatus = status;
        _sellerType = profile['seller_type'] as String?;
        _storeName =
            (profile['store_name'] as String?)?.trim().isNotEmpty == true
            ? (profile['store_name'] as String).trim()
            : (profile['business_name'] as String?)?.trim().isNotEmpty == true
            ? (profile['business_name'] as String).trim()
            : widget.storeName;
        _products = products.map(_productFromRow).toList();
        _orders = orders;
        _unreadNotifications = unreadNotifications;
        _notificationError = notificationError;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CustomerNotificationsScreen(),
      ),
    );
    if (mounted && SupabaseConfig.isConfigured) {
      try {
        final count = await _repository.getUnreadNotificationCount();
        if (mounted) setState(() => _unreadNotifications = count);
      } catch (error) {
        if (mounted) showAppNotice(context, error.toString());
      }
    }
  }

  void _openAnalytics() {
    if (!SupabaseConfig.isConfigured) {
      showAppNotice(context, 'Connect your vendor account to view analytics.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const VendorAnalyticsScreen()),
    );
  }

  void _openOrders() {
    if (!SupabaseConfig.isConfigured) {
      showAppNotice(context, 'Connect your vendor account to view orders.');
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const VendorOrdersScreen()));
  }

  Future<void> _openProfile() async {
    if (!SupabaseConfig.isConfigured) {
      showAppNotice(
        context,
        'Connect your vendor account to edit your profile.',
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const VendorProfileScreen()),
    );
    if (mounted) _loadVendorDashboard();
  }

  BusinessVendorProduct _productFromRow(Map<String, dynamic> row) {
    final category = row['categories'];
    final dbStatus = row['status'] as String;
    final images =
        (row['product_images'] as List? ?? const [])
            .whereType<Map>()
            .where((image) => image['storage_path'] is String)
            .toList()
          ..sort(
            (a, b) => ((a['position'] as num?) ?? 0).compareTo(
              (b['position'] as num?) ?? 0,
            ),
          );
    return BusinessVendorProduct(
      id: row['id'] as String,
      name: row['name'] as String,
      category: category is Map<String, dynamic>
          ? category['name'] as String? ?? 'Other'
          : 'Other',
      price: (row['price_kobo'] as num) / 100,
      stock: (row['stock_quantity'] as num).toInt(),
      reviewNote: row['review_note'] as String?,
      imageUrl: images.isEmpty
          ? null
          : _repository.productImageUrl(images.first['storage_path'] as String),
      persistedStatus: switch (dbStatus) {
        'live' => 'Active',
        'pending' => 'Pending review',
        'rejected' => 'Rejected',
        'archived' => 'Archived',
        _ => 'Draft',
      },
    );
  }

  Future<void> _openProducts({bool addProduct = false}) async {
    var products = _products;
    if (SupabaseConfig.isConfigured) {
      try {
        final profile = await _repository.getVendorProfile();
        if (profile['verification_status'] != 'approved') {
          if (mounted) {
            showAppNotice(
              context,
              'Your vendor account must be approved before managing products.',
            );
          }
          return;
        }
        products = (await _repository.getVendorProducts())
            .map(_productFromRow)
            .toList();
      } catch (error) {
        if (mounted) showAppNotice(context, error.toString());
        return;
      }
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BusinessVendorProductManagementScreen(
          storeName: _storeName,
          initialProducts: products,
          openAddProductOnStart: addProduct,
        ),
      ),
    );
    if (mounted && SupabaseConfig.isConfigured) _loadVendorDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final quickActionWidth = (MediaQuery.sizeOf(context).width - 70) / 4;
    return Scaffold(
      backgroundColor: const Color(0xFFFCFBFF),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            const BusinessVendorHeader(),
            if (_loading) const LinearProgressIndicator(),
            if (_loadError != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text('Vendor data could not be loaded: $_loadError'),
              ),
            if (_accountStatus != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text('Vendor application: ${_accountStatus!}'),
                  subtitle: Text(
                    _accountStatus == 'approved'
                        ? 'Your store is approved.'
                        : _accountStatus == 'rejected'
                        ? 'Contact seller support for next steps.'
                        : 'Product management is available after approval.',
                  ),
                ),
              ),
            if (_notificationError != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Notification count is unavailable: $_notificationError',
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: BusinessVendorStoreCard(
                    storeName: _storeName,
                    subtitle: _sellerType == null
                        ? null
                        : '$_sellerType seller',
                    verified: _accountStatus == 'approved',
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _openNotifications,
                  tooltip: 'Notifications',
                  icon: Badge(
                    isLabelVisible: _unreadNotifications > 0,
                    label: Text('$_unreadNotifications'),
                    child: const Icon(Icons.notifications_none_rounded),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => signOutToWelcome(context),
                  tooltip: 'Sign out',
                  icon: const Icon(Icons.logout_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (!_loading && _loadError == null) _metrics(),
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
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: quickActionWidth,
                  child: _QuickAction(
                    icon: Icons.inventory_2_outlined,
                    label: 'Add\nProducts',
                    onTap: () => _openProducts(addProduct: true),
                  ),
                ),
                SizedBox(
                  width: quickActionWidth,
                  child: _QuickAction(
                    icon: Icons.assignment_outlined,
                    label: 'Manage\nOrders',
                    onTap: _openOrders,
                  ),
                ),
                SizedBox(
                  width: quickActionWidth,
                  child: _QuickAction(
                    icon: Icons.storefront_outlined,
                    label: 'Store\nProfile',
                    onTap: _openProfile,
                  ),
                ),
                SizedBox(
                  width: quickActionWidth,
                  child: _QuickAction(
                    icon: Icons.notifications_outlined,
                    label: 'View\nNotifications',
                    onTap: _openNotifications,
                  ),
                ),
                SizedBox(
                  width: quickActionWidth,
                  child: _QuickAction(
                    icon: Icons.store_mall_directory_outlined,
                    label: 'Merchant\nStudio',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const VendorMerchantStudioScreen(),
                      ),
                    ),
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
                  onPressed: _openOrders,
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
            if (_loadError != null)
              const Text('Orders are unavailable. Please retry.')
            else if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_orders.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('No vendor orders are available yet.'),
              )
            else
              _recentVendorOrders(),
            const SizedBox(height: 18),
            _supportCard(context),
          ],
        ),
      ),
      bottomNavigationBar: BusinessVendorBottomNavigation(
        selectedIndex: _selectedTab,
        onSelect: (index) {
          if (index == 1) {
            _openProducts();
          } else if (index == 3) {
            _openProfile();
          } else if (index == 2) {
            _openAnalytics();
          } else if (index != 0) {
            showAppNotice(context, 'Settings is coming soon.');
          }
        },
      ),
    );
  }

  Widget _metrics() {
    final orderIds = _orders.map((order) => order['order_id']).toSet();
    final live = _products
        .where((product) => product.status == 'Active')
        .toList();
    final metrics = SupabaseConfig.isConfigured
        ? [
            (Icons.inventory_2_outlined, '${_products.length}', 'Products'),
            (Icons.visibility_outlined, '${live.length}', 'Live'),
            (
              Icons.hourglass_empty,
              '${_products.where((p) => p.status == 'Pending review').length}',
              'In review',
            ),
            (
              Icons.error_outline,
              '${_products.where((p) => p.status == 'Rejected').length}',
              'Rejected',
            ),
            (
              Icons.inventory_outlined,
              '${live.fold<int>(0, (total, p) => total + p.stock)}',
              'Live stock',
            ),
            if (_sellerType == 'individual') ...[
              (Icons.shopping_cart_outlined, '${orderIds.length}', 'Orders'),
              (
                Icons.payments_outlined,
                vendorMoney(vendorGrossSalesKobo(_orders)),
                'Gross sales',
              ),
              (
                Icons.warning_amber,
                '${live.where((p) => p.stock > 0 && p.stock <= 5).length}',
                'Low stock',
              ),
            ],
          ]
        : [
            (Icons.shopping_bag_outlined, '₦450,000', 'Total Sales'),
            (Icons.shopping_cart_outlined, '124', 'Total Orders'),
            (Icons.visibility_outlined, '8.5K', 'Store Views'),
            (Icons.star_outline_rounded, '4.7', 'Store Rating'),
          ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var index = 0; index < metrics.length; index++) ...[
          SizedBox(
            width: (MediaQuery.sizeOf(context).width - 56) / 2,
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

  Widget _recentVendorOrders() {
    final orders = VendorOrder.fromRows(_orders);
    return Column(
      children: orders
          .take(5)
          .map((order) => VendorOrderTile(order: order))
          .toList(),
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
          TextButton(onPressed: _contactSupport, child: const Text('Contact')),
        ],
      ),
    );
  }

  Future<void> _contactSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@spacimore.com',
      queryParameters: {'subject': 'SpaciMore vendor support'},
    );
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
          mounted) {
        showAppNotice(context, 'No email app is available on this device.');
      }
    } catch (error) {
      if (mounted) {
        showAppNotice(context, 'Support email could not be opened: $error');
      }
    }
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
