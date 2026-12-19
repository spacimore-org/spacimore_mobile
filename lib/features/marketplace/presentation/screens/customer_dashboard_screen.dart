import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/backend/marketplace_repository.dart';
import '../../../../core/backend/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../../../auth/presentation/screens/auth_session_navigation.dart';
import 'customer_account_screens.dart';
import 'customer_vertical_screens.dart';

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
      id: 'fresh-market-basket',
      name: 'Fresh market produce basket',
      category: 'Groceries',
      price: 8500,
      previousPrice: 10000,
      location: 'Benin City, Edo',
      imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=440&q=80',
      icon: Icons.shopping_basket_outlined,
      color: Color(0xFFE4F2ED),
    ),
    _DemoProduct(
      id: 'sneakers',
      name: 'Everyday running sneakers',
      category: 'Fashion',
      price: 18900,
      previousPrice: 27900,
      location: 'Benin City, Edo',
      imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=440&q=80',
      icon: Icons.checkroom_outlined,
      color: Color(0xFFE4F2ED),
    ),
    _DemoProduct(
      id: 'headphones',
      name: 'Wireless over-ear headphones',
      category: 'Electronics',
      price: 32900,
      previousPrice: 45900,
      location: 'Benin City, Edo',
      imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=440&q=80',
      icon: Icons.headphones_rounded,
      color: Color(0xFFE9E2FC),
    ),
    _DemoProduct(
      id: 'chair',
      name: 'Minimal lounge accent chair',
      category: 'Home',
      price: 89500,
      previousPrice: 119000,
      location: 'Benin City, Edo',
      imageUrl: 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=440&q=80',
      icon: Icons.chair_outlined,
      color: Color(0xFFFFEEDC),
    ),
    _DemoProduct(
      id: 'phone',
      name: 'Smartphone with all-day battery',
      category: 'Electronics',
      price: 184900,
      previousPrice: 219900,
      location: 'Benin City, Edo',
      imageUrl: 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=440&q=80',
      icon: Icons.phone_android_rounded,
      color: Color(0xFFE2ECF8),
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
  final TextEditingController _homeSearchController = TextEditingController();
  final TextEditingController _marketplaceSearchController =
      TextEditingController();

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
  }

  @override
  void dispose() {
    _homeSearchController.dispose();
    _marketplaceSearchController.dispose();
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
                description: product.description,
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
      key: const ValueKey('customer-home-scroll'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _homeHeader(),
        const SizedBox(height: 12),
        _searchField(hint: 'Search products...', onHome: true),
        const SizedBox(height: 18),
        _heroCarousel(),
        const SizedBox(height: 22),
        const _HomeSectionHeading(
          eyebrow: 'EXPLORE SPACIMORE',
          title: 'What are you looking for?',
        ),
        const SizedBox(height: 12),
        _shortcutRow(),
        const SizedBox(height: 24),
        _buildHomeProductShelf(),
        const SizedBox(height: 22),
        _buildHomeListingShelf(
          title: 'Popular professionals',
          eyebrow: 'LOCAL SKILLS. TRUSTED PROFESSIONALS.',
          listings: customerServiceListings,
          icon: Icons.handyman_outlined,
          storageListing: false,
          destination: 'Artisans',
        ),
        const SizedBox(height: 22),
        _buildHomeListingShelf(
          title: 'Popular restaurants',
          eyebrow: 'FROM LOCAL KITCHENS TO YOUR DOOR',
          listings: customerRestaurantListings,
          icon: Icons.restaurant_outlined,
          storageListing: false,
          destination: 'Food',
        ),
        const SizedBox(height: 22),
        _buildHomeListingShelf(
          title: 'Storage spaces to explore',
          eyebrow: 'STORE CLOSER. DELIVER FASTER.',
          listings: customerStorageListings,
          icon: Icons.warehouse_outlined,
          storageListing: true,
          destination: 'Storage',
        ),
      ],
    );
  }

  Widget _buildHomeProductShelf() {
    final products = _products.take(6).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _homeShelfHeading(
          eyebrow: "TODAY'S TOP PICKS",
          title: 'Popular products',
          onSeeAll: () => _openHomeDestination('Marketplace'),
        ),
        const SizedBox(height: 10),
        if (_catalogLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 22),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_catalogError != null)
          Text(
            'Products could not be loaded: $_catalogError',
            style: const TextStyle(color: AppColors.muted),
          )
        else if (products.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Text(
              'No products are available right now.',
              style: TextStyle(color: AppColors.muted),
            ),
          )
        else
          SizedBox(
            height: 245,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final product = products[index];
                return SizedBox(
                  width: 166,
                  child: _ProductCard(
                    product: product,
                    favorite: _favorites.contains(product.id),
                    onFavorite: () => setState(() {
                      if (!_favorites.add(product.id)) {
                        _favorites.remove(product.id);
                      }
                    }),
                    onAdd: () => _addToCart(product),
                    onDetails: () => _showProductDetails(product),
                  ),
                );
              },
            ),
          ),
        if (!SupabaseConfig.isConfigured)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Sample products for preview',
              style: TextStyle(color: AppColors.muted, fontSize: 10),
            ),
          ),
      ],
    );
  }

  Widget _buildHomeListingShelf({
    required String title,
    required String eyebrow,
    required List<CustomerListing> listings,
    required IconData icon,
    required bool storageListing,
    required String destination,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _homeShelfHeading(
          eyebrow: eyebrow,
          title: title,
          onSeeAll: () => _openHomeDestination(destination),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 218,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: listings.take(5).length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) => SizedBox(
              width: 176,
              child: CustomerDiscoveryCard(
                listing: listings[index],
                icon: icon,
                storageListing: storageListing,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        CustomerListingDetailScreen(listing: listings[index]),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'Preview listings · confirm availability with support',
            style: TextStyle(color: AppColors.muted, fontSize: 10),
          ),
        ),
      ],
    );
  }

  Widget _homeShelfHeading({
    required String eyebrow,
    required String title,
    required VoidCallback onSeeAll,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _HomeSectionHeading(eyebrow: eyebrow, title: title),
        ),
        TextButton(onPressed: onSeeAll, child: const Text('See all')),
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
        duration: const Duration(milliseconds: 250),
        child: SizedBox(
          key: ValueKey(slide.title),
          height: 205,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (slide.image.startsWith('assets/'))
                  Image.asset(
                    slide.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _promoFallback(),
                  )
                else
                  Image.network(
                    slide.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _promoFallback(),
                  ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xCC201A31),
                        Color(0xA8201A31),
                        Color(0x12201A31),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 15, 17, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(slide.icon, color: Colors.white, size: 17),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              slide.kicker.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        slide.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          height: 1.12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        slide.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 7),
                      TextButton.icon(
                        onPressed: () =>
                            _openHomeDestination(slide.destination),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          minimumSize: const Size(0, 30),
                          visualDensity: VisualDensity.compact,
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        label: Text(slide.action),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Row(
                    children: [
                      for (
                        var index = 0;
                        index < _homeHeroSlides.length;
                        index++
                      )
                        GestureDetector(
                          onTap: () => setState(() => _activeHeroSlide = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: index == _activeHeroSlide ? 18 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: index == _activeHeroSlide
                                  ? Colors.white
                                  : Colors.white54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _promoFallback() => const ColoredBox(
    color: AppColors.deepPurple,
    child: Center(
      child: Icon(Icons.storefront_outlined, color: Colors.white, size: 56),
    ),
  );

  Widget _shortcutRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final destination in _hubDestinations)
              SizedBox(
                width: width,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () => _openHomeDestination(destination.title),
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE9E6EE)),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.palePurple,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              destination.icon,
                              color: AppColors.deepPurple,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  destination.title,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  destination.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 9,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _openHomeDestination(String destination) {
    if (destination == 'Marketplace' || destination == 'Shop') {
      setState(() {
        _selectedCategory = 'All';
        _searchQuery = '';
        _homeSearchController.clear();
        _marketplaceSearchController.clear();
        _selectedTab = 1;
      });
      return;
    }
    final Widget screen;
    switch (destination) {
      case 'Artisans':
      case 'Book a Pro':
        screen = const CustomerServicesScreen();
      case 'Food':
      case 'Order Food':
        screen = const CustomerFoodScreen();
      case 'Storage':
        screen = const CustomerStorageScreen();
      default:
        showAppNotice(
          context,
          '$destination is coming to the mobile app soon.',
        );
        return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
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
                      for (final hub in _hubDestinations)
                        SizedBox(
                          width: tileWidth,
                          height: 58,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              _openHomeDestination(hub.title);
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
                                    hub.icon,
                                    color: AppColors.deepPurple,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      hub.title,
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

  Widget _searchField({required String hint, required bool onHome}) {
    final controller = onHome
        ? _homeSearchController
        : _marketplaceSearchController;
    final otherController = onHome
        ? _marketplaceSearchController
        : _homeSearchController;
    return SizedBox(
      height: 46,
      child: TextField(
        controller: controller,
        onChanged: (value) {
          setState(() => _searchQuery = value);
          if (otherController.text != value) {
            otherController.value = TextEditingValue(
              text: value,
              selection: TextSelection.collapsed(offset: value.length),
            );
          }
        },
        onSubmitted: (_) => setState(() => _selectedTab = 1),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hint,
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
          onDetails: () => _showProductDetails(product),
        );
      },
    );
  }

  void _showProductDetails(_DemoProduct product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _CustomerProductDetailScreen(
          product: product,
          onAddToCart: () => _addToCart(product),
        ),
      ),
    );
  }

  Widget _categoriesPage() {
    return ListView(
      key: const ValueKey('customer-marketplace-scroll'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        _homeHeader(),
        const SizedBox(height: 12),
        _searchField(hint: 'Search products...', onHome: false),
        const SizedBox(height: 18),
        _heroCarousel(),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: _HomeSectionHeading(
                eyebrow: "TODAY'S TOP PICKS",
                title: 'Popular products',
              ),
            ),
            TextButton(
              onPressed: () => setState(() {
                _selectedCategory = 'All';
                _searchQuery = '';
                _homeSearchController.clear();
                _marketplaceSearchController.clear();
              }),
              child: const Text('Clear filters'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _categoryChips(),
        const SizedBox(height: 8),
        if (_catalogLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_catalogError != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Text(
                  'Products could not be loaded: $_catalogError',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _loadLiveProducts,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try again'),
                ),
              ],
            ),
          )
        else
          _productGrid(_visibleProducts),
        if (!SupabaseConfig.isConfigured) ...[
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Sample products for preview',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
        ],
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
          (Icons.description_outlined, 'Terms of Service'),
          (Icons.privacy_tip_outlined, 'Privacy Policy'),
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
                } else if (item.$2 == 'Help and support' ||
                    item.$2 == 'Terms of Service' ||
                    item.$2 == 'Privacy Policy') {
                  _openAccountResource(item.$2);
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

  Future<void> _openAccountResource(String label) async {
    final Uri uri;
    if (label == 'Help and support') {
      uri = Uri(
        scheme: 'mailto',
        path: 'support@spacimore.com',
        queryParameters: {'subject': 'SpaciMore customer support'},
      );
    } else {
      uri = Uri.https(
        'spacimore.com',
        label == 'Terms of Service' ? '/terms' : '/privacy-policy',
      );
    }

    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
          mounted) {
        showAppNotice(context, '$label could not be opened.');
      }
    } catch (error) {
      if (mounted) showAppNotice(context, '$label could not be opened: $error');
    }
  }
}

class _CustomerProductDetailScreen extends StatelessWidget {
  const _CustomerProductDetailScreen({
    required this.product,
    required this.onAddToCart,
  });

  final _DemoProduct product;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7FB),
        title: const Text('Marketplace'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 300,
              child: product.imageUrl == null
                  ? ColoredBox(
                      color: product.color,
                      child: Icon(
                        product.icon,
                        color: AppColors.deepPurple,
                        size: 72,
                      ),
                    )
                  : Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: product.color,
                        child: Icon(
                          product.icon,
                          color: AppColors.deepPurple,
                          size: 72,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            product.category.toUpperCase(),
            style: const TextStyle(
              color: AppColors.deepPurple,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          if (product.location != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 17,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 4),
                Text(
                  product.location!,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(
            _formatPrice(product.price),
            style: const TextStyle(
              color: AppColors.deepPurple,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (product.description.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              product.description,
              style: const TextStyle(color: AppColors.muted, height: 1.5),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAddToCart,
            icon: const Icon(Icons.add_shopping_cart_rounded),
            label: const Text('Add to cart'),
          ),
        ],
      ),
    );
  }
}

const _homeHeroSlides = <_HomeHeroSlide>[
  _HomeHeroSlide(
    kicker: 'YOUR LOCAL MARKETPLACE',
    title: 'Everyday finds, closer to home.',
    description: 'Browse products from local sellers in one place.',
    action: 'Explore Marketplace',
    destination: 'Marketplace',
    image: 'assets/images/home-hero-shopping.webp',
    icon: Icons.storefront_outlined,
  ),
  _HomeHeroSlide(
    kicker: 'LOCAL SKILLS. TRUSTED PROFESSIONALS.',
    title: 'Find the right pro for every job.',
    description: 'Discover local artisans and service providers.',
    action: 'Explore Artisans',
    destination: 'Artisans',
    image: 'assets/images/home-hero-construction.webp',
    icon: Icons.handyman_outlined,
  ),
  _HomeHeroSlide(
    kicker: 'FROM LOCAL KITCHENS TO YOUR DOOR',
    title: 'Something delicious is nearby.',
    description: 'Explore restaurants and local kitchens.',
    action: 'Explore Food',
    destination: 'Food',
    image: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=900&q=80',
    icon: Icons.restaurant_outlined,
  ),
  _HomeHeroSlide(
    kicker: 'SPACE FOR YOUR INVENTORY',
    title: 'Find storage near your customers.',
    description: 'Explore storage spaces for goods and inventory.',
    action: 'Explore Storage',
    destination: 'Storage',
    image: 'assets/images/home-hero-storage.webp',
    icon: Icons.warehouse_outlined,
  ),
];

const _hubDestinations = <_HomeDestination>[
  _HomeDestination(
    title: 'Marketplace',
    subtitle: 'Shop local products',
    icon: Icons.storefront_outlined,
  ),
  _HomeDestination(
    title: 'Artisans',
    subtitle: 'Find a trusted pro',
    icon: Icons.handyman_outlined,
  ),
  _HomeDestination(
    title: 'Food',
    subtitle: 'Discover local kitchens',
    icon: Icons.restaurant_outlined,
  ),
  _HomeDestination(
    title: 'Storage',
    subtitle: 'Find space for goods',
    icon: Icons.warehouse_outlined,
  ),
];

class _HomeHeroSlide {
  const _HomeHeroSlide({
    required this.kicker,
    required this.title,
    required this.description,
    required this.action,
    required this.destination,
    required this.image,
    required this.icon,
  });

  final String kicker;
  final String title;
  final String description;
  final String action;
  final String destination;
  final String image;
  final IconData icon;
}

class _HomeDestination {
  const _HomeDestination({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}

class _HomeSectionHeading extends StatelessWidget {
  const _HomeSectionHeading({required this.eyebrow, required this.title});

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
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
    this.previousPrice,
    this.location,
    this.description = '',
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
  final num? previousPrice;
  final String? location;
  final String description;
  final List<String> colorOptions;
  final List<String> sizeOptions;
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.favorite,
    required this.onFavorite,
    required this.onAdd,
    required this.onDetails,
  });

  final _DemoProduct product;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onAdd;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final previousPrice = product.previousPrice;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE8E8E8)),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 5,
            offset: Offset(0, 2),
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
                InkWell(
                  onTap: onDetails,
                  child: ColoredBox(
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
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 105),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF333333),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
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
            padding: const EdgeInsets.fromLTRB(8, 7, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (product.location != null) ...[
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.muted,
                        size: 11,
                      ),
                      Expanded(
                        child: Text(
                          product.location!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    const Text(
                      'Verified',
                      style: TextStyle(
                        color: AppColors.deepPurple,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: onDetails,
                  child: Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatPrice(product.price),
                            style: const TextStyle(
                              color: AppColors.deepPurple,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (previousPrice != null &&
                              previousPrice > product.price)
                            Text(
                              _formatPrice(previousPrice),
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 10,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.shopping_cart_outlined,
                      color: AppColors.deepPurple,
                      size: 15,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: double.infinity,
                  height: 30,
                  child: OutlinedButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add_shopping_cart, size: 14),
                    label: const Text('Add'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepPurple,
                      side: const BorderSide(color: AppColors.palePurple),
                      padding: EdgeInsets.zero,
                      textStyle: const TextStyle(fontSize: 11),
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
