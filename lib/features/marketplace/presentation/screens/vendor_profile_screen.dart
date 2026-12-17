import 'package:material_ui/material_ui.dart';

import '../../../../core/backend/marketplace_repository.dart';

class VendorProfileScreen extends StatefulWidget {
  const VendorProfileScreen({super.key, this.repository});
  final MarketplaceRepository? repository;

  @override
  State<VendorProfileScreen> createState() => _VendorProfileScreenState();
}

class _VendorProfileScreenState extends State<VendorProfileScreen> {
  late final MarketplaceRepository _repository;
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _category = TextEditingController();
  final _address = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _socialMedia = TextEditingController();
  final _openingTime = TextEditingController();
  final _closingTime = TextEditingController();
  final _businessFields = <String, TextEditingController>{
    'business_description': TextEditingController(),
    'business_phone': TextEditingController(),
    'business_alternative_phone': TextEditingController(),
    'business_email': TextEditingController(),
    'business_website': TextEditingController(),
    'business_contact_name': TextEditingController(),
    'business_contact_email': TextEditingController(),
    'business_contact_phone': TextEditingController(),
  };
  String? _error;
  bool _loading = true;
  bool _saving = false;
  String _status = '';
  String _sellerType = '';
  String _preferredContact = '';

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MarketplaceRepository();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await _repository.getVendorStoreProfile();
      if (!mounted) return;
      _name.text = profile['store_name'] as String? ?? '';
      _description.text = profile['store_description'] as String? ?? '';
      _category.text = profile['store_category'] as String? ?? '';
      _address.text = profile['store_address'] as String? ?? '';
      _email.text = profile['contact_email'] as String? ?? '';
      _phone.text = profile['contact_phone'] as String? ?? '';
      _socialMedia.text = profile['store_social_media'] as String? ?? '';
      _openingTime.text = _timeText(profile['store_opening_time']);
      _closingTime.text = _timeText(profile['store_closing_time']);
      _sellerType = profile['seller_type'] as String? ?? '';
      final preferredContact =
          profile['preferred_contact_method'] as String? ?? '';
      _preferredContact =
          ['email', 'phone', 'whatsapp'].contains(preferredContact)
          ? preferredContact
          : '';
      for (final entry in _businessFields.entries) {
        entry.value.text = profile[entry.key] as String? ?? '';
      }
      setState(() {
        _status = profile['verification_status'] as String;
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _loading = false;
        });
      }
    }
  }

  String _timeText(Object? value) {
    final time = value?.toString() ?? '';
    return time.length >= 5 ? time.substring(0, 5) : time;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _category,
      _address,
      _email,
      _phone,
      _socialMedia,
      _openingTime,
      _closingTime,
      ..._businessFields.values,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _repository.updateVendorStoreProfile(
        storeName: _name.text,
        description: _description.text,
        category: _category.text,
        address: _address.text,
        contactEmail: _email.text,
        contactPhone: _phone.text,
        socialMedia: _socialMedia.text,
        openingTime: _openingTime.text,
        closingTime: _closingTime.text,
        businessFields: _sellerType == 'business'
            ? {
                for (final entry in _businessFields.entries)
                  entry.key: entry.value.text,
                'preferred_contact_method': _preferredContact,
              }
            : const {},
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Profile saved.')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profile could not be saved: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Store & profile')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Profile could not be loaded: $_error'),
                TextButton(onPressed: _load, child: const Text('Retry')),
              ],
            ),
          )
        : Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Verification: $_status'),
                const Text(
                  'Approval details and submitted documents cannot be changed here.',
                ),
                _field(
                  _name,
                  'Store name',
                  100,
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    return text.isNotEmpty && text.length < 2
                        ? 'Enter at least 2 characters.'
                        : null;
                  },
                ),
                _field(_description, 'Store description', 1000, lines: 3),
                _field(_category, 'Store category', 100),
                _field(_address, 'Store address', 300),
                _field(
                  _socialMedia,
                  'Store social media URL',
                  300,
                  validator: (value) => _validUrl(value),
                ),
                _field(
                  _openingTime,
                  'Store opening time (HH:mm)',
                  8,
                  validator: (value) => _validTime(value),
                ),
                _field(
                  _closingTime,
                  'Store closing time (HH:mm)',
                  8,
                  validator: (value) => _validTime(value),
                ),
                _field(
                  _email,
                  'Contact email',
                  254,
                  validator: (value) =>
                      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                          .hasMatch((value ?? '').trim())
                      ? null
                      : 'Enter a valid contact email.',
                ),
                _field(
                  _phone,
                  'Contact phone',
                  24,
                  validator: (value) =>
                      RegExp(r'^\+?[0-9\s()-]{7,24}$')
                          .hasMatch((value ?? '').trim())
                      ? null
                      : 'Enter a valid contact phone.',
                ),
                if (_sellerType == 'business') ...[
                  const Padding(
                    padding: EdgeInsets.only(top: 18, bottom: 8),
                    child: Text(
                      'Business contact',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _businessField(
                    'business_description',
                    'Business description',
                    1500,
                    lines: 3,
                  ),
                  _businessField(
                    'business_phone',
                    'Business phone',
                    24,
                    validator: _validPhone,
                  ),
                  _businessField(
                    'business_alternative_phone',
                    'Alternative business phone',
                    24,
                    validator: _validPhone,
                  ),
                  _businessField(
                    'business_email',
                    'Business email',
                    254,
                    validator: _optionalEmail,
                  ),
                  _businessField(
                    'business_website',
                    'Business website',
                    300,
                    validator: _validUrl,
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: _preferredContact.isEmpty
                        ? null
                        : _preferredContact,
                    decoration: const InputDecoration(
                      labelText: 'Preferred contact method',
                    ),
                    items: const [
                      DropdownMenuItem(value: 'email', child: Text('Email')),
                      DropdownMenuItem(value: 'phone', child: Text('Phone')),
                      DropdownMenuItem(
                        value: 'whatsapp',
                        child: Text('WhatsApp'),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _preferredContact = value ?? ''),
                  ),
                  _businessField(
                    'business_contact_name',
                    'Business contact name',
                    120,
                    validator: _requiredText,
                  ),
                  _businessField(
                    'business_contact_email',
                    'Business contact email',
                    254,
                    validator: _requiredEmail,
                  ),
                  _businessField(
                    'business_contact_phone',
                    'Business contact phone',
                    24,
                    validator: _requiredPhone,
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Saving...' : 'Save profile'),
                ),
              ],
            ),
          ),
  );

  Widget _field(
    TextEditingController controller,
    String label,
    int maxLength, {
    int lines = 1,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    maxLength: maxLength,
    maxLines: lines,
    validator: validator,
    decoration: InputDecoration(labelText: label),
  );

  Widget _businessField(
    String key,
    String label,
    int maxLength, {
    int lines = 1,
    String? Function(String?)? validator,
  }) => _field(
    _businessFields[key]!,
    label,
    maxLength,
    lines: lines,
    validator: validator,
  );

  String? _validUrl(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ||
            RegExp(r'^https?://\S+$', caseSensitive: false).hasMatch(text)
        ? null
        : 'Enter a complete http or https link.';
  }

  String? _validTime(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ||
            RegExp(r'^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$').hasMatch(text)
        ? null
        : 'Enter a valid time in 24-hour HH:mm format.';
  }

  String? _validPhone(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty || RegExp(r'^\+?[0-9\s()-]{7,24}$').hasMatch(text)
        ? null
        : 'Enter a valid phone number.';
  }

  String? _requiredText(String? value) =>
      (value?.trim().isNotEmpty ?? false) ? null : 'This field is required.';

  String? _requiredPhone(String? value) =>
      RegExp(r'^\+?[0-9\s()-]{7,24}$').hasMatch((value ?? '').trim())
      ? null
      : 'Enter a valid phone number.';

  String? _requiredEmail(String? value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((value ?? '').trim())
      ? null
      : 'Enter a valid email address.';

  String? _optionalEmail(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty || RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)
        ? null
        : 'Enter a valid email address.';
  }
}
