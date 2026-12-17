import 'package:material_ui/material_ui.dart';

import '../../../../core/backend/marketplace_repository.dart';
import '../models/vendor_order.dart';

class VendorOrdersScreen extends StatefulWidget {
  const VendorOrdersScreen({super.key, this.repository});

  final MarketplaceRepository? repository;

  @override
  State<VendorOrdersScreen> createState() => _VendorOrdersScreenState();
}

class _VendorOrdersScreenState extends State<VendorOrdersScreen> {
  late final MarketplaceRepository _repository;
  late Future<List<Map<String, dynamic>>> _orders;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MarketplaceRepository();
    _orders = _repository.getVendorOrders();
  }

  void _reload() => setState(() => _orders = _repository.getVendorOrders());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Orders'),
      actions: [
        IconButton(onPressed: _reload, icon: const Icon(Icons.refresh)),
      ],
    ),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _orders,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Orders could not be loaded: ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final orders = VendorOrder.fromRows(snapshot.data!);
        if (orders.isEmpty) return const Center(child: Text('No orders yet.'));
        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, index) =>
              VendorOrderTile(order: orders[index]),
        );
      },
    ),
  );
}

class VendorOrderTile extends StatelessWidget {
  const VendorOrderTile({required this.order, super.key});

  final VendorOrder order;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.receipt_long_outlined),
    title: Text('Order #${order.id.substring(0, 8).toUpperCase()}'),
    subtitle: Text(
      '${order.items.length} item${order.items.length == 1 ? '' : 's'} · ${order.paymentStatus} · ${order.status}',
    ),
    trailing: Text(vendorMoney(order.subtotalKobo)),
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VendorOrderDetailsScreen(order: order),
      ),
    ),
  );
}

class VendorOrderDetailsScreen extends StatelessWidget {
  const VendorOrderDetailsScreen({required this.order, super.key});

  final VendorOrder order;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Order #${order.id.substring(0, 8).toUpperCase()}'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Payment: ${order.paymentStatus} · Order: ${order.status}'),
        const SizedBox(height: 16),
        const Text(
          'Your items',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        for (final item in order.items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item['product_name'] as String),
            subtitle: Text(_itemDescription(item)),
            trailing: Text(
              vendorMoney((item['vendor_subtotal_kobo'] as num).toInt()),
            ),
          ),
        const Divider(),
        Text('Your subtotal: ${vendorMoney(order.subtotalKobo)}'),
        const SizedBox(height: 16),
        const Text('Fulfilment and shared order status are managed centrally.'),
      ],
    ),
  );

  String _itemDescription(Map<String, dynamic> item) {
    final options = item['selected_options'];
    final details = <String>[
      '${vendorMoney((item['unit_price_kobo'] as num).toInt())} × ${item['quantity']}',
    ];
    if (options is Map) {
      if (options['color'] is String) details.add('Color: ${options['color']}');
      if (options['size'] is String) details.add('Size: ${options['size']}');
    }
    return details.join(' · ');
  }
}
