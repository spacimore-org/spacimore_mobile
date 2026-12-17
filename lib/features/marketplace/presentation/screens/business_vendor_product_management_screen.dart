import 'package:material_ui/material_ui.dart';

import '../../../../core/backend/marketplace_repository.dart';
import '../../../../core/backend/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/business_vendor_product.dart';
import 'business_vendor_add_product_screen.dart';
import 'business_vendor_components.dart';
import 'customer_account_screens.dart';
import 'vendor_analytics_screen.dart';
import 'vendor_profile_screen.dart';

class BusinessVendorProductManagementScreen extends StatefulWidget {
  const BusinessVendorProductManagementScreen({
    required this.storeName,
    required this.initialProducts,
    this.openAddProductOnStart = false,
    this.repository,
    super.key,
  });

  final String storeName;
  final List<BusinessVendorProduct> initialProducts;
  final bool openAddProductOnStart;
  final MarketplaceRepository? repository;

  @override
  State<BusinessVendorProductManagementScreen> createState() =>
      _BusinessVendorProductManagementScreenState();
}

class _BusinessVendorProductManagementScreenState
    extends State<BusinessVendorProductManagementScreen> {
  late final List<BusinessVendorProduct> _products;
  late final MarketplaceRepository _repository;
  final _searchController = TextEditingController();
  int _selectedFilter = 0;

  void _openAnalytics() {
    if (!SupabaseConfig.isConfigured) {
      showAppNotice(context, 'Connect your vendor account to view analytics.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VendorAnalyticsScreen(repository: _repository),
      ),
    );
  }

  void _openProfile() {
    if (!SupabaseConfig.isConfigured) {
      showAppNotice(
        context,
        'Connect your vendor account to edit your profile.',
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VendorProfileScreen(repository: _repository),
      ),
    );
  }

  static const _filters = [
    'All Products',
    'Active',
    'Pending review',
    'Draft',
    'Rejected',
    'Archived',
    'Out of Stock',
  ];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MarketplaceRepository();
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
        builder: (_) => BusinessVendorAddProductScreen(
          storeName: widget.storeName,
          repository: _repository,
        ),
      ),
    );
    if (!mounted || product == null) return;
    setState(() => _products.insert(0, product));
  }

  Future<void> _editProduct(BusinessVendorProduct product) async {
    try {
      final row = await _repository.getVendorProduct(product.id!);
      if (!mounted) return;
      final updated = await Navigator.of(context).push<BusinessVendorProduct>(
        MaterialPageRoute<BusinessVendorProduct>(
          builder: (_) => BusinessVendorAddProductScreen(
            storeName: widget.storeName,
            product: row,
            repository: _repository,
          ),
        ),
      );
      if (!mounted || updated == null) return;
      final index = _products.indexOf(product);
      if (index >= 0) setState(() => _products[index] = updated);
    } catch (error) {
      if (mounted) showAppNotice(context, error.toString());
    }
  }

  Future<void> _productActions(BusinessVendorProduct product) async {
    final id = product.id;
    if (id == null) {
      showAppNotice(
        context,
        'Product actions require a connected vendor account.',
      );
      return;
    }
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (['Active', 'Draft', 'Rejected'].contains(product.status))
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit product'),
                onTap: () => Navigator.pop(context, 'edit'),
              ),
            if (product.status != 'Archived')
              ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: const Text('Update stock'),
                onTap: () => Navigator.pop(context, 'stock'),
              ),
            if (product.status == 'Draft' || product.status == 'Rejected')
              ListTile(
                leading: const Icon(Icons.send_outlined),
                title: const Text('Submit for review'),
                onTap: () => Navigator.pop(context, 'submit'),
              ),
            if (product.status == 'Draft' || product.status == 'Rejected')
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Delete product'),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'edit') {
      await _editProduct(product);
      return;
    }
    if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete product?'),
          content: const Text('This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      try {
        await _repository.deleteVendorProduct(id);
        if (mounted) setState(() => _products.remove(product));
      } catch (error) {
        if (mounted) showAppNotice(context, error.toString());
      }
      return;
    }
    int? stock;
    if (action == 'stock') {
      stock = await _askForStock(product.stock);
      if (!mounted || stock == null) return;
    }
    try {
      if (action == 'stock') {
        await _repository.updateVendorProductStock(id, stock!);
      } else {
        await _repository.submitVendorProduct(id);
      }
      if (!mounted) return;
      final index = _products.indexOf(product);
      if (index >= 0) {
        setState(() {
          _products[index] = BusinessVendorProduct(
            id: product.id,
            name: product.name,
            category: product.category,
            price: product.price,
            stock: stock ?? product.stock,
            description: product.description,
            imageUrl: product.imageUrl,
            isActive: product.isActive,
            persistedStatus: action == 'submit'
                ? 'Pending review'
                : product.persistedStatus,
            reviewNote: action == 'submit' ? null : product.reviewNote,
          );
        });
      }
      showAppNotice(
        context,
        action == 'submit' ? 'Submitted for review.' : 'Stock updated.',
      );
    } catch (error) {
      if (mounted) showAppNotice(context, error.toString());
    }
  }

  Future<int?> _askForStock(int initialStock) async {
    return showDialog<int>(
      context: context,
      builder: (_) => _StockDialog(initialStock: initialStock),
    );
  }

  List<BusinessVendorProduct> get _visibleProducts {
    final query = _searchController.text.trim().toLowerCase();
    return _products.where((product) {
      final matchesQuery =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      final matchesFilter = switch (_selectedFilter) {
        0 => true,
        6 => product.stock == 0,
        _ => product.status == _filters[_selectedFilter],
      };
      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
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
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CustomerNotificationsScreen(),
                    ),
                  ),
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
            _filterSelector(),
            const SizedBox(height: 16),
            if (_visibleProducts.isEmpty)
              _emptyState()
            else
              for (final product in _visibleProducts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ProductCard(
                    product: product,
                    onMore: () => _productActions(product),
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
          } else if (index == 2) {
            _openAnalytics();
          } else if (index == 3) {
            _openProfile();
          }
        },
      ),
    );
  }

  Widget _filterSelector() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (var index = 0; index < _filters.length; index++)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(_filters[index]),
              selected: _selectedFilter == index,
              onSelected: (_) => setState(() => _selectedFilter = index),
            ),
          ),
      ],
    ),
  );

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

class _StockDialog extends StatefulWidget {
  const _StockDialog({required this.initialStock});

  final int initialStock;

  @override
  State<_StockDialog> createState() => _StockDialogState();
}

class _StockDialogState extends State<_StockDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialStock}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update stock'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Quantity'),
          validator: (value) {
            if (!RegExp(r'^\d{1,6}$').hasMatch(value ?? '')) {
              return 'Enter a whole number from 0 to 999999.';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, int.parse(_controller.text));
            }
          },
          child: const Text('Save'),
        ),
      ],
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
            child: product.imageUrl == null
                ? Icon(
                    product.category.toLowerCase().contains('electronic')
                        ? Icons.watch_rounded
                        : Icons.shopping_bag_outlined,
                    size: 38,
                    color: AppColors.deepPurple,
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.deepPurple,
                      ),
                    ),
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
                  product.id == null
                      ? 'Stock: ${product.stock}  •  Sold: ${outOfStock ? 60 : 85}'
                      : 'Stock: ${product.stock}',
                  style: const TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 12,
                  ),
                ),
                if (product.status == 'Rejected' &&
                    product.reviewNote != null &&
                    product.reviewNote!.isNotEmpty)
                  Text('Review reason: ${product.reviewNote}'),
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
