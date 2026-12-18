import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';

class CustomerHomeSections extends StatefulWidget {
  const CustomerHomeSections({
    required this.query,
    required this.onBrowseProducts,
    required this.onOpenOrders,
    required this.onOpenAccount,
    super.key,
  });

  final String query;
  final VoidCallback onBrowseProducts;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenAccount;

  @override
  State<CustomerHomeSections> createState() => _CustomerHomeSectionsState();
}

class _CustomerHomeSectionsState extends State<CustomerHomeSections> {
  String _serviceCategory = 'All';
  String _restaurantCategory = 'All';

  List<_HomeService> get _visibleServices => _homeServices.where((service) {
    final matchesCategory =
        _serviceCategory == 'All' || service.category == _serviceCategory;
    return matchesCategory &&
        _matchesQuery(
          '${service.name} ${service.category} ${service.location}',
          widget.query,
        );
  }).toList();

  List<_HomeRestaurant> get _visibleRestaurants => _homeRestaurants.where((
    restaurant,
  ) {
    final matchesCategory =
        _restaurantCategory == 'All' ||
        restaurant.category == _restaurantCategory;
    return matchesCategory &&
        _matchesQuery(
          '${restaurant.name} ${restaurant.category} ${restaurant.location}',
          widget.query,
        );
  }).toList();

  List<_HomeStorageSpace> get _visibleStorageSpaces =>
      _homeStorageSpaces.where((space) {
        return _matchesQuery(
          '${space.name} ${space.location} ${space.detail} storage',
          widget.query,
        );
      }).toList();

