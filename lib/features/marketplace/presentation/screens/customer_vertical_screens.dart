import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';

class CustomerServicesScreen extends StatelessWidget {
  const CustomerServicesScreen({super.key});

  @override
  Widget build(BuildContext context) => const _CustomerListingScreen(
    title: 'Artisans',
    eyebrow: 'LOCAL SKILLS. TRUSTED PROFESSIONALS.',
    headline: 'Find the right pro for every job.',
    searchHint: 'What service do you need?',
    countLabel: 'professionals',
    emptyMessage: 'No professionals match your search.',
    categories: [
      'All',
      'Plumbing',
      'Electrical',
      'Cleaning',
      'Beauty',
      'Carpentry',
      'Tailoring',
    ],
    listings: customerServiceListings,
    icon: Icons.handyman_outlined,
  );
}

class CustomerFoodScreen extends StatelessWidget {
  const CustomerFoodScreen({super.key});

  @override
  Widget build(BuildContext context) => const _CustomerListingScreen(
    title: 'Food',
    eyebrow: 'FROM LOCAL KITCHENS TO YOUR DOOR',
    headline: 'What are you craving today?',
    searchHint: 'Search restaurants or cuisines',
    countLabel: 'restaurants',
    emptyMessage: 'No restaurants match your search.',
    categories: [
      'All',
      'Fast Food',
      'African',
      'Grills',
      'Swallows',
      'Pastries',
    ],
    listings: customerRestaurantListings,
    icon: Icons.restaurant_outlined,
  );
}

class CustomerStorageScreen extends StatelessWidget {
  const CustomerStorageScreen({super.key});

  @override
  Widget build(BuildContext context) => const _CustomerListingScreen(
    title: 'Storage',
    eyebrow: 'SPACE FOR YOUR INVENTORY',
    headline: 'Find storage close to your customers.',
    searchHint: 'Search by space or location',
    countLabel: 'spaces',
    emptyMessage: 'No storage spaces match that search. Try another location or space name.',
    listings: customerStorageListings,
    icon: Icons.warehouse_outlined,
    storageListings: true,
  );
}

class _CustomerListingScreen extends StatefulWidget {
  const _CustomerListingScreen({
    required this.title,
    required this.eyebrow,
    required this.headline,
    required this.searchHint,
    required this.countLabel,
    required this.emptyMessage,
    required this.listings,
    required this.icon,
    this.categories = const [],
    this.storageListings = false,
  });

  final String title;
  final String eyebrow;
  final String headline;
  final String searchHint;
  final String countLabel;
  final String emptyMessage;
  final List<String> categories;
  final List<CustomerListing> listings;
  final IconData icon;
  final bool storageListings;

  @override
  State<_CustomerListingScreen> createState() => _CustomerListingScreenState();
}

class _CustomerListingScreenState extends State<_CustomerListingScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _query = '';

  List<CustomerListing> get _filteredListings {
    final query = _query.trim().toLowerCase();
    return widget.listings.where((listing) {
      final matchesCategory =
          widget.storageListings ||
          _selectedCategory == 'All' ||
          listing.category == _selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          '${listing.name} ${listing.category} ${listing.location} ${listing.detail}'
              .toLowerCase()
              .contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listings = _filteredListings;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7FB),
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _hero(),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.storageListings
                          ? 'STORE CLOSER. DELIVER FASTER.'
                          : 'AVAILABLE ACROSS NIGERIA',
                      style: const TextStyle(
                        color: AppColors.deepPurple,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _query.trim().isEmpty
                          ? widget.storageListings
                                ? 'Storage spaces to explore'
                                : widget.title == 'Food'
                                ? 'Popular near you'
                                : 'Popular professionals'
                          : 'Results for "${_query.trim()}"',
                      style: const TextStyle(
                        color: Color(0xFF333039),
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${listings.length} ${widget.countLabel}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (widget.categories.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 7),
                itemBuilder: (context, index) {
                  final category = widget.categories[index];
                  final selected = category == _selectedCategory;
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                    selectedColor: AppColors.deepPurple,
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF333333),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (listings.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 38),
              child: Text(
                widget.emptyMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth < 360 ? 1 : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: listings.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: columns == 1 ? 1.05 : 0.69,
                  ),
                  itemBuilder: (context, index) => CustomerDiscoveryCard(
                    listing: listings[index],
                    icon: widget.icon,
                    storageListing: widget.storageListings,
                    onTap: () => _openListing(listings[index]),
                  ),
                );
              },
            ),
          const SizedBox(height: 12),
          const Text(
            'Preview listings. Contact support to confirm current availability and details.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7048C5), Color(0xFF483092)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.eyebrow,
            style: const TextStyle(
              color: Color(0xFFE7DFFF),
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.headline,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              height: 1.15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: widget.searchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openListing(CustomerListing listing) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerListingDetailScreen(listing: listing),
      ),
    );
  }
}

