import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/business_vendor_product.dart';
import 'business_vendor_add_product_screen.dart';
import 'business_vendor_components.dart';

class BusinessVendorProductManagementScreen extends StatefulWidget {
  const BusinessVendorProductManagementScreen({
    required this.storeName,
    required this.initialProducts,
    this.openAddProductOnStart = false,
    super.key,
  });

  final String storeName;
  final List<BusinessVendorProduct> initialProducts;
  final bool openAddProductOnStart;

  @override
  State<BusinessVendorProductManagementScreen> createState() =>
      _BusinessVendorProductManagementScreenState();
}

class _BusinessVendorProductManagementScreenState
    extends State<BusinessVendorProductManagementScreen> {
  late final List<BusinessVendorProduct> _products;
  final _searchController = TextEditingController();
  int _selectedFilter = 0;

  static const _filters = [
    'All Products',
    'Active',
    'Inactive',
    'Out of Stock',
  ];

  @override
  void initState() {
    super.initState();
    _products = List.of(widget.initialProducts);
    if (widget.openAddProductOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openAddProduct());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddProduct() async {
    final product = await Navigator.of(context).push<BusinessVendorProduct>(
      MaterialPageRoute<BusinessVendorProduct>(
        builder: (_) =>
            BusinessVendorAddProductScreen(storeName: widget.storeName),
      ),
    );
    if (!mounted || product == null) return;
    setState(() => _products.insert(0, product));
  }

  List<BusinessVendorProduct> get _visibleProducts {
    final query = _searchController.text.trim().toLowerCase();
    return _products.where((product) {
      final matchesQuery =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      final matchesFilter = switch (_selectedFilter) {
        1 => product.status == 'Active',
        2 => product.status == 'Inactive',
        3 => product.stock == 0,
        _ => true,
      };
      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _products
        .where((product) => product.status == 'Active')
        .length;
    final inactiveCount = _products
        .where((product) => product.status == 'Inactive')
        .length;
    final outOfStockCount = _products
        .where((product) => product.stock == 0)
        .length;
    return Scaffold(
      backgroundColor: const Color(0xFFFCFBFF),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            BusinessVendorHeader(onBack: () => Navigator.of(context).pop()),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: BusinessVendorStoreCard(storeName: widget.storeName),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () =>
                      showAppNotice(context, 'No new notifications.'),
                  tooltip: 'Notifications',
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.deepPurple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const BusinessVendorPageTitle(
              title: 'Product Management',
              subtitle: 'Manage your products and inventory.',
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search products...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.onboardingPurple,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(
                          color: AppColors.onboardingPurple,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(
                          color: AppColors.onboardingPurple,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  onPressed: _openAddProduct,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.onboardingPurple,
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    minimumSize: const Size(0, 52),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _filterSelector(
              activeCount: activeCount,
              inactiveCount: inactiveCount,
              outOfStockCount: outOfStockCount,
            ),
            const SizedBox(height: 16),
            if (_visibleProducts.isEmpty)
              _emptyState()
            else
              for (final product in _visibleProducts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ProductCard(
                    product: product,
                    onMore: () => showAppNotice(
                      context,
                      'Product actions are not connected in this prototype.',
                    ),
                  ),
                ),
            const SizedBox(height: 6),
            const _ProductTip(),
          ],
        ),
      ),
      bottomNavigationBar: BusinessVendorBottomNavigation(
        selectedIndex: 1,
        onSelect: (index) {
          if (index == 0) {
            Navigator.of(context).pop();
          } else if (index != 1) {
            showAppNotice(
              context,
              '${index == 2 ? 'Analytics' : 'Settings'} is coming soon.',
            );
          }
        },
      ),
    );
  }

  Widget _filterSelector({
    required int activeCount,
    required int inactiveCount,
    required int outOfStockCount,
  }) {
    final counts = [
      _products.length,
      activeCount,
      inactiveCount,
      outOfStockCount,
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          for (var index = 0; index < _filters.length; index++)
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _selectedFilter = index),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 72),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _selectedFilter == index
                        ? AppColors.onboardingPurple
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        [
                          Icons.grid_view_rounded,
                          Icons.sell_outlined,
                          Icons.pause_circle_outline_rounded,
                          Icons.inventory_2_outlined,
                        ][index],
                        size: 20,
                        color: _selectedFilter == index
                            ? Colors.white
                            : AppColors.deepPurple,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_filters[index]}\n(${counts[index]})',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedFilter == index
                              ? Colors.white
                              : AppColors.deepPurple,
                          fontSize: 10,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            color: AppColors.onboardingPurple,
            size: 56,
          ),
          const SizedBox(height: 10),
          const Text(
            'No products found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            _searchController.text.isEmpty
                ? 'Add products to start managing your inventory.'
                : 'Try a different product name or category.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onMore});

  final BusinessVendorProduct product;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final outOfStock = product.stock == 0;
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE9E0FA)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: AppColors.palePurple,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              product.category.toLowerCase().contains('electronic')
                  ? Icons.watch_rounded
                  : Icons.shopping_bag_outlined,
              size: 38,
              color: AppColors.deepPurple,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF171044),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '₦${product.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Color(0xFF171044),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Stock: ${product.stock}  •  Sold: ${outOfStock ? 60 : 85}',
                  style: const TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: outOfStock
                      ? const Color(0xFFF0E3FF)
                      : const Color(0xFFD8F5E5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  product.status,
                  style: TextStyle(
                    color: outOfStock
                        ? AppColors.deepPurple
                        : const Color(0xFF168B4A),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: onMore,
                tooltip: 'Product actions',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.more_vert, color: AppColors.deepPurple),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductTip extends StatelessWidget {
  const _ProductTip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: AppColors.deepPurple),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Keep your product information up to date to attract more customers.',
              style: TextStyle(
                color: AppColors.deepPurple,
                fontSize: 13,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