  bool _matchesQuery(String value, String query) {
    final terms = query.trim().toLowerCase().split(RegExp(r'\s+'));
    return terms.length == 1 && terms.first.isEmpty ||
        terms.every((term) => value.toLowerCase().contains(term));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildDiscoverySection(
          eyebrow: 'VERIFIED PROFESSIONALS',
          title: 'Top Rated & Verified Artisans Near You',
          categories: _serviceCategories,
          selectedCategory: _serviceCategory,
          onCategorySelected: (category) =>
              setState(() => _serviceCategory = category),
          emptyText: 'No services match this search yet.',
          children: [
            for (final service in _visibleServices)
              _DiscoveryCard(
                title: service.name,
                category: service.category,
                location: service.location,
                imageUrl: service.imageUrl,
                badge: 'Preview',
                rating: '${service.rating} (${service.jobs})',
                price: 'From ${_formatNaira(service.price)}',
                action: 'Ask about booking',
                icon: Icons.handyman_outlined,
                onTap: () => _contactSupport(
                  context,
                  'Service booking enquiry',
                  'I would like to ask about ${service.name} in ${service.location}.',
                ),
              ),
          ],
        ),
        const SizedBox(height: 30),
        _buildDiscoverySection(
          eyebrow: 'DELIVERING ACROSS NIGERIA',
          title: 'Popular Restaurants Near You',
          categories: _restaurantCategories,
          selectedCategory: _restaurantCategory,
          onCategorySelected: (category) =>
              setState(() => _restaurantCategory = category),
          emptyText: 'No restaurants match this search yet.',
          children: [
            for (final restaurant in _visibleRestaurants)
              _DiscoveryCard(
                title: restaurant.name,
                category: restaurant.category,
                location: restaurant.location,
                imageUrl: restaurant.imageUrl,
                badge: 'Preview',
                rating: restaurant.rating,
                price: '${restaurant.time} · ${restaurant.fee}',
                action: 'Ask about menu',
                icon: Icons.restaurant_outlined,
                onTap: () => _contactSupport(
                  context,
                  'Food ordering enquiry',
                  'I would like to ask about ordering from ${restaurant.name}.',
                ),
              ),
          ],
        ),
        const SizedBox(height: 28),
        _riderInvitation(),
        const SizedBox(height: 24),
        _storageSection(),
        const SizedBox(height: 24),
        _trustSection(),
        const SizedBox(height: 24),
        _agentEarningsSection(),
        const SizedBox(height: 24),
        _faqSection(),
        const SizedBox(height: 22),
        _homeFooter(),
      ],
    );
  }

  Widget _buildDiscoverySection({
    required String eyebrow,
    required String title,
    required List<String> categories,
    required String selectedCategory,
    required ValueChanged<String> onCategorySelected,
    required String emptyText,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(eyebrow: eyebrow, title: title),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 7),
            itemBuilder: (context, index) {
              final category = categories[index];
              final selected = category == selectedCategory;
              return ChoiceChip(
                label: Text(category),
                selected: selected,
                onSelected: (_) => onCategorySelected(category),
                selectedColor: AppColors.deepPurple,
                backgroundColor: const Color(0xFFE2E2E2),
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
        const SizedBox(height: 10),
        if (children.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Text(
              emptyText,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final child in children)
                    SizedBox(width: cardWidth, child: child),
                ],
              );
            },
          ),
        if (children.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Text(
              'Preview listings. Contact support to confirm current availability.',
              style: TextStyle(color: AppColors.muted, fontSize: 10),
            ),
          ),
      ],
    );
  }

  Widget _riderInvitation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7F2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionHeading(
            eyebrow: 'DELIVERY PARTNER OPPORTUNITIES',
            title: 'Deliver With SpaciMore',
          ),
          const SizedBox(height: 8),
          const Text(
            'Own a bike, keke or car? Contact our team to learn about delivery opportunities and rider requirements in your city.',
            style: TextStyle(color: Color(0xFF59665D), height: 1.45),
          ),
          const SizedBox(height: 12),
          for (final benefit in _riderBenefits)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(benefit.icon, color: const Color(0xFF24784F), size: 19),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          benefit.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          benefit.description,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => _contactSupport(
              context,
              'Delivery partner interest',
              'I would like to learn about delivery partner opportunities in my city.',
            ),
            icon: const Icon(Icons.pedal_bike_rounded),
            label: const Text('Ask About Rider Roles'),
          ),
        ],
      ),
    );
  }

  Widget _storageSection() {
    final spaces = _visibleStorageSpaces;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF424242),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.warehouse_outlined, color: Colors.white, size: 17),
              SizedBox(width: 6),
              Text(
                'NEIGHBORHOOD STORAGE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Store Closer\nDeliver Faster',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              height: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Verified spaces near your customers help vendors reduce delivery time and keep inventory secure.',
            style: TextStyle(color: Color(0xFFE0E0E0), height: 1.45),
          ),
          const SizedBox(height: 14),
          if (spaces.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'No storage spaces match this search.',
                style: TextStyle(color: Colors.white),
              ),
            )
          else
            SizedBox(
              height: 174,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: spaces.length,
                separatorBuilder: (_, _) => const SizedBox(width: 9),
                itemBuilder: (context, index) =>
                    _StorageCard(space: spaces[index]),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _contactSupport(
              context,
              'Storage enquiry',
              'I would like to learn more about SpaciMore storage spaces.',
            ),
            icon: const Icon(Icons.search_rounded),
            label: const Text('Explore Storage'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white70),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sample listings for discovery; availability is confirmed by the storage provider.',
            style: TextStyle(color: Color(0xFFDDDDDD), fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _trustSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F7F3),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const _SectionHeading(
            eyebrow: 'WHY SPACIMORE',
            title: 'Built on Trust & Transparency',
            centered: true,
          ),
          const SizedBox(height: 8),
          const Text(
            'More clarity at every step, from discovering a product to receiving your order.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF708176), height: 1.4),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 9) / 2;
              return Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  for (final feature in _trustFeatures)
                    SizedBox(
                      width: width,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 140),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              feature.icon,
                              color: const Color(0xFF24784F),
                              size: 22,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              feature.title,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              feature.description,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 10,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _agentEarningsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF70419B),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.trending_up_rounded, color: Colors.white),
          ),
          const SizedBox(height: 10),
          const Text(
            'Turn your network into income',
            style: TextStyle(
              color: AppColors.deepPurple,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Share products you love, help local businesses reach new buyers, and earn commission when your links convert.',
            style: TextStyle(color: Color(0xFF555555), height: 1.45),
          ),
          const SizedBox(height: 8),
          const Text(
            'Up to 12% commission · Weekly payouts',
            style: TextStyle(
              color: AppColors.deepPurple,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Example earnings shown for illustration; program terms apply.',
            style: TextStyle(color: AppColors.muted, fontSize: 10),
          ),
          const SizedBox(height: 10),
          _EarningsPreview(),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _contactSupport(
              context,
              'Sales agent interest',
              'I would like to learn how to become a SpaciMore sales agent.',
            ),
            child: const Text('Become a sales agent'),
          ),
        ],
      ),
    );
  }

  Widget _faqSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeading(
          eyebrow: 'FAQS',
          title: 'Got Questions?',
          centered: true,
        ),
        const SizedBox(height: 6),
        const Text(
          'Find answers to common questions about SpaciMore.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 12),
        for (final faq in _homeFaqs)
          Card(
            color: const Color(0xFFFBFCFB),
            elevation: 0,
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Color(0xFFE0E9E3)),
              borderRadius: BorderRadius.circular(13),
            ),
            margin: const EdgeInsets.only(bottom: 8),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 14),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              title: Text(
                faq.question,
                style: const TextStyle(
                  color: Color(0xFF282D2A),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    faq.answer,
                    style: const TextStyle(
                      color: Color(0xFF65756A),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        TextButton.icon(
          onPressed: () => _contactSupport(
            context,
            'SpaciMore support request',
            'I need help with my SpaciMore account or order.',
          ),
          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
          label: const Text('Ask our support team'),
        ),
      ],
    );
  }

  Widget _homeFooter() {
    return Container(
      margin: const EdgeInsets.fromLTRB(-12, 0, -12, -28),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6A46CC), Color(0xFF4730A5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FooterPromoCard(
            title: 'SpaciMore, wherever you go',
            description: 'Shop everyday finds, discover local services and earn rewards with the SpaciMore app.',
            children: [
              OutlinedButton(
                onPressed: widget.onBrowseProducts,
                child: const Text('Shop products'),
              ),
              OutlinedButton(
                onPressed: widget.onOpenOrders,
                child: const Text('My orders'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _FooterPromoCard(
            title: 'Grow with SpaciMore',
            description: 'Join our community and turn your store, skills or network into opportunity.',
            children: [
              OutlinedButton(
                onPressed: () => _contactSupport(
                  context,
                  'Seller interest',
                  'I would like to learn how to sell on SpaciMore.',
                ),
                child: const Text('As a Seller'),
              ),
              OutlinedButton(
                onPressed: () => _contactSupport(
                  context,
                  'Sales agent interest',
                  'I would like to learn about becoming a SpaciMore sales agent.',
                ),
                child: const Text('Become an Agent'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'SpaciMore',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'Smart Shopping. Delivered.',
            style: TextStyle(
              color: Color(0xFFE7E0FF),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Shop from trusted markets and stores across Nigeria without leaving home.',
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 8),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on_outlined, color: Colors.white70, size: 18),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  '23 Golden Valley Estate, Port Harcourt, Rivers State, Nigeria',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FooterAction(
                label: 'Shop',
                icon: Icons.storefront_outlined,
                onTap: widget.onBrowseProducts,
              ),
              _FooterAction(
                label: 'Orders',
                icon: Icons.receipt_long_outlined,
                onTap: widget.onOpenOrders,
              ),
              _FooterAction(
                label: 'Account',
                icon: Icons.person_outline_rounded,
                onTap: widget.onOpenAccount,
              ),
              _FooterAction(
                label: 'Contact support',
                icon: Icons.mail_outline_rounded,
                onTap: () => _contactSupport(
                  context,
                  'SpaciMore support',
                  'I need help with my SpaciMore account or order.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(color: Colors.white24),
          const SizedBox(height: 8),
          const Text(
            'PAYMENT METHODS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 8),
          const Wrap(
            spacing: 8,
            children: [
              _PaymentMethod(label: 'Paystack'),
              _PaymentMethod(label: 'Visa'),
              _PaymentMethod(label: 'Mastercard'),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            '© 2026 SpaciMore. All rights reserved.',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 4),
          const Text(
            'Built for Nigerian communities',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Future<void> _contactSupport(
    BuildContext context,
    String subject,
    String body,
  ) async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@spacimore.com',
      queryParameters: {'subject': subject, 'body': body},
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

class _DiscoveryCard extends StatelessWidget {
  const _DiscoveryCard({
    required this.title,
    required this.category,
    required this.location,
    required this.imageUrl,
    required this.badge,
    required this.rating,
    required this.price,
    required this.action,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String category;
  final String location;
  final String imageUrl;
  final String badge;
  final String rating;
  final String price;
  final String action;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE8E8E8)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 94,
                width: double.infinity,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: AppColors.palePurple,
                    child: Icon(icon, color: AppColors.deepPurple, size: 34),
                  ),
                ),
              ),
              Positioned(
                top: 7,
                left: 7,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.deepPurple,
                        size: 11,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        badge,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.muted,
                      size: 12,
                    ),
                    Expanded(
                      child: Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '$rating · $price',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF555555),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepPurple,
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      textStyle: const TextStyle(fontSize: 10),
                    ),
                    child: Text(action),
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

class _StorageCard extends StatelessWidget {
  const _StorageCard({required this.space});

  final _HomeStorageSpace space;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 218,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF555555),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warehouse_outlined, color: Colors.white, size: 18),
              Spacer(),
              Icon(Icons.verified_outlined, color: Colors.white70, size: 14),
              SizedBox(width: 3),
              Text(
                'PREVIEW',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            space.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            space.location,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  space.detail,
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ),
              Text(
                '${_formatNaira(space.price)}/day',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EarningsPreview extends StatelessWidget {
  const _EarningsPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE5FA),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'THIS WEEK',
                  style: TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '₦48,500',
                  style: TextStyle(
                    color: Color(0xFF30293A),
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'REWARD POINTS',
                  style: TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '2,840 pts',
                  style: TextStyle(
                    color: Color(0xFF30293A),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.card_giftcard_rounded,
            color: AppColors.deepPurple,
            size: 56,
          ),
        ],
      ),
    );
  }
}

class _FooterPromoCard extends StatelessWidget {
  const _FooterPromoCard({
    required this.title,
    required this.description,
    required this.children,
  });

  final String title;
  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF30293A),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: const TextStyle(
              color: Color(0xFF5F5871),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 6, children: children),
        ],
      ),
    );
  }
}

class _FooterAction extends StatelessWidget {
  const _FooterAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 17),
      label: Text(label),
      onPressed: onTap,
      backgroundColor: Colors.white,
      side: BorderSide.none,
      labelStyle: const TextStyle(
        color: AppColors.deepPurple,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _PaymentMethod extends StatelessWidget {
  const _PaymentMethod({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF43367A),
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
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
            color: AppColors.deepPurple,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: const TextStyle(
            color: Color(0xFF454545),
            fontSize: 20,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _HomeService {
  const _HomeService({
    required this.name,
    required this.category,
    required this.location,
    required this.rating,
    required this.jobs,
    required this.price,
    required this.imageUrl,
  });

  final String name;
  final String category;
  final String location;
  final String rating;
  final String jobs;
  final int price;
  final String imageUrl;
}

class _HomeRestaurant {
  const _HomeRestaurant({
    required this.name,
    required this.category,
    required this.location,
    required this.rating,
    required this.time,
    required this.fee,
    required this.imageUrl,
  });

  final String name;
  final String category;
  final String location;
  final String rating;
  final String time;
  final String fee;
  final String imageUrl;
}

class _HomeStorageSpace {
  const _HomeStorageSpace({
    required this.name,
    required this.location,
    required this.detail,
    required this.price,
  });

  final String name;
  final String location;
  final String detail;
  final int price;
}

class _HomeFaq {
  const _HomeFaq({required this.question, required this.answer});

  final String question;
  final String answer;
}

class _HomeBenefit {
  const _HomeBenefit({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}

const _serviceCategories = [
  'All',
  'Plumbing',
  'Electrical',
  'Cleaning',
  'Beauty',
  'Tailoring',
];

const _restaurantCategories = [
  'All',
  'Fast Food',
  'African',
  'Grills',
  'Swallows',
  'Pastries',
];

const _homeServices = [
  _HomeService(
    name: 'Osaro Plumbing Works',
    category: 'Plumbing',
    location: 'GRA, Benin City',
    rating: '4.9',
    jobs: '186',
    price: 12000,
    imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?auto=format&fit=crop&w=700&q=80',
  ),
  _HomeService(
    name: 'Ada Sparkle Cleaning',
    category: 'Cleaning',
    location: 'Lekki, Lagos',
    rating: '4.8',
    jobs: '142',
    price: 8000,
    imageUrl: 'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?auto=format&fit=crop&w=700&q=80',
  ),
  _HomeService(
    name: 'Bright Electrical Services',
    category: 'Electrical',
    location: 'Wuse, Abuja',
    rating: '4.9',
    jobs: '98',
    price: 15000,
    imageUrl: 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?auto=format&fit=crop&w=700&q=80',
  ),
  _HomeService(
    name: 'Lina Beauty Studio',
    category: 'Beauty',
    location: 'GRA, Port Harcourt',
    rating: '4.7',
    jobs: '211',
    price: 6000,
    imageUrl: 'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=700&q=80',
  ),
];

const _homeRestaurants = [
  _HomeRestaurant(
    name: 'Buka 24',
    category: 'African',
    location: 'Sapele Road, Benin City',
    rating: '4.8',
    time: '25-35 min',
    fee: '₦800',
    imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=700&q=80',
  ),
  _HomeRestaurant(
    name: 'The Grill House',
    category: 'Grills',
    location: 'Lekki, Lagos',
    rating: '4.7',
    time: '30-40 min',
    fee: '₦1,000',
    imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=700&q=80',
  ),
  _HomeRestaurant(
    name: 'Golden Fork',
    category: 'Fast Food',
    location: 'Wuse, Abuja',
    rating: '4.6',
    time: '20-30 min',
    fee: '₦600',
    imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=700&q=80',
  ),
  _HomeRestaurant(
    name: 'Sweetcrumb Bakery',
    category: 'Pastries',
    location: 'Bodija, Ibadan',
    rating: '4.9',
    time: '15-25 min',
    fee: 'Free',
    imageUrl: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?auto=format&fit=crop&w=700&q=80',
  ),
];

const _homeStorageSpaces = [
  _HomeStorageSpace(
    name: 'Bodija stock room',
    location: 'Ibadan, Oyo',
    detail: '48 sqm available',
    price: 2200,
  ),
  _HomeStorageSpace(
    name: 'GRA fulfilment space',
    location: 'Port Harcourt, Rivers',
    detail: '34 sqm available',
    price: 3000,
  ),
  _HomeStorageSpace(
    name: 'Yaba secure hub',
    location: 'Yaba, Lagos',
    detail: '48 sqm available',
    price: 3500,
  ),
  _HomeStorageSpace(
    name: 'Wuse merchant store',
    location: 'Wuse, FCT',
    detail: '22 pallets available',
    price: 2200,
  ),
  _HomeStorageSpace(
    name: 'Ikeja fulfilment hub',
    location: 'Ikeja, Lagos',
    detail: '30 sqm available',
    price: 2800,
  ),
  _HomeStorageSpace(
    name: 'New Haven stockroom',
    location: 'Enugu, Enugu',
    detail: '18 sqm available',
    price: 1800,
  ),
];

const _riderBenefits = [
  _HomeBenefit(
    title: 'Local Deliveries',
    description:
        'Help bring orders from nearby stores to customers in your city.',
    icon: Icons.pedal_bike_outlined,
  ),
  _HomeBenefit(
    title: 'Clear Pickup Details',
    description: 'Get the information you need before taking on a delivery.',
    icon: Icons.flash_on_outlined,
  ),
  _HomeBenefit(
    title: 'Choose Your Availability',
    description: 'Tell us when you are available and where you can ride.',
    icon: Icons.access_time_rounded,
  ),
  _HomeBenefit(
    title: 'People-First Support',
    description:
        'Talk with our team about delivery opportunities and requirements.',
    icon: Icons.shield_outlined,
  ),
];

const _trustFeatures = [
  _HomeBenefit(
    title: 'Clear Checkout Totals',
    description:
        'Review item prices and applicable delivery fees before you pay.',
    icon: Icons.receipt_long_outlined,
  ),
  _HomeBenefit(
    title: 'Verified Payments',
    description: 'Payments are checked before an order is marked as paid.',
    icon: Icons.verified_user_outlined,
  ),
  _HomeBenefit(
    title: 'Order Updates',
    description:
        'See order and shipment updates in your account as they arrive.',
    icon: Icons.access_time_rounded,
  ),
  _HomeBenefit(
    title: 'Order Details in One Place',
    description:
        'Keep your items, order status and delivery information together.',
    icon: Icons.inventory_2_outlined,
  ),
  _HomeBenefit(
    title: 'Support for Your Order',
    description: 'Contact our team if you have a question about a purchase.',
    icon: Icons.support_agent_rounded,
  ),
  _HomeBenefit(
    title: 'Help When You Need It',
    description:
        'Reach our support team by email for account or order assistance.',
    icon: Icons.headset_mic_outlined,
  ),
];

const _homeFaqs = [
  _HomeFaq(
    question: 'How does SpaciMore work?',
    answer: 'Browse products, services and storage listings. For eligible products, checkout shows your order total before you pay, and you can follow order updates from your account.',
  ),
  _HomeFaq(
    question: 'What areas do you deliver to?',
    answer: 'Delivery availability depends on the seller, your order and destination. Enter your delivery details at checkout to see the available options before paying.',
  ),
  _HomeFaq(
    question: 'How do I pay for my order?',
    answer: 'Pay for eligible orders through the secure Paystack checkout. SpaciMore verifies payment before an order is marked as paid. Never share your password or one-time verification code.',
  ),
  _HomeFaq(
    question: 'What if an item is unavailable?',
    answer: 'Availability can change. If a seller cannot fulfill an item in an order you have already placed, contact support with your order number for help.',
  ),
  _HomeFaq(
    question: 'How are delivery fees calculated?',
    answer: 'Any delivery fee for your order is shown in the checkout total before payment. The fee can vary depending on the order and delivery destination.',
  ),
  _HomeFaq(
    question: 'How can I ask about delivery or earning opportunities?',
    answer: 'Our team can share information about opportunities currently available. Contact support with your city and the kind of opportunity you are interested in.',
  ),
];

String _formatNaira(int value) {
  final grouped = value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '₦$grouped';
}
