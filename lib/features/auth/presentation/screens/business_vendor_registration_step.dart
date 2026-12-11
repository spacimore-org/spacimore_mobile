import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/business_vendor_registration_data.dart';

class BusinessVendorRegistrationStep extends StatefulWidget {
  const BusinessVendorRegistrationStep({
    required this.step,
    required this.data,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final int step;
  final BusinessVendorRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<BusinessVendorRegistrationData> onContinue;

  @override
  State<BusinessVendorRegistrationStep> createState() =>
      _BusinessVendorRegistrationStepState();
}

class _BusinessVendorRegistrationStepState
    extends State<BusinessVendorRegistrationStep> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  final Map<String, String> _selections = {};
  int _descriptionLength = 0;

  static const _titles = [
    (
      'Welcome ',
      'Vendor!',
      'Join MarketPlace and grow your business with thousands of customers.',
    ),
    (
      'Business ',
      'Information',
      'Tell us about your business to get started as a vendor.',
    ),
    ('Owner’s Personal ', 'Information', 'Tell us about the business owner.'),
    (
      'Business Contact ',
      'Information',
      'Let us know how to reach you and your business.',
    ),
    (
      'Business Address ',
      'Information',
      'Tell us where your business is located.',
    ),
    (
      'Business ',
      'Documents',
      'Add the documents needed to verify your business.',
    ),
    ('Store ', 'Media', 'Add a logo and cover image for your business store.'),
    (
      'Bank & Payout ',
      'Information',
      'Tell us where to send your business payouts.',
    ),
    (
      'Email ',
      'Verification',
      'Verify the email address for your business account.',
    ),
    ('Account ', 'Security', 'Create a password to secure your account.'),
    (
      'Review ',
      'Information',
      'Check your details before creating your business account.',
    ),
  ];

  static const _formFields = <int, List<_BusinessField>>{
    1: [
      _BusinessField('Business Name', 'Enter your business name', Icons.store),
      _BusinessField(
        'Business Category',
        'Select business category',
        Icons.grid_view_rounded,
        options: [
          'Fashion & Clothing',
          'Electronics',
          'Home & Living',
          'Beauty & Personal Care',
          'Food & Groceries',
          'Sports & Outdoors',
          'Other',
        ],
      ),
      _BusinessField(
        'Business Type',
        'Select business type',
        Icons.sell_rounded,
        options: [
          'Sole Proprietorship',
          'Partnership',
          'Limited Liability Company',
          'Corporation',
          'Non-profit Organization',
        ],
      ),
      _BusinessField(
        'Brief Business Description',
        'Tell us about your business (e.g. what you sell, your unique value...)',
        Icons.description_outlined,
        lines: 3,
        maxLength: 500,
      ),
      _BusinessField(
        'Years in Business',
        'Select experience',
        Icons.calendar_month_outlined,
        options: [
          'Less than 1 year',
          '1-3 years',
          '4-5 years',
          '6-10 years',
          'More than 10 years',
        ],
      ),
    ],
    2: [
      _BusinessField(
        'Full Name',
        'Enter owner’s full name',
        Icons.person_outline,
      ),
      _BusinessField(
        'Email Address',
        'Enter owner’s email address',
        Icons.email_outlined,
        keyboard: TextInputType.emailAddress,
      ),
      _BusinessField(
        'Date of Birth',
        'Select date of birth',
        Icons.calendar_month_outlined,
        isDate: true,
      ),
      _BusinessField(
        'Gender',
        'Select gender',
        Icons.wc_outlined,
        options: ['Female', 'Male', 'Prefer not to say'],
      ),
      _BusinessField(
        'Phone Number',
        'Enter owner’s phone number',
        Icons.phone_outlined,
        keyboard: TextInputType.phone,
      ),
    ],
    3: [
      _BusinessField(
        'Business Phone Number',
        'Enter business phone number',
        Icons.phone_outlined,
        keyboard: TextInputType.phone,
      ),
      _BusinessField(
        'Alternative Phone Number',
        'Enter alternative phone number',
        Icons.phone_outlined,
        keyboard: TextInputType.phone,
        required: false,
      ),
      _BusinessField(
        'Business Email Address',
        'Enter business email address',
        Icons.email_outlined,
        keyboard: TextInputType.emailAddress,
      ),
      _BusinessField(
        'Website',
        'Enter website URL (e.g. https://yourbusiness.com)',
        Icons.language_outlined,
        required: false,
        keyboard: TextInputType.url,
      ),
    ],
    4: [
      _BusinessField(
        'Business Address',
        'Enter business address',
        Icons.location_on_outlined,
      ),
      _BusinessField('City', 'Enter city', Icons.location_city_outlined),
      _BusinessField(
        'State',
        'Select state',
        Icons.map_outlined,
        options: [
          'Abia State',
          'Adamawa State',
          'Akwa Ibom State',
          'Anambra State',
          'Bauchi State',
          'Bayelsa State',
          'Benue State',
          'Borno State',
          'Cross River State',
          'Delta State',
          'Ebonyi State',
          'Edo State',
          'Ekiti State',
          'Enugu State',
          'FCT',
          'Gombe State',
          'Imo State',
          'Jigawa State',
          'Kaduna State',
          'Kano State',
          'Katsina State',
          'Kebbi State',
          'Kogi State',
          'Kwara State',
          'Lagos State',
          'Nasarawa State',
          'Niger State',
          'Ogun State',
          'Ondo State',
          'Osun State',
          'Oyo State',
          'Plateau State',
          'Rivers State',
          'Sokoto State',
          'Taraba State',
          'Yobe State',
          'Zamfara State',
          'Other',
        ],
      ),
      _BusinessField(
        'Country',
        'Select country',
        Icons.public_outlined,
        options: ['Nigeria', 'Ghana', 'Kenya', 'Other'],
      ),
      _BusinessField(
        'Postal Code',
        'Enter postal code',
        Icons.mail_outline,
        required: false,
        keyboard: TextInputType.number,
      ),
    ],
    7: [
      _BusinessField(
        'Bank Name',
        'Select your bank',
        Icons.account_balance_outlined,
        options: [
          'Access Bank',
          'First Bank',
          'Guaranty Trust Bank',
          'United Bank for Africa',
          'Zenith Bank',
        ],
      ),
      _BusinessField(
        'Account Number',
        'Enter 10-digit account number',
        Icons.credit_card_outlined,
        keyboard: TextInputType.number,
      ),
      _BusinessField(
        'Account Name',
        'Enter account holder name',
        Icons.person_outline,
      ),
    ],
  };

  @override
  void initState() {
    super.initState();
    if (widget.step == 3) {
      _selections['Preferred Contact Method'] =
          widget.data.value('Preferred Contact Method').isEmpty
          ? 'Phone'
          : widget.data.value('Preferred Contact Method');
    }
    _controllers = {
      for (final field in _formFields[widget.step] ?? const <_BusinessField>[])
        field.label: TextEditingController(
          text: widget.data.value(field.label),
        ),
    };
    _descriptionLength =
        _controllers['Brief Business Description']?.text.length ?? 0;
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final storedDate = widget.data.value('Date of Birth');
    final dateParts = storedDate.split('/');
    final selectedDate = dateParts.length == 3
        ? DateTime.tryParse('${dateParts[2]}-${dateParts[0]}-${dateParts[1]}')
        : DateTime.tryParse(storedDate);
    final initialDate =
        selectedDate != null &&
            !selectedDate.isBefore(DateTime(1900)) &&
            !selectedDate.isAfter(now)
        ? selectedDate
        : DateTime(now.year - 18, now.month, now.day);
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (date == null) return;
    _controllers['Date of Birth']!.text =
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final title = _titles[widget.step];
    return AuthPage(
      child: Stack(
        children: [
          const Positioned.fill(child: _BusinessPageBackground()),
          ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
            children: [
              _BusinessHeader(onBack: widget.onBack),
              if (widget.step >= 5) ...[
                const SizedBox(height: 14),
                _BusinessProgress(step: widget.step),
              ],
              SizedBox(height: widget.step == 0 ? 10 : 8),
              if (widget.step <= 4) _stepIllustration(),
              _BusinessStepHeading(
                title: title.$1,
                accentText: title.$2,
                subtitle: title.$3,
              ),
              SizedBox(height: widget.step == 0 ? 18 : 20),
              if (widget.step == 0) _welcomeContent(),
              if (_formFields.containsKey(widget.step)) _formContent(),
              if (widget.step == 5) _documentUploads(context),
              if (widget.step == 6) _storeMedia(context),
              if (widget.step == 8) _emailVerification(),
              if (widget.step == 9) _passwordContent(),
              if (widget.step == 10) _reviewContent(),
              const SizedBox(height: 18),
              _BusinessPrimaryButton(
                label: switch (widget.step) {
                  0 => 'Continue',
                  1 => 'Next',
                  8 => 'Verify Email',
                  10 => 'Create Business Account',
                  _ => 'Continue',
                },
                onPressed: _continue,
              ),
              if (widget.step == 0) ...[
                const SizedBox(height: 10),
                _BackLink(
                  label: 'Cancel Registration',
                  onPressed: widget.onBack,
                  underline: true,
                ),
              ] else if (widget.step != 10) ...[
                const SizedBox(height: 8),
                _BackLink(label: 'Back', onPressed: widget.onBack),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepIllustration() {
    final imagePath = switch (widget.step) {
      0 => 'assets/images/business_vendor_welcome.png',
      1 => 'assets/images/business_vendor_business.png',
      2 => 'assets/images/business_vendor_owner.png',
      3 => 'assets/images/business_vendor_phone.png',
      _ => 'assets/images/business_vendor_address.png',
    };
    return Padding(
      padding: EdgeInsets.only(bottom: widget.step == 0 ? 4 : 0),
      child: SizedBox(
        height: widget.step == 0 ? 210 : 190,
        child: Center(
          child: Image.asset(
            imagePath,
            fit: BoxFit.contain,
            width: double.infinity,
          ),
        ),
      ),
    );
  }

  Widget _welcomeContent() {
    const benefits = [
      (Icons.trending_up_rounded, 'Grow Your\nBusiness'),
      (Icons.groups_rounded, 'Reach More\nCustomers'),
      (Icons.shopping_bag_rounded, 'Manage Your\nStore Easily'),
    ];
    const needs = [
      'Business Information',
      'Valid ID (BVN or NIN)',
      'Business Address',
      'Bank Account Details',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.palePurple,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              for (var index = 0; index < benefits.length; index++) ...[
                if (index > 0)
                  Container(
                    width: 1,
                    height: 72,
                    color: AppColors.onboardingPurple,
                  ),
                Expanded(
                  child: Column(
                    children: [
                      Icon(
                        benefits[index].$1,
                        color: AppColors.onboardingPurple,
                        size: 38,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        benefits[index].$2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.deepPurple,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'What You’ll Need',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        for (final item in needs) _ChecklistItem(label: item),
      ],
    );
  }

  Widget _formContent() {
    final fields = _formFields[widget.step]!;
    return Form(
      key: _formKey,
      child: Column(
        children: [
          for (var index = 0; index < fields.length; index++) ...[
            _buildField(fields[index]),
            if (index < fields.length - 1) const SizedBox(height: 16),
          ],
          if (widget.step == 3) ...[
            const SizedBox(height: 16),
            _preferredContactMethod(),
          ],
          if (widget.step == 4) ...[
            const SizedBox(height: 16),
            _mapLocationButton(),
          ],
        ],
      ),
    );
  }

  Widget _preferredContactMethod() {
    final methods = [
      ('Phone', Icons.phone_outlined),
      ('Email', Icons.email_outlined),
      ('WhatsApp', Icons.chat_bubble_outline),
    ];
    final storedMethod = widget.data.value('Preferred Contact Method');
    final selected =
        _selections['Preferred Contact Method'] ??
        (storedMethod.isEmpty ? 'Phone' : storedMethod);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Preferred Contact Method *'),
        Row(
          children: [
            for (final (label, icon) in methods)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(
                      icon,
                      size: 18,
                      color: selected == label
                          ? Colors.white
                          : AppColors.onboardingPurple,
                    ),
                    label: Text(label),
                    selected: selected == label,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: selected == label
                          ? Colors.white
                          : AppColors.deepPurple,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    selectedColor: AppColors.onboardingPurple,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFD8C5FF)),
                    shape: const StadiumBorder(),
                    onSelected: (_) {
                      setState(
                        () => _selections['Preferred Contact Method'] = label,
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _mapLocationButton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Business Location on Map (Optional)'),
        OutlinedButton.icon(
          onPressed: () => showAppNotice(
            context,
            'Map location selection is not connected in this prototype.',
          ),
          icon: const Icon(Icons.map_outlined),
          label: const Text('Pick Location on Map'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.onboardingPurple,
            minimumSize: const Size(double.infinity, 54),
            side: const BorderSide(
              color: AppColors.onboardingPurple,
              width: 1.4,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildField(_BusinessField field) {
    final options = field.options;
    if (field.isDate) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('${field.label} *'),
          TextFormField(
            controller: _controllers[field.label],
            readOnly: true,
            onTap: _selectDate,
            validator: (value) => _validate(field, value),
            decoration: _decoration(
              field.hint,
              field.icon,
              suffix: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.deepPurple,
              ),
            ),
          ),
        ],
      );
    }
    if (options != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('${field.label}${field.required ? ' *' : ' (Optional)'}'),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue:
                _selections[field.label] ??
                (widget.data.value(field.label).isEmpty
                    ? null
                    : widget.data.value(field.label)),
            validator: field.required
                ? (value) => value == null
                      ? 'Select ${field.label.toLowerCase()}'
                      : null
                : null,
            decoration: _decoration(
              field.hint,
              field.icon,
              suffix: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.deepPurple,
              ),
            ),
            items: [
              for (final option in options)
                DropdownMenuItem(value: option, child: Text(option)),
            ],
            onChanged: (value) {
              if (value != null) _selections[field.label] = value;
            },
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('${field.label}${field.required ? ' *' : ' (Optional)'}'),
        TextFormField(
          controller: _controllers[field.label],
          keyboardType: field.keyboard,
          maxLines: field.lines,
          maxLength: field.maxLength,
          onChanged: field.maxLength == null
              ? null
              : (value) => setState(() => _descriptionLength = value.length),
          validator: (value) => _validate(field, value),
          inputFormatters: field.keyboard == TextInputType.number
              ? [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ]
              : null,
          decoration: _decoration(
            field.hint,
            field.icon,
            suffix: widget.step == 3 || widget.step == 4
                ? IconButton(
                    onPressed: () => _controllers[field.label]!.clear(),
                    tooltip: 'Clear ${field.label.toLowerCase()}',
                    icon: const Icon(Icons.cancel, color: Color(0xFFD8C5FF)),
                  )
                : null,
            counterText: field.maxLength == null
                ? null
                : '$_descriptionLength/${field.maxLength}',
          ),
        ),
      ],
    );
  }

  String? _validate(_BusinessField field, String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) {
      return field.required ? 'Enter ${field.label.toLowerCase()}' : null;
    }
    if (field.keyboard == TextInputType.emailAddress &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(input)) {
      return 'Enter a valid email address';
    }
    if (field.keyboard == TextInputType.phone) {
      final digits = input.replaceAll(RegExp(r'\D'), '');
      if (digits.length < 7 || digits.length > 15) {
        return 'Enter a valid phone number';
      }
    }
    if (field.isDate && DateTime.tryParse(input) == null) {
      final parts = input.split('/');
      final validDate =
          parts.length == 3 &&
          DateTime.tryParse('${parts[2]}-${parts[0]}-${parts[1]}') != null;
      if (!validDate) return 'Select the owner’s date of birth';
    }
    if (field.label == 'Account Number' && input.length != 10) {
      return 'Enter a valid 10-digit account number';
    }
    return null;
  }

  Widget _documentUploads(BuildContext context) {
    return Column(
      children: [
        for (final label in const [
          'Certificate of Incorporation *',
          'Tax Identification Document *',
          'Proof of Business Address *',
        ]) ...[_uploadTile(context, label), const SizedBox(height: 12)],
        const Text(
          'Prototype only: document uploads are not connected.',
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }

  Widget _storeMedia(BuildContext context) {
    return Column(
      children: [
        _uploadTile(context, 'Business Logo *'),
        const SizedBox(height: 12),
        _uploadTile(context, 'Store Cover Image *'),
        const SizedBox(height: 12),
        const Text(
          'Recommended: PNG or JPG image files.',
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }

  Widget _uploadTile(BuildContext context, String label) {
    return InkWell(
      onTap: () => showAppNotice(
        context,
        'File uploads are not connected in this prototype.',
      ),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.palePurple,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFCEB6F9)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_upload_outlined,
              color: AppColors.deepPurple,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(Icons.add, color: AppColors.deepPurple),
          ],
        ),
      ),
    );
  }

  Widget _emailVerification() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Prototype only: no email is sent. Enter 123456 to continue.',
          style: TextStyle(color: AppColors.deepPurple, fontSize: 13),
        ),
        const SizedBox(height: 18),
        TextFormField(
          key: const ValueKey('business-vendor-verification-code'),
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          onChanged: (value) => _selections['verificationCode'] = value,
          decoration: _decoration(
            '6-digit verification code',
            Icons.verified_user_outlined,
          ),
        ),
      ],
    );
  }

  Widget _passwordContent() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _passwordField('Password', 'Create a password'),
          const SizedBox(height: 16),
          _passwordField('Confirm Password', 'Confirm your password'),
        ],
      ),
    );
  }

  Widget _passwordField(String label, String hint) {
    _controllers.putIfAbsent(label, TextEditingController.new);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('$label *'),
        TextFormField(
          controller: _controllers[label],
          obscureText: true,
          validator: (value) {
            if (value == null || value.length < 8) {
              return 'Use at least 8 characters';
            }
            if (label == 'Password' &&
                (!RegExp(r'[A-Za-z]').hasMatch(value) ||
                    !RegExp(r'\d').hasMatch(value))) {
              return 'Include at least one letter and one number';
            }
            if (label == 'Confirm Password' &&
                value != _controllers['Password']!.text) {
              return 'Passwords do not match';
            }
            return null;
          },
          decoration: _decoration(hint, Icons.lock_outline),
        ),
      ],
    );
  }

  Widget _reviewContent() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          for (final key in const [
            'Business Name',
            'Business Category',
            'Business Type',
            'Brief Business Description',
            'Years in Business',
            'Full Name',
            'Email Address',
            'Business Phone Number',
            'Business Email Address',
            'Business Address',
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      key,
                      style: const TextStyle(color: AppColors.deepPurple),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.data.value(key).isEmpty
                          ? 'Not provided'
                          : widget.data.value(key),
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(),
          const Text(
            'By creating an account, you confirm that these business details are accurate.',
            style: TextStyle(color: AppColors.deepPurple, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 7),
    child: Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
  );

  InputDecoration _decoration(
    String hint,
    IconData icon, {
    Widget? suffix,
    String? counterText,
  }) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.onboardingPurple, fontSize: 15),
    prefixIcon: Icon(icon, color: AppColors.deepPurple, size: 23),
    suffixIcon: suffix,
    counterText: counterText,
    counterStyle: const TextStyle(color: AppColors.deepPurple, fontSize: 12),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFD8C5FF)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFD8C5FF)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(
        color: AppColors.onboardingPurple,
        width: 1.5,
      ),
    ),
  );

  void _continue() {
    if (widget.step == 0) {
      widget.onContinue(widget.data);
      return;
    }
    if (widget.step == 5 || widget.step == 6) {
      showAppNotice(
        context,
        'This prototype lets you continue without uploading files.',
      );
      widget.onContinue(widget.data);
      return;
    }
    if (widget.step == 8) {
      if (_selections['verificationCode'] != '123456') {
        showAppNotice(context, 'Enter the 6-digit demo code 123456.');
        return;
      }
      widget.onContinue(widget.data);
      return;
    }
    if (widget.step == 10) {
      widget.onContinue(widget.data);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final values = <String, String>{
      for (final entry in _controllers.entries)
        if (entry.value.text.trim().isNotEmpty)
          entry.key: entry.value.text.trim(),
      ..._selections,
    };
    widget.onContinue(widget.data.update(values));
  }
}

