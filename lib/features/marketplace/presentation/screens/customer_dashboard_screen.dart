import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/backend/marketplace_repository.dart';
import '../../../../core/backend/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../../../auth/presentation/screens/auth_session_navigation.dart';
import 'customer_account_screens.dart';
import 'customer_home_sections.dart';

class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({
    required this.customerName,
    required this.email,
    super.key,
  });

  final String customerName;
  final String email;

  @override
  State<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  static const _deliveryCities = [
    'Abuja',
    'Abeokuta',
    'Akure',
    'Asaba',
    'Benin City',
    'Calabar',
    'Enugu',
    'Ibadan',
    'Ilorin',
    'Jos',
    'Kaduna',
    'Kano',
    'Lagos',
    'Maiduguri',
    'Makurdi',
    'Minna',
    'Onitsha',
    'Owerri',
    'Port Harcourt',
    'Sokoto',
    'Uyo',
    'Warri',
    'Yola',
  ];

  static const _sampleProducts = [
    _DemoProduct(
      id: 'headphones',
      name: 'Wireless headphones',
      category: 'Electronics',
      price: 24500,
      icon: Icons.headphones_rounded,
      color: Color(0xFFE9E2FC),
    ),
    _DemoProduct(
      id: 'sneakers',
      name: 'Everyday sneakers',
      category: 'Fashion',
      price: 32000,
      icon: Icons.directions_run_rounded,
      color: Color(0xFFE4F2ED),
    ),
    _DemoProduct(
      id: 'lamp',
      name: 'Modern table lamp',
      category: 'Home',
      price: 18500,
      icon: Icons.light_rounded,
      color: Color(0xFFFFEEDC),
    ),
    _DemoProduct(
      id: 'skincare',
      name: 'Daily skincare set',
      category: 'Beauty',
      price: 12900,
      icon: Icons.spa_rounded,
      color: Color(0xFFF9E5E8),
    ),
    _DemoProduct(
      id: 'speaker',
      name: 'Portable speaker',
      category: 'Electronics',
      price: 27800,
      icon: Icons.speaker_rounded,
      color: Color(0xFFE2ECF8),
    ),
    _DemoProduct(
      id: 'bag',
      name: 'Canvas weekend bag',
      category: 'Fashion',
      price: 16500,
      icon: Icons.shopping_bag_outlined,
      color: Color(0xFFF5EAD9),
    ),
  ];

  final MarketplaceRepository _repository = MarketplaceRepository();
  List<_DemoProduct> _products = _sampleProducts;
  final Map<String, int> _cart = {};
  final Map<String, Map<String, String>> _cartOptions = {};
  final Set<String> _favorites = {};
  int _selectedTab = 0;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  String? _catalogError;
  bool _catalogLoading = false;
  late String _customerName;
  int _activeHeroSlide = 0;
  String? _deliveryCity;
  Timer? _heroTimer;

  List<_ProductCategory> get _categories {
    final names = _products.map((product) => product.category).toSet().toList()
      ..sort();
    return [
      const _ProductCategory('All', Icons.grid_view_rounded),
      for (final name in names) _ProductCategory(name, _categoryIcon(name)),
    ];
  }

  static IconData _categoryIcon(String name) {
    final normalized = name.toLowerCase();
    if (normalized.contains('fashion') || normalized.contains('clothing')) {
      return Icons.checkroom_outlined;
    }
    if (normalized.contains('electronic') || normalized.contains('phone')) {
      return Icons.headphones_outlined;
    }
    if (normalized.contains('home')) return Icons.chair_outlined;
    if (normalized.contains('beauty')) return Icons.spa_outlined;
    if (normalized.contains('grocer') || normalized.contains('food')) {
      return Icons.local_grocery_store_outlined;
    }
    return Icons.category_outlined;
  }

  @override
  void initState() {
    super.initState();
    _customerName = widget.customerName;
    if (SupabaseConfig.isConfigured) _loadLiveProducts();
    _heroTimer = Timer.periodic(const Duration(milliseconds: 6500), (_) {
      if (!mounted) return;
      setState(() {
        _activeHeroSlide = (_activeHeroSlide + 1) % _homeHeroSlides.length;
      });
    });
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadLiveProducts() async {
    setState(() {
      _catalogLoading = true;
      _catalogError = null;
    });
    try {
      final liveProducts = await _repository.getLiveProducts();
      if (!mounted) return;
      setState(() {
        _products = liveProducts
            .map(
              (product) => _DemoProduct(
                id: product.id,
                name: product.name,
                category: product.category,
                price: product.priceKobo / 100,
                icon: _categoryIcon(product.category),
                color: const Color(0xFFE9E2FC),
                imageUrl: product.imageUrl,
                colorOptions: product.colorOptions,
                sizeOptions: product.sizeOptions,
              ),
            )
            .toList();
        _catalogLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _products = [];
        _catalogLoading = false;
        _catalogError = error.toString();
      });
    }
  }

  List<_DemoProduct> get _visibleProducts {
    return _products.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  int get _cartCount =>
      _cart.values.fold(0, (total, quantity) => total + quantity);

  double get _cartTotal {
    return _products.fold(
      0.0,
      (total, product) => total + (product.price * (_cart[product.id] ?? 0)),
    );
  }

  Future<void> _addToCart(_DemoProduct product) async {
    final options = await _selectProductOptions(product);
    if (options == null || !mounted) return;
    final selectedOptions = _cartOptions[product.id];
    if (selectedOptions != null &&
        (selectedOptions['color'] != options['color'] ||
            selectedOptions['size'] != options['size'])) {
      showAppNotice(
        context,
        'Remove this item from your cart before choosing different options.',
      );
      return;
    }
    setState(() {
      _cart.update(product.id, (count) => count + 1, ifAbsent: () => 1);
      _cartOptions[product.id] = options;
    });
    showAppNotice(context, '${product.name} added to your cart.');
  }

  Future<Map<String, String>?> _selectProductOptions(
    _DemoProduct product,
  ) async {
    if (product.colorOptions.isEmpty && product.sizeOptions.isEmpty) {
      return const {};
    }
    return showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _ProductOptionsDialog(product: product),
    );
  }

  void _changeQuantity(_DemoProduct product, int amount) {
    setState(() {
      final quantity = (_cart[product.id] ?? 0) + amount;
      if (quantity <= 0) {
        _cart.remove(product.id);
        _cartOptions.remove(product.id);
      } else {
        _cart[product.id] = quantity;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FB),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTab,
          children: [
            _homePage(),
            _categoriesPage(),
            _cartPage(),
            _profilePage(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          if (index == 1) {
            _openHubsSheet();
          } else {
            setState(() => _selectedTab = index);
          }
        },
        backgroundColor: Colors.white,
        indicatorColor: AppColors.palePurple,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Hubs',
          ),
          NavigationDestination(
            icon: _CartNavigationIcon(count: _cartCount),
            selectedIcon: _CartNavigationIcon(
              count: _cartCount,
              selected: true,
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  Widget _homePage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
      children: [
        _homeHeader(),
        const SizedBox(height: 16),
        _searchField(),
        const SizedBox(height: 16),
        _heroCarousel(),
        const SizedBox(height: 18),
        const _HomeSectionHeading(
          eyebrow: 'START HERE',
          title: 'What would you like to do?',
          centered: true,
        ),
        const SizedBox(height: 8),
        _shortcutRow(),
        const SizedBox(height: 14),
        _curatedProductsHeading(),
        const SizedBox(height: 10),
        _categoryChips(),
        const SizedBox(height: 8),
        if (_catalogLoading)
          const Center(child: CircularProgressIndicator())
        else if (_catalogError != null)
          Text('Products could not be loaded: $_catalogError')
        else
          _productGrid(_visibleProducts),
        const SizedBox(height: 28),
        CustomerHomeSections(
          query: _searchQuery,
          onBrowseProducts: () => setState(() {
            _selectedCategory = 'All';
            _searchQuery = '';
            _selectedTab = 1;
          }),
          onOpenOrders: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const CustomerOrdersScreen(),
            ),
          ),
          onOpenAccount: () => setState(() => _selectedTab = 3),
        ),
        if (!SupabaseConfig.isConfigured)
          const Center(
            child: Text(
              'Sample products for preview',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _homeHeader() {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: SpacimoreBrand()),
            IconButton(
              onPressed: () => setState(() => _selectedTab = 2),
              tooltip: 'Open cart',
              icon: _CartNavigationIcon(count: _cartCount, size: 25),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.palePurple,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.location_on_outlined,
                color: AppColors.deepPurple,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _chooseDeliveryCity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Deliver to',
                        style: TextStyle(color: AppColors.muted, fontSize: 11),
                      ),
                      Text(
                        _deliveryCity ?? 'Select your city',
                        style: TextStyle(
                          color: Color(0xFF4F4268),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: _chooseDeliveryCity,
              tooltip: 'Choose delivery location',
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _chooseDeliveryCity() async {
    final selectedCity = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.7,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Choose your delivery city',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _deliveryCities.length,
                  itemBuilder: (context, index) {
                    final city = _deliveryCities[index];
                    return ListTile(
                      leading: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.deepPurple,
                      ),
                      title: Text(city),
                      trailing: city == _deliveryCity
                          ? const Icon(
                              Icons.check_rounded,
                              color: AppColors.deepPurple,
                            )
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(city),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted && selectedCity != null) {
      setState(() => _deliveryCity = selectedCity);
    }
  }

  Widget _heroCarousel() {
    final slide = _homeHeroSlides[_activeHeroSlide];
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity;
        if (velocity == null || velocity.abs() < 150) return;
        setState(() {
          _activeHeroSlide =
              (_activeHeroSlide + (velocity < 0 ? 1 : -1)) %
              _homeHeroSlides.length;
          if (_activeHeroSlide < 0) _activeHeroSlide += _homeHeroSlides.length;
        });
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Column(
          key: ValueKey(slide.kicker),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(slide.icon, size: 17, color: AppColors.onboardingPurple),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    slide.kicker,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text.rich(
              TextSpan(
                style: const TextStyle(
                  color: Color(0xFF303030),
                  fontSize: 34,
                  height: 1.08,
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  TextSpan(text: '${slide.title}\n'),
                  TextSpan(
                    text: slide.highlight,
                    style: const TextStyle(
                      color: AppColors.onboardingPurple,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              slide.description,
              style: const TextStyle(
                color: Color(0xFF777777),
                fontSize: 15,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                if (slide.primaryAction != null) ...[
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          _openHomeDestination(slide.primaryAction!),
                      child: Text(slide.primaryAction!),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        _openHomeDestination(slide.secondaryAction),
                    child: Text(slide.secondaryAction),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final benefitWidth = (constraints.maxWidth - 8) / 2;
                return Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: [
                    for (final benefit in const [
                      (Icons.verified_outlined, 'Verified Sellers'),
                      (Icons.location_on_outlined, 'Local Fulfilment'),
                      (Icons.card_giftcard_outlined, 'Rewards on every order'),
                      (Icons.lock_outline_rounded, 'Secure Payments'),
                    ])
                      SizedBox(
                        width: benefitWidth,
                        child: Row(
                          children: [
                            Icon(
                              benefit.$1,
                              color: AppColors.onboardingPurple,
                              size: 15,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                benefit.$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.deepPurple,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: AspectRatio(
                aspectRatio: 1.28,
                child: Image.asset(
                  slide.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: AppColors.palePurple,
                    child: Icon(
                      Icons.storefront_outlined,
                      color: AppColors.deepPurple,
                      size: 72,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < _homeHeroSlides.length; index++)
                  GestureDetector(
                    onTap: () => setState(() => _activeHeroSlide = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: index == _activeHeroSlide ? 23 : 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: index == _activeHeroSlide
                            ? AppColors.deepPurple
                            : AppColors.palePurple,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _shortcutRow() {
    return SizedBox(
      height: 198,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _homeShortcuts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final shortcut = _homeShortcuts[index];
          return SizedBox(
            width: 150,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _openHomeDestination(shortcut.title),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE5E7E9)),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Expanded(
                      child: Image.asset(
                        shortcut.image,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 9,
                      ),
                      child: Column(
                        children: [
                          Text(
                            shortcut.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF303030),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            shortcut.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 10,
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
        },
      ),
    );
  }

  Widget _curatedProductsHeading() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Expanded(
          child: _HomeSectionHeading(
            eyebrow: 'CURATED FOR YOU',
            title: 'Popular Near you',
          ),
        ),
        TextButton(
          onPressed: () => setState(() {
            _selectedCategory = 'All';
            _searchQuery = '';
            _selectedTab = 1;
          }),
          child: const Text('See all products'),
        ),
      ],
    );
  }

  void _openHomeDestination(String destination) {
    if (destination.toLowerCase().contains('shop')) {
      setState(() {
        _selectedCategory = 'All';
        _searchQuery = '';
        _selectedTab = 1;
      });
      return;
    }
    showAppNotice(context, '$destination is coming to the mobile app soon.');
  }

  void _openHubsSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explore hubs',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final tileWidth = (constraints.maxWidth - 8) / 2;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final hub in const [
                        (Icons.storefront_outlined, 'Marketplace'),
                        (Icons.handyman_outlined, 'Artisans'),
                        (Icons.restaurant_outlined, 'Order Food'),
                        (Icons.warehouse_outlined, 'Find Storage'),
                        (Icons.people_outline_rounded, 'Agents'),
                        (Icons.card_giftcard_outlined, 'Earn Rewards'),
                      ])
                        SizedBox(
                          width: tileWidth,
                          height: 58,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              if (hub.$2 == 'Marketplace') {
                                setState(() => _selectedTab = 1);
                              } else {
                                showAppNotice(
                                  context,
                                  '${hub.$2} is coming to the mobile app soon.',
                                );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFFE8E8E8),
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    hub.$1,
                                    color: AppColors.deepPurple,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      hub.$2,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _brandHeader() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.palePurple,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.shopping_bag_rounded,
            color: AppColors.deepPurple,
            size: 25,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                color: Color(0xFF24212B),
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
              children: [
                TextSpan(text: 'Spaci'),
                TextSpan(
                  text: 'More',
                  style: TextStyle(color: AppColors.deepPurple),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          onPressed: () => setState(() => _selectedTab = 2),
          tooltip: 'Open cart',
          icon: _CartNavigationIcon(count: _cartCount, size: 26),
        ),
      ],
    );
  }

  Widget _searchField() {
    return SizedBox(
      height: 46,
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Search products, services and storage',
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _categoryChips() {
    return SizedBox(
      height: 43,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final selected = category.name == _selectedCategory;
          return ChoiceChip(
            label: Text(category.name),
            selected: selected,
            onSelected: (_) => setState(() {
              _selectedCategory = category.name;
            }),
            selectedColor: AppColors.deepPurple,
            side: BorderSide.none,
            labelStyle: TextStyle(
              color: selected ? Colors.white : const Color(0xFF333333),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 12,
            ),
            backgroundColor: const Color(0xFFE2E2E2),
          );
        },
      ),
    );
  }

  Widget _productGrid(List<_DemoProduct> products) {
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: Text(
            'No nearby products match this selection yet.',
            style: TextStyle(color: AppColors.muted),
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return _ProductCard(
          product: product,
          favorite: _favorites.contains(product.id),
          onFavorite: () => setState(() {
            if (!_favorites.add(product.id)) _favorites.remove(product.id);
          }),
          onAdd: () => _addToCart(product),
        );
      },
    );
  }

  Widget _categoriesPage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        _brandHeader(),
        const SizedBox(height: 22),
        const Text(
          'Explore categories',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        const Text(
          'Browse a collection of everyday favourites.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        for (final category in _categories.skip(1)) ...[
          Card(
            color: Colors.white,
            elevation: 0,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.palePurple,
                child: Icon(category.icon, color: AppColors.deepPurple),
              ),
              title: Text(category.name),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                setState(() {
                  _selectedCategory = category.name;
                  _selectedTab = 0;
                });
              },
            ),
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 14),
        _productGrid(_visibleProducts),
      ],
    );
  }

  Widget _cartPage() {
    final items = _products
        .where((product) => (_cart[product.id] ?? 0) > 0)
        .toList();
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.onboardingPurple,
                size: 70,
              ),
              const SizedBox(height: 14),
              const Text(
                'Your cart is waiting',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add something you like and it will show up here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => setState(() => _selectedTab = 0),
                child: const Text('Start shopping'),
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        _brandHeader(),
        const SizedBox(height: 22),
        Text(
          'Your cart ($_cartCount)',
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        for (final product in items) ...[
          _CartItem(
            product: product,
            quantity: _cart[product.id]!,
            onMinus: () => _changeQuantity(product, -1),
            onPlus: () => _changeQuantity(product, 1),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Items subtotal',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              _formatPrice(_cartTotal),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () async {
            final paid = await Navigator.of(context).push<bool>(
              MaterialPageRoute<bool>(
                builder: (_) => CheckoutScreen(
                  items: _cart.entries
                      .map(
                        (entry) => CheckoutItem(
                          productId: entry.key,
                          name: _products
                              .firstWhere((product) => product.id == entry.key)
                              .name,
                          color: _cartOptions[entry.key]?['color'],
                          size: _cartOptions[entry.key]?['size'],
                          quantity: entry.value,
                        ),
                      )
                      .toList(),
                ),
              ),
            );
            if (mounted && paid == true) {
              setState(() {
                _cart.clear();
                _cartOptions.clear();
              });
            }
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.deepPurple,
            minimumSize: const Size.fromHeight(50),
          ),
          child: const Text('Continue to checkout'),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Delivery fees, final prices and stock are verified at checkout.',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _profilePage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        _brandHeader(),
        const SizedBox(height: 28),
        CircleAvatar(
          radius: 42,
          backgroundColor: AppColors.palePurple,
          child: Text(
            _customerName.isEmpty ? 'C' : _customerName[0].toUpperCase(),
            style: const TextStyle(
              color: AppColors.deepPurple,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _customerName.isEmpty ? 'Customer' : _customerName,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
        ),
        Text(
          widget.email,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.palePurple,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Your account profile is shared with SpaciMore web.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.deepPurple, fontSize: 13),
          ),
        ),
        const SizedBox(height: 18),
        if (SupabaseConfig.isConfigured)
          Card(
            color: Colors.white,
            elevation: 0,
            child: ListTile(
              leading: const Icon(
                Icons.edit_outlined,
                color: AppColors.deepPurple,
              ),
              title: const Text('Edit profile'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                final name = await Navigator.of(context).push<String>(
                  MaterialPageRoute<String>(
                    builder: (_) => const CustomerProfileScreen(),
                  ),
                );
                if (mounted && name != null) {
                  setState(() => _customerName = name);
                }
              },
            ),
          ),
        for (final item in const [
          (Icons.receipt_long_outlined, 'My orders'),
          (Icons.location_on_outlined, 'Delivery addresses'),
          (Icons.favorite_border_rounded, 'Saved items'),
          (Icons.help_outline_rounded, 'Help and support'),
        ])
          Card(
            color: Colors.white,
            elevation: 0,
            child: ListTile(
              leading: Icon(item.$1, color: AppColors.deepPurple),
              title: Text(item.$2),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                if (item.$2 == 'My orders') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CustomerOrdersScreen(),
                    ),
                  );
                } else {
                  showAppNotice(
                    context,
                    '${item.$2} is not available on the SpaciMore web account yet.',
                  );
                }
              },
            ),
          ),
        Card(
          color: Colors.white,
          elevation: 0,
          child: ListTile(
            leading: const Icon(
              Icons.notifications_outlined,
              color: AppColors.deepPurple,
            ),
            title: const Text('Notifications'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CustomerNotificationsScreen(),
              ),
            ),
          ),
        ),
        Card(
          color: Colors.white,
          elevation: 0,
          child: ListTile(
            leading: const Icon(Icons.logout, color: AppColors.deepPurple),
            title: const Text('Sign out'),
            onTap: () => signOutToWelcome(context),
          ),
        ),
      ],
    );
  }
}

const _homeHeroSlides = <_HomeHeroSlide>[
  _HomeHeroSlide(
    kicker: 'One Marketplace, Every Opportunity',
    title: 'Buy, sell and grow',
    highlight: 'together.',
    description: 'Discover trusted products and services, store goods nearby, and earn from every connection you make.',
    primaryAction: 'Shop Now',
    secondaryAction: 'Be a Vendor',
    image: 'assets/images/home-hero-shopping.webp',
    icon: Icons.storefront_outlined,
  ),
  _HomeHeroSlide(
    kicker: 'Local Skills, Trusted Professionals',
    title: 'Book a service',
    highlight: 'near you.',
    description: 'Find reliable artisans for repairs, installations and everyday jobs, or offer the skills you already have.',
    primaryAction: 'Book a Service',
    secondaryAction: 'Be an Artisan',
    image: 'assets/images/home-hero-construction.webp',
    icon: Icons.handyman_outlined,
  ),
  _HomeHeroSlide(
    kicker: 'Space When and Where You Need It',
    title: 'Rent storage',
    highlight: 'or earn from space.',
    description: 'Find secure nearby storage for your goods, or list available space and turn unused rooms into income.',
    primaryAction: 'Find Storage',
    secondaryAction: 'List Your Space',
    image: 'assets/images/home-hero-storage.webp',
    icon: Icons.warehouse_outlined,
  ),
  _HomeHeroSlide(
    kicker: 'Connect People, Properties and Opportunity',
    title: 'Become a trusted',
    highlight: 'agent.',
    description: 'Help people find landlords, properties and vehicle dealers while earning on every successful connection.',
    secondaryAction: 'Become an Agent',
    image: 'assets/images/home-hero-agent.webp',
    icon: Icons.people_outline_rounded,
  ),
  _HomeHeroSlide(
    kicker: 'Share More, Earn Everywhere',
    title: 'Grow with',
    highlight: 'affiliate marketing.',
    description: 'Recommend products and services you trust, share your unique links and earn rewards from every conversion.',
    primaryAction: 'Start Sharing',
    secondaryAction: 'Become an Affiliate',
    image: 'assets/images/home-hero-affiliate.webp',
    icon: Icons.link_rounded,
  ),
  _HomeHeroSlide(
    kicker: 'Every Order Counts',
    title: 'Earn rewards',
    highlight: 'and vouchers.',
    description: 'Shop, refer and complete everyday activities to unlock vouchers, rewards and more value from SpaciMore.',
    primaryAction: 'Explore Rewards',
    secondaryAction: 'Get Started',
    image: 'assets/images/home-hero-rewards.webp',
    icon: Icons.card_giftcard_outlined,
  ),
];

const _homeShortcuts = <_HomeShortcut>[
  _HomeShortcut(
    title: 'Shop',
    subtitle: 'Great local products',
    image: 'assets/images/home-hero-shopping.webp',
  ),
  _HomeShortcut(
    title: 'Book A Pro',
    subtitle: 'Trusted local artisans',
    image: 'assets/images/home-hero-construction.webp',
  ),
  _HomeShortcut(
    title: 'Order Food',
    subtitle: 'Restaurants across Nigeria',
    image: 'assets/images/home-hero-shopping.webp',
  ),
  _HomeShortcut(
    title: 'Find Storage',
    subtitle: 'Space when you need it',
    image: 'assets/images/home-hero-storage.webp',
  ),
  _HomeShortcut(
    title: 'Agents',
    subtitle: 'Products and inspections',
    image: 'assets/images/home-hero-agent.webp',
  ),
  _HomeShortcut(
    title: 'Earn Rewards',
    subtitle: 'Share & get paid',
    image: 'assets/images/home-hero-affiliate.webp',
  ),
  _HomeShortcut(
    title: 'Spacekoins',
    subtitle: 'Vouchers and coins',
    image: 'assets/images/home-hero-rewards.webp',
  ),
];

class _HomeHeroSlide {
  const _HomeHeroSlide({
    required this.kicker,
    required this.title,
    required this.highlight,
    required this.description,
    required this.secondaryAction,
    required this.image,
    required this.icon,
    this.primaryAction,
  });

  final String kicker;
  final String title;
  final String highlight;
  final String description;
  final String? primaryAction;
  final String secondaryAction;
  final String image;
  final IconData icon;
}

class _HomeShortcut {
  const _HomeShortcut({
    required this.title,
    required this.subtitle,
    required this.image,
  });

  final String title;
  final String subtitle;
  final String image;
}

class _HomeSectionHeading extends StatelessWidget {
  const _HomeSectionHeading({
    required this.eyebrow,
    required this.title,
    this.centered = false,
  });

  final String eyebrow;
  final String title;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: const TextStyle(
            color: Color(0xFF7147D9),
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: const TextStyle(
            color: Color(0xFF454545),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ProductCategory {
  const _ProductCategory(this.name, this.icon);

  final String name;
  final IconData icon;
}

class _DemoProduct {
  const _DemoProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.icon,
    required this.color,
    this.imageUrl,
    this.colorOptions = const [],
    this.sizeOptions = const [],
  });

  final String id;
  final String name;
  final String category;
  final num price;
  final IconData icon;
  final Color color;
  final String? imageUrl;
  final List<String> colorOptions;
  final List<String> sizeOptions;
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.favorite,
    required this.onFavorite,
    required this.onAdd,
  });

  final _DemoProduct product;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: product.color,
                  child: product.imageUrl == null
                      ? Icon(
                          product.icon,
                          color: AppColors.deepPurple,
                          size: 54,
                        )
                      : Image.network(
                          product.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            product.icon,
                            color: AppColors.deepPurple,
                            size: 54,
                          ),
                        ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: IconButton(
                    onPressed: onFavorite,
                    tooltip: favorite ? 'Remove from saved items' : 'Save item',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.9),
                    ),
                    icon: Icon(
                      favorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: favorite ? Colors.redAccent : AppColors.muted,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatPrice(product.price),
                  style: const TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: OutlinedButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add_shopping_cart, size: 16),
                    label: const Text('Add'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepPurple,
                      side: const BorderSide(color: AppColors.palePurple),
                      padding: EdgeInsets.zero,
                      textStyle: const TextStyle(fontSize: 12),
                    ),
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

class _CartItem extends StatelessWidget {
  const _CartItem({
    required this.product,
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  final _DemoProduct product;
  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: product.color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(product.icon, color: AppColors.deepPurple, size: 30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatPrice(product.price),
                    style: const TextStyle(
                      color: AppColors.deepPurple,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onMinus,
              tooltip: 'Decrease quantity',
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text(
              '$quantity',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            IconButton(
              onPressed: onPlus,
              tooltip: 'Increase quantity',
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartNavigationIcon extends StatelessWidget {
  const _CartNavigationIcon({
    required this.count,
    this.selected = false,
    this.size = 24,
  });

  final int count;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.center,
            child: Icon(
              selected
                  ? Icons.shopping_cart_rounded
                  : Icons.shopping_cart_outlined,
              size: size,
            ),
          ),
          if (count > 0)
            Positioned(
              right: -3,
              top: -3,
              child: Container(
                padding: const EdgeInsets.all(3),
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                decoration: const BoxDecoration(
                  color: AppColors.deepPurple,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  count > 9 ? '9+' : '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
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

class _ProductOptionsDialog extends StatefulWidget {
  const _ProductOptionsDialog({required this.product});

  final _DemoProduct product;

  @override
  State<_ProductOptionsDialog> createState() => _ProductOptionsDialogState();
}

class _ProductOptionsDialogState extends State<_ProductOptionsDialog> {
  String? _color;
  String? _size;

  void _finishSelection() {
    final options = <String, String>{};
    final color = _color;
    final size = _size;
    if (color != null) options['color'] = color;
    if (size != null) options['size'] = size;
    Navigator.of(context).pop(options);
  }

  @override
  Widget build(BuildContext context) {
    final canAdd =
        (widget.product.colorOptions.isEmpty || _color != null) &&
        (widget.product.sizeOptions.isEmpty || _size != null);
    return AlertDialog(
      title: Text(widget.product.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.product.colorOptions.isNotEmpty)
            DropdownButtonFormField<String>(
              initialValue: _color,
              decoration: const InputDecoration(labelText: 'Color'),
              items: widget.product.colorOptions
                  .map(
                    (option) =>
                        DropdownMenuItem(value: option, child: Text(option)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _color = value),
            ),
          if (widget.product.sizeOptions.isNotEmpty)
            DropdownButtonFormField<String>(
              initialValue: _size,
              decoration: const InputDecoration(labelText: 'Size'),
              items: widget.product.sizeOptions
                  .map(
                    (option) =>
                        DropdownMenuItem(value: option, child: Text(option)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _size = value),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: canAdd ? _finishSelection : null,
          child: const Text('Add to cart'),
        ),
      ],
    );
  }
}

String _formatPrice(num price) {
  final parts = price.toStringAsFixed(2).split('.');
  final grouped = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final decimal = parts.last == '00' ? '' : '.${parts.last}';
  return '₦$grouped$decimal';
}
