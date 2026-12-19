import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/backend/marketplace_repository.dart';
import '../../../../core/backend/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';

class CheckoutItem {
  const CheckoutItem({
    required this.productId,
    required this.name,
    required this.quantity,
    this.color,
    this.size,
  });

  final String productId;
  final String name;
  final int quantity;
  final String? color;
  final String? size;
}

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _repository = MarketplaceRepository();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final metadata = Supabase.instance.client.auth.currentUser?.userMetadata;
    _firstName.text = metadata?['first_name'] as String? ?? '';
    _lastName.text = metadata?['last_name'] as String? ?? '';
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final name = await _repository.updateCustomerName(
        firstName: _firstName.text,
        lastName: _lastName.text,
      );
      if (mounted) Navigator.of(context).pop(name);
    } catch (error) {
      if (mounted) _showNotice(context, error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String? validateName(String? value) {
      final name = value?.trim() ?? '';
      if (name.isEmpty || name.length > 100) {
        return 'Enter a name of up to 100 characters.';
      }
      return null;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _firstName,
              decoration: const InputDecoration(labelText: 'First name'),
              validator: validateName,
            ),
            TextFormField(
              controller: _lastName,
              decoration: const InputDecoration(labelText: 'Last name'),
              validator: validateName,
            ),
            const SizedBox(height: 16),
            const Text('Your name is shared with your SpaciMore web account.'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({required this.items, super.key});

  final List<CheckoutItem> items;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _repository = MarketplaceRepository();
  bool _submitting = false;
  bool _requestUncertain = false;
  String? _reference;
  String? _paymentStatus;
  Uri? _authorizationUri;
  bool _stockConflict = false;

  @override
  void initState() {
    super.initState();
    final metadata =
        Supabase.instance.client.auth.currentUser?.userMetadata ??
        const <String, dynamic>{};
    _nameController.text =
        '${metadata['first_name'] ?? ''} ${metadata['last_name'] ?? ''}'.trim();
    final phone = metadata['phone'];
    if (phone is String) {
      _phoneController.text = phone.startsWith('+234')
          ? '0${phone.substring(4)}'
          : phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  Future<void> _startCheckout() async {
    if (!_formKey.currentState!.validate()) return;
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      _showError('Your sign-in session has expired. Sign in again.');
      return;
    }

    setState(() => _submitting = true);
    bool responseReceived = false;
    try {
      final response = await http.post(
        Uri.parse('${SupabaseConfig.apiBaseUrl}/api/mobile/checkout'),
        headers: {
          'Authorization': 'Bearer ${session.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'items': widget.items
              .map(
                (item) => {
                  'product_id': item.productId,
                  'quantity': item.quantity,
                  if (item.color != null) 'color': item.color,
                  if (item.size != null) 'size': item.size,
                },
              )
              .toList(),
          'address': {
            'full_name': _nameController.text.trim(),
            'phone': _phoneController.text.replaceAll(RegExp(r'\D'), ''),
            'address_line_1': _addressController.text.trim(),
            'city': _cityController.text.trim(),
            'state': _stateController.text.trim(),
          },
        }),
      );
      responseReceived = true;
      if (!mounted) return;
      final payload = jsonDecode(response.body);
      if (payload is! Map<String, dynamic>) {
        if (mounted) setState(() => _requestUncertain = true);
        throw StateError('The checkout service returned an invalid response.');
      }
      final reference = payload['reference'];
      if (reference is String) {
        setState(() {
          _reference = reference;
          _paymentStatus = 'pending';
        });
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (response.statusCode >= 500 && _reference == null && mounted) {
          setState(() => _requestUncertain = true);
        }
        throw StateError(
          payload['error'] as String? ?? 'Checkout could not be started.',
        );
      }
      final authorizationUrl = payload['authorizationUrl'];
      if (authorizationUrl is! String || _reference == null) {
        if (mounted && _reference == null) {
          setState(() => _requestUncertain = true);
        }
        throw StateError('The checkout service did not return a payment link.');
      }
      final uri = Uri.tryParse(authorizationUrl);
      if (uri == null ||
          uri.scheme != 'https' ||
          (uri.host != 'paystack.com' && !uri.host.endsWith('.paystack.com'))) {
        throw StateError(
          'The checkout service returned an invalid payment link.',
        );
      }
      setState(() => _authorizationUri = uri);
      await _openPayment();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Complete payment in the secure browser, then return here to check your order.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted &&
          _reference == null &&
          (!responseReceived || error is FormatException)) {
        setState(() => _requestUncertain = true);
      }
      _showError(error.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openPayment() async {
    final uri = _authorizationUri;
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) throw StateError('Could not open the secure payment page.');
  }

  Future<void> _reopenPayment() async {
    try {
      await _openPayment();
    } catch (error) {
      _showError(error.toString());
    }
  }

  Future<void> _checkPayment() async {
    final reference = _reference;
    if (reference == null || _submitting) return;
    setState(() => _submitting = true);
    try {
      final status = await _repository.checkPaymentStatus(reference);
      if (!mounted) return;
      setState(() {
        _paymentStatus = status['paymentStatus'] as String;
        _stockConflict = status['stockConflict'] == true;
      });
    } catch (error) {
      _showError(error.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message.replaceFirst('Bad state: ', ''))),
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery and payment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Delivery address',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            _field(_nameController, 'Recipient name', validator: _required),
            _field(
              _phoneController,
              '11-digit Nigerian phone number',
              keyboardType: TextInputType.phone,
              validator: (value) =>
                  RegExp(r'^\d{11}$')
                      .hasMatch((value ?? '').replaceAll(RegExp(r'\D'), ''))
                  ? null
                  : 'Enter an 11-digit phone number.',
            ),
            _field(_addressController, 'Street address', validator: _required),
            _field(_cityController, 'City', validator: _required),
            _field(_stateController, 'State', validator: _required),
            const SizedBox(height: 12),
            const Text(
              'Payment is processed securely by Paystack. Your final price and stock are validated by SpaciMore before payment.',
              style: TextStyle(color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 24),
            if (_reference == null && !_requestUncertain)
              FilledButton(
                onPressed: _submitting ? null : _startCheckout,
                child: Text(
                  _submitting ? 'Preparing secure checkout...' : 'Pay securely',
                ),
              ),
            if (_reference != null) ...[
              Text(
                _stockConflict
                    ? 'Payment received, but stock needs review. Contact support.'
                    : 'Payment status: ${_label(_paymentStatus)}',
              ),
              const SizedBox(height: 12),
              if (_paymentStatus == 'pending')
                FilledButton(
                  onPressed: _submitting ? null : _checkPayment,
                  child: Text(
                    _submitting ? 'Checking...' : 'Check payment status',
                  ),
                ),
              if (_paymentStatus == 'pending' && _authorizationUri != null)
                TextButton(
                  onPressed: _submitting ? null : _reopenPayment,
                  child: const Text('Open payment page'),
                ),
              if (_paymentStatus == 'failed')
                TextButton(
                  onPressed: () => setState(() {
                    _reference = null;
                    _paymentStatus = null;
                    _authorizationUri = null;
                  }),
                  child: const Text('Try checkout again'),
                ),
              if (_paymentStatus == 'paid' && !_stockConflict)
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Back to shopping'),
                ),
            ],
            if (_requestUncertain)
              const Text(
                'The checkout response was not received. Check My orders before trying again.',
              ),
            if (_reference != null || _requestUncertain)
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CustomerOrdersScreen(),
                  ),
                ),
                child: const Text('View my orders'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({super.key});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  final _repository = MarketplaceRepository();
  late Future<List<Map<String, dynamic>>> _orders;

  @override
  void initState() {
    super.initState();
    _orders = _repository.getCustomerOrders();
  }

  void _reload() => setState(() => _orders = _repository.getCustomerOrders());

  Future<void> _checkPayment(String reference) async {
    try {
      final status = await _repository.checkPaymentStatus(reference);
      if (!mounted) return;
      _showNotice(
        context,
        status['stockConflict'] == true
            ? 'Payment received, but stock needs review. Contact support.'
            : 'Payment status: ${_label(status['paymentStatus'])}',
      );
      _reload();
    } catch (error) {
      if (mounted) _showNotice(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My orders'),
        actions: [
          IconButton(onPressed: _reload, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _orders,
        builder: (context, snapshot) {
          if (snapshot.hasError) return _error(snapshot.error.toString());
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snapshot.data!;
          if (orders.isEmpty) {
            return const Center(
              child: Text('Your SpaciMore orders will appear here.'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                final id = order['id'] as String;
                return ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: Text('Order #${id.substring(0, 8).toUpperCase()}'),
                  subtitle: Text(
                    '${_label(order['status'])} · Payment: ${_label(order['payment_status'])}',
                  ),
                  trailing:
                      order['payment_status'] == 'pending' &&
                          order['paystack_reference'] is String
                      ? TextButton(
                          onPressed: () => _checkPayment(
                            order['paystack_reference'] as String,
                          ),
                          child: const Text('Check payment'),
                        )
                      : Text(_money(order['total_kobo'] as num)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CustomerOrderDetailsScreen(orderId: id),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class CustomerOrderDetailsScreen extends StatefulWidget {
  const CustomerOrderDetailsScreen({required this.orderId, super.key});

  final String orderId;

  @override
  State<CustomerOrderDetailsScreen> createState() =>
      _CustomerOrderDetailsScreenState();
}

class _CustomerOrderDetailsScreenState
    extends State<CustomerOrderDetailsScreen> {
  final _repository = MarketplaceRepository();
  late Future<Map<String, dynamic>> _tracking;

  @override
  void initState() {
    super.initState();
    _tracking = _repository.getCustomerOrderTracking(widget.orderId);
  }

  Future<void> _openShipmentTracking(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      _showNotice(context, 'This tracking link is invalid.');
      return;
    }
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      _showNotice(context, 'Could not open the tracking link.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _tracking,
        builder: (context, snapshot) {
          if (snapshot.hasError) return _error(snapshot.error.toString());
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final order = snapshot.data!;
          final items = order['items'] as List? ?? const [];
          final shipments = order['shipments'] as List? ?? const [];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Order ${_label(order['status'])}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text('Payment ${_label(order['payment_status'])}'),
              const Divider(height: 28),
              for (final item in items.whereType<Map>())
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item['product_name'] as String? ?? 'Product'),
                  subtitle: Text('Quantity: ${item['quantity']}'),
                  trailing: Text(_money(item['line_total_kobo'] as num)),
                ),
              const Divider(height: 28),
              Text('Total: ${_money(order['total_kobo'] as num)}'),
              const SizedBox(height: 20),
              const Text(
                'Delivery tracking',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              if (shipments.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Shipment tracking will appear once your order is dispatched.',
                  ),
                ),
              for (final shipment in shipments.whereType<Map>())
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.local_shipping_outlined),
                  title: Text(_label(shipment['status'])),
                  subtitle: Text(
                    [
                      'SpaciMore reference: ${shipment['tracking_number'] ?? 'Pending'}',
                      if (shipment['delivery_partner_name'] is String)
                        shipment['delivery_partner_name'] as String,
                      if (shipment['carrier_tracking_number'] is String)
                        'Carrier tracking: ${shipment['carrier_tracking_number']}',
                    ].join(' · '),
                  ),
                  trailing: shipment['tracking_url'] is String
                      ? IconButton(
                          tooltip: 'Open tracking link',
                          onPressed: () => _openShipmentTracking(
                            shipment['tracking_url'] as String,
                          ),
                          icon: const Icon(Icons.open_in_new),
                        )
                      : null,
                ),
            ],
          );
        },
      ),
    );
  }
}

class CustomerNotificationsScreen extends StatefulWidget {
  const CustomerNotificationsScreen({super.key});

  @override
  State<CustomerNotificationsScreen> createState() =>
      _CustomerNotificationsScreenState();
}

class _CustomerNotificationsScreenState
    extends State<CustomerNotificationsScreen> {
  final _repository = MarketplaceRepository();
  late Future<List<Map<String, dynamic>>> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = _repository.getNotifications();
  }

  Future<void> _markRead(String id) async {
    try {
      await _repository.markNotificationRead(id);
      if (mounted) {
        setState(() => _notifications = _repository.getNotifications());
      }
    } catch (error) {
      if (mounted) _showNotice(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            onPressed: () =>
                setState(() => _notifications = _repository.getNotifications()),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _notifications,
        builder: (context, snapshot) {
          if (snapshot.hasError) return _error(snapshot.error.toString());
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) {
            return const Center(child: Text('You have no notifications.'));
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final item = snapshot.data![index];
              final id = item['id'] as String;
              final unread = item['read_at'] == null;
              return ListTile(
                leading: Icon(
                  unread
                      ? Icons.notifications_active
                      : Icons.notifications_none,
                  color: unread ? AppColors.deepPurple : AppColors.muted,
                ),
                title: Text(item['title'] as String? ?? 'SpaciMore update'),
                subtitle: Text(item['body'] as String? ?? ''),
                onTap: unread ? () => _markRead(id) : null,
              );
            },
          );
        },
      ),
    );
  }
}

Widget _error(String message) => Center(
  child: Padding(
    padding: const EdgeInsets.all(24),
    child: Text(
      'Could not load data: ${message.replaceFirst('Bad state: ', '')}',
    ),
  ),
);

String _label(Object? value) => (value?.toString() ?? 'unknown')
    .replaceAll('_', ' ')
    .split(' ')
    .map(
      (word) =>
          word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}',
    )
    .join(' ');

String _money(num kobo) => '₦${(kobo / 100).toStringAsFixed(2)}';

void _showNotice(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message.replaceFirst('Bad state: ', ''))),
  );
}