class _BusinessProgress extends StatelessWidget {
  const _BusinessProgress({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (var index = 0; index < 11; index++) ...[
              Expanded(
                child: Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: index <= step
                        ? AppColors.onboardingPurple
                        : const Color(0xFFE5DFEF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              if (index < 10) const SizedBox(width: 4),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Step ${step + 1} of 11',
          style: const TextStyle(
            color: AppColors.deepPurple,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  const _ChecklistItem({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: AppColors.onboardingPurple,
            size: 20,
          ),
          const SizedBox(width: 9),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}

class _BusinessStepHeading extends StatelessWidget {
  const _BusinessStepHeading({
    required this.title,
    required this.accentText,
    required this.subtitle,
  });

  final String title;
  final String? accentText;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text.rich(
          TextSpan(
            style: const TextStyle(
              color: Color(0xFF101020),
              fontSize: 27,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
            children: [
              TextSpan(text: title),
              if (accentText != null)
                TextSpan(
                  text: accentText,
                  style: const TextStyle(color: AppColors.onboardingPurple),
                ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.deepPurple,
            fontSize: 15,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _BusinessHeader extends StatelessWidget {
  const _BusinessHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 68,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            'assets/images/business_vendor_header.png',
            width: 205,
            height: 66,
            fit: BoxFit.contain,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.palePurple,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: onBack,
                tooltip: 'Back',
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.deepPurple,
                  size: 23,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessPageBackground extends StatelessWidget {
  const _BusinessPageBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(
          left: -100,
          top: -105,
          child: Container(
            width: 330,
            height: 210,
            decoration: const BoxDecoration(
              color: Color(0xFFF9F5FF),
              borderRadius: BorderRadius.all(Radius.elliptical(180, 110)),
            ),
          ),
        ),
        Positioned(
          right: -120,
          bottom: -180,
          child: Container(
            width: 300,
            height: 360,
            decoration: const BoxDecoration(
              color: Color(0xFFF8F2FF),
              borderRadius: BorderRadius.all(Radius.elliptical(160, 190)),
            ),
          ),
        ),
      ],
    );
  }
}

class _BusinessPrimaryButton extends StatelessWidget {
  const _BusinessPrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF9038F4), Color(0xFF8A35F0)],
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

class _BackLink extends StatelessWidget {
  const _BackLink({
    required this.label,
    required this.onPressed,
    this.underline = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.deepPurple,
          textStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            decoration: underline ? TextDecoration.underline : null,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

class _BusinessField {
  const _BusinessField(
    this.label,
    this.hint,
    this.icon, {
    this.keyboard = TextInputType.text,
    this.lines = 1,
    this.options,
    this.required = true,
    this.isDate = false,
    this.maxLength,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextInputType keyboard;
  final int lines;
  final List<String>? options;
  final bool required;
  final bool isDate;
  final int? maxLength;
}