class CustomerDiscoveryCard extends StatelessWidget {
  const CustomerDiscoveryCard({
    required this.listing,
    required this.icon,
    required this.storageListing,
    required this.onTap,
    super.key,
  });

  final CustomerListing listing;
  final IconData icon;
  final bool storageListing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE8E5ED)),
            borderRadius: BorderRadius.circular(15),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (listing.imageUrl != null)
                      Image.network(
                        listing.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _listingArtwork(icon),
                      )
                    else
                      _listingArtwork(icon),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'PREVIEW',
                          style: TextStyle(
                            color: AppColors.deepPurple,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: storageListing ? 5 : 6,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing.category.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.deepPurple,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        listing.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        listing.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              listing.detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF51476A),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (listing.priceLabel != null)
                            Text(
                              listing.priceLabel!,
                              style: const TextStyle(
                                color: AppColors.deepPurple,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _listingArtwork(IconData icon) => ColoredBox(
    color: const Color(0xFFEDE7FA),
    child: Center(child: Icon(icon, color: AppColors.deepPurple, size: 38)),
  );
}

class CustomerListing {
  const CustomerListing({
    required this.name,
    required this.category,
    required this.location,
    required this.detail,
    this.priceLabel,
    this.imageUrl,
  });

  final String name;
  final String category;
  final String location;
  final String detail;
  final String? priceLabel;
  final String? imageUrl;
}

class CustomerListingDetailScreen extends StatelessWidget {
  const CustomerListingDetailScreen({required this.listing, super.key});

  final CustomerListing listing;

  @override
  Widget build(BuildContext context) {
    final isFood =
        listing.category != 'Storage space' &&
        (listing.detail.contains('min') ||
            listing.priceLabel?.contains('delivery') == true);
    final icon = listing.category == 'Storage space'
        ? Icons.warehouse_outlined
        : isFood
        ? Icons.restaurant_outlined
        : Icons.handyman_outlined;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7FB),
        title: Text(
          isFood
              ? 'Food'
              : listing.category == 'Storage space'
              ? 'Storage'
              : 'Artisans',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 245,
              child: listing.imageUrl == null
                  ? _listingArtwork(icon)
                  : Image.network(
                      listing.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _listingArtwork(icon),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            listing.category.toUpperCase(),
            style: const TextStyle(
              color: AppColors.deepPurple,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            listing.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 17,
                color: AppColors.muted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  listing.location,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Listing details',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(listing.detail),
                if (listing.priceLabel != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    listing.priceLabel!,
                    style: const TextStyle(
                      color: AppColors.deepPurple,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0EAFB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.deepPurple,
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Preview listing. Please confirm current availability and details with SpaciMore support.',
                    style: TextStyle(fontSize: 12, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => _contactSupport(context),
            icon: const Icon(Icons.mail_outline_rounded),
            label: const Text('Ask support about this listing'),
          ),
        ],
      ),
    );
  }

  Widget _listingArtwork(IconData icon) => ColoredBox(
    color: const Color(0xFFEDE7FA),
    child: Center(child: Icon(icon, color: AppColors.deepPurple, size: 56)),
  );

  Future<void> _contactSupport(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@spacimore.com',
      queryParameters: {
        'subject': 'Enquiry about ${listing.name}',
        'body':
            'Please share current availability and details for ${listing.name} (${listing.location}).',
      },
    );
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
          context.mounted) {
        showAppNotice(context, 'No email app is available on this device.');
      }
    } catch (error) {
      if (context.mounted) {
        showAppNotice(context, 'Support email could not be opened: $error');
      }
    }
  }
}

