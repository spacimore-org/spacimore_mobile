import 'package:material_ui/material_ui.dart';

import '../../../../core/backend/marketplace_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../models/vendor_order.dart';

class VendorAnalyticsScreen extends StatefulWidget {
  const VendorAnalyticsScreen({super.key, this.repository});

  final MarketplaceRepository? repository;

  @override
  State<VendorAnalyticsScreen> createState() => _VendorAnalyticsScreenState();
}

class _VendorAnalyticsScreenState extends State<VendorAnalyticsScreen> {
  late final MarketplaceRepository _repository;
  late Future<_VendorAnalytics> _analytics;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MarketplaceRepository();
    _analytics = _load();
  }

  Future<_VendorAnalytics> _load() async {
    final results = await Future.wait([
      _repository.getVendorProducts(),
      _repository.getVendorOrders(),
    ]);
    return _VendorAnalytics(
      products: List<Map<String, dynamic>>.from(results[0] as List),
      orders: List<Map<String, dynamic>>.from(results[1] as List),
      now: DateTime.now(),
    );
  }

  void _refresh() => setState(() => _analytics = _load());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Analytics'),
      actions: [
        IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
      ],
    ),
    body: FutureBuilder<_VendorAnalytics>(
      future: _analytics,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Analytics could not be loaded: ${snapshot.error}'),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Store performance',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            const Text(
              'Sales use paid and partially refunded order lines, excluding cancelled and refunded orders.',
            ),
            const SizedBox(height: 20),
            _metric(
              'Gross sales',
              vendorMoney(vendorGrossSalesKobo(data.orders)),
              Icons.payments_outlined,
            ),
            _metric(
              'Orders',
              '${data.orderIds.length}',
              Icons.shopping_bag_outlined,
            ),
            _metric(
              'Live products',
              '${data.liveProducts.length}',
              Icons.storefront_outlined,
            ),
            _metric(
              'Low stock',
              '${data.lowStockCount}',
              Icons.warning_amber_outlined,
            ),
            const SizedBox(height: 20),
            const Text(
              'Sales — last 7 days',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 190,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in data.dailySales)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              day.value == 0 ? '' : vendorMoney(day.value),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 9),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: data.maxDailySales == 0
                                  ? 4
                                  : 110 * day.value / data.maxDailySales,
                              decoration: BoxDecoration(
                                color: AppColors.onboardingPurple,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              day.label,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (data.orders.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Text(
                  'Sales and order analytics appear as orders arrive.',
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _metric(String label, String value, IconData icon) => Card(
    child: ListTile(
      leading: Icon(icon, color: AppColors.deepPurple),
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class _VendorAnalytics {
  _VendorAnalytics({
    required this.products,
    required this.orders,
    required DateTime now,
  }) : dailySales = _dailySales(orders, now);

  final List<Map<String, dynamic>> products;
  final List<Map<String, dynamic>> orders;
  final List<_DailySales> dailySales;

  List<Map<String, dynamic>> get liveProducts =>
      products.where((product) => product['status'] == 'live').toList();

  int get lowStockCount => liveProducts.where((product) {
    final stock = (product['stock_quantity'] as num).toInt();
    return stock > 0 && stock <= 5;
  }).length;

  Set<Object?> get orderIds => orders.map((row) => row['order_id']).toSet();

  int get maxDailySales => dailySales.fold(
    0,
    (maximum, day) => day.value > maximum ? day.value : maximum,
  );

  static List<_DailySales> _dailySales(
    List<Map<String, dynamic>> rows,
    DateTime now,
  ) {
    final dates = List.generate(
      7,
      (index) => DateTime(now.year, now.month, now.day - 6 + index),
    );
    final totals = {for (final date in dates) date: 0};
    for (final row in rows) {
      if (!['paid', 'partially_refunded'].contains(row['payment_status']) ||
          ['cancelled', 'refunded'].contains(row['order_status'])) {
        continue;
      }
      final createdAt = DateTime.tryParse(row['created_at'] as String? ?? '');
      if (createdAt == null) continue;
      final localDate = createdAt.toLocal();
      final date = DateTime(localDate.year, localDate.month, localDate.day);
      if (totals.containsKey(date)) {
        totals[date] = totals[date]! + (row['line_total_kobo'] as num).toInt();
      }
    }
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return [
      for (final entry in totals.entries)
        _DailySales(weekdays[entry.key.weekday - 1], entry.value),
    ];
  }
}

class _DailySales {
  const _DailySales(this.label, this.value);

  final String label;
  final int value;
}