const customerServiceListings = [
  CustomerListing(
    name: 'Osaro Plumbing Works',
    category: 'Plumbing',
    location: 'GRA, Benin City',
    detail: '4.9 · 186 jobs',
    priceLabel: 'From ₦12,000',
    imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?auto=format&fit=crop&w=700&q=80',
  ),
  CustomerListing(
    name: 'Ada Sparkle Cleaning',
    category: 'Cleaning',
    location: 'Lekki, Lagos',
    detail: '4.8 · 142 jobs',
    priceLabel: 'From ₦8,000',
    imageUrl: 'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?auto=format&fit=crop&w=700&q=80',
  ),
  CustomerListing(
    name: 'Bright Electrical Services',
    category: 'Electrical',
    location: 'Wuse, Abuja',
    detail: '4.9 · 98 jobs',
    priceLabel: 'From ₦15,000',
    imageUrl: 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?auto=format&fit=crop&w=700&q=80',
  ),
  CustomerListing(
    name: 'Lina Beauty Studio',
    category: 'Beauty',
    location: 'GRA, Port Harcourt',
    detail: '4.7 · 211 jobs',
    priceLabel: 'From ₦6,000',
    imageUrl: 'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=700&q=80',
  ),
  CustomerListing(
    name: 'Ben Elite Carpentry',
    category: 'Carpentry',
    location: 'Bodija, Ibadan',
    detail: '4.8 · 76 jobs',
    priceLabel: 'From ₦18,000',
    imageUrl: 'https://images.unsplash.com/photo-1504148455328-c376907d081c?auto=format&fit=crop&w=700&q=80',
  ),
  CustomerListing(
    name: 'Royal Stitch Tailoring',
    category: 'Tailoring',
    location: 'Yaba, Lagos',
    detail: '4.6 · 64 jobs',
    priceLabel: 'From ₦5,000',
    imageUrl: 'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=700&q=80',
  ),
];

const customerRestaurantListings = [
  CustomerListing(
    name: 'Buka 24',
    category: 'African',
    location: 'Sapele Road, Benin City',
    detail: '4.8 · 25-35 min',
    priceLabel: '₦800 delivery',
    imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=700&q=80',
  ),
  CustomerListing(
    name: 'The Grill House',
    category: 'Grills',
    location: 'Lekki, Lagos',
    detail: '4.7 · 30-40 min',
    priceLabel: '₦1,000 delivery',
    imageUrl: 'https://images.unsplash.com/photo-1529193591184-b1d58069ecdd?auto=format&fit=crop&w=700&q=80',
  ),
  CustomerListing(
    name: 'Golden Fork',
    category: 'Fast Food',
    location: 'Wuse, Abuja',
    detail: '4.6 · 20-30 min',
    priceLabel: '₦600 delivery',
    imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=700&q=80',
  ),
  CustomerListing(
    name: 'Sweetcrumb Bakery',
    category: 'Pastries',
    location: 'Bodija, Ibadan',
    detail: '4.9 · 15-25 min',
    priceLabel: 'Free delivery',
    imageUrl: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?auto=format&fit=crop&w=700&q=80',
  ),
  CustomerListing(
    name: 'Benin Soup Pot',
    category: 'Swallows',
    location: 'Ring Road, Benin City',
    detail: '4.7 · 35-45 min',
    priceLabel: '₦900 delivery',
    imageUrl: 'https://images.unsplash.com/photo-1604329760661-e71dc83f8f26?auto=format&fit=crop&w=700&q=80',
  ),
  CustomerListing(
    name: 'Green Leaf Kitchen',
    category: 'African',
    location: 'GRA, Port Harcourt',
    detail: '4.5 · 25-35 min',
    priceLabel: '₦750 delivery',
    imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=700&q=80',
  ),
];

const customerStorageListings = [
  CustomerListing(
    name: 'Bodija stock room',
    category: 'Storage space',
    location: 'Ibadan, Oyo',
    detail: '48 sqm available',
    priceLabel: '₦2,200/day',
  ),
  CustomerListing(
    name: 'GRA fulfilment space',
    category: 'Storage space',
    location: 'Port Harcourt, Rivers',
    detail: '34 sqm available',
    priceLabel: '₦3,000/day',
  ),
  CustomerListing(
    name: 'Yaba secure hub',
    category: 'Storage space',
    location: 'Yaba, Lagos',
    detail: '48 sqm available',
    priceLabel: '₦3,500/day',
  ),
  CustomerListing(
    name: 'Wuse merchant store',
    category: 'Storage space',
    location: 'Wuse, FCT',
    detail: '22 pallets available',
    priceLabel: '₦2,200/day',
  ),
  CustomerListing(
    name: 'Ikeja fulfilment hub',
    category: 'Storage space',
    location: 'Ikeja, Lagos',
    detail: '30 sqm available',
    priceLabel: '₦2,800/day',
  ),
  CustomerListing(
    name: 'New Haven stockroom',
    category: 'Storage space',
    location: 'Enugu, Enugu',
    detail: '18 sqm available',
    priceLabel: '₦1,800/day',
  ),
];
