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
  bool _passwordVisible = false;
  late final List<TextEditingController> _verificationControllers;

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
      'Business Category & ',
      'Product Type',
      'Help us understand what you sell.',
    ),
    (
      'Business Documents & ',
      'Verification',
      'Upload the required documents to verify your business.',
    ),
    (
      'Bank & Payout ',
      'Information',
      'Provide your bank details to receive payments from MarketPlace.',
    ),
    (
      'Password Creation & ',
      'Account Security',
      'Create a strong password to keep your account safe and secure.',
    ),
    (
      'Email ',
      'Verification',
      'We’ve sent a 6-digit verification code to your email address.',
    ),
    (
      'Registration ',
      'Successful!',
      'Your vendor account has been successfully created.',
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
          'Electronics',
          'Fashion & Apparel',
          'Home & Living',
          'Health & Beauty',
          'Food & Beverages',
          'Phones & Accessories',
          'Computers & Accessories',
          'Others',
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
    5: [
      _BusinessField(
        'Business Category',
        'Select business category',
        Icons.grid_view_rounded,
        options: [
          'Electronics',
          'Fashion & Apparel',
          'Home & Living',
          'Health & Beauty',
          'Food & Beverages',
          'Phones & Accessories',
          'Computers & Accessories',
          'Others',
        ],
      ),
      _BusinessField(
        'Product Type',
        'Select product type',
        Icons.sell_outlined,
        options: ['Physical Products', 'Digital Products', 'Services'],
      ),
    ],
    7: [
      _BusinessField(
        'Bank Name',
        'Select Bank',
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
        'Enter Account Number',
        Icons.credit_card_outlined,
        keyboard: TextInputType.number,
      ),
      _BusinessField(
        'Account Name',
        'Account Name (as on bank account)',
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
    _verificationControllers = List.generate(6, (_) => TextEditingController());
    _descriptionLength =
        _controllers['Brief Business Description']?.text.length ?? 0;
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final controller in _verificationControllers) {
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
              _BusinessHeader(
                onBack: widget.onBack,
                showBack: widget.step != 10,
              ),
              if (widget.step == 7) ...[
                const SizedBox(height: 14),
                const _BankProgress(),
              ],
              SizedBox(height: widget.step == 0 ? 10 : 8),
              _stepIllustration(),
              _BusinessStepHeading(
                title: title.$1,
                accentText: title.$2,
                subtitle: title.$3,
              ),
              SizedBox(height: widget.step == 0 ? 18 : 20),
              if (widget.step == 0) _welcomeContent(),
              if (_formFields.containsKey(widget.step)) _formContent(),
              if (widget.step == 7) _bankImportantNote(),
              if (widget.step == 6) _documentUploads(context),
              if (widget.step == 8) _passwordContent(),
              if (widget.step == 9) _emailVerification(),
              if (widget.step == 10) _registrationSuccess(),
              const SizedBox(height: 18),
              _BusinessPrimaryButton(
                label: switch (widget.step) {
                  0 => 'Continue',
                  1 => 'Next',
                  7 => 'Save Bank Details',
                  9 => 'Verify Email',
                  10 => 'Go to Dashboard',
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
      4 => 'assets/images/business_vendor_address.png',
      5 => 'assets/images/business_vendor_category.png',
      6 => 'assets/images/business_vendor_documents.png',
      7 => 'assets/images/business_vendor_bank.png',
      8 => 'assets/images/business_vendor_password.png',
      9 => 'assets/images/business_vendor_email.png',
      _ => 'assets/images/business_vendor_success.png',
    };
    return Padding(
      padding: EdgeInsets.only(bottom: widget.step == 0 ? 4 : 0),
      child: SizedBox(
        height: widget.step == 10 ? 330 : (widget.step == 0 ? 210 : 220),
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
          if (widget.step == 5) ...[
            const SizedBox(height: 22),
            _popularCategories(),
          ],
        ],
      ),
    );
  }

  Widget _popularCategories() {
    const categories = [
      ('Electronics', Icons.shopping_cart_outlined),
      ('Fashion & Apparel', Icons.checkroom_outlined),
      ('Home & Living', Icons.home_outlined),
      ('Health & Beauty', Icons.fitness_center_outlined),
      ('Food & Beverages', Icons.restaurant_outlined),
      ('Phones & Accessories', Icons.smartphone_outlined),
      ('Computers & Accessories', Icons.computer_outlined),
      ('Others', Icons.more_horiz),
    ];
    final selected =
        _selections['Business Category'] ??
        widget.data.value('Business Category');
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: Color(0xFFD8C5FF))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Popular Categories',
                style: const TextStyle(
                  color: AppColors.deepPurple,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Expanded(child: Divider(color: Color(0xFFD8C5FF))),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          itemCount: categories.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (context, index) {
            final (label, icon) = categories[index];
            final isSelected = selected == label;
            return InkWell(
              onTap: () =>
                  setState(() => _selections['Business Category'] = label),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.palePurple : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.onboardingPurple
                        : const Color(0xFFE7DCFF),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: AppColors.onboardingPurple, size: 25),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.deepPurple,
                        fontSize: 10,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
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

  Widget _bankImportantNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_rounded, color: AppColors.onboardingPurple, size: 36),
          SizedBox(width: 12),
          SizedBox(
            height: 54,
            child: VerticalDivider(
              color: AppColors.onboardingPurple,
              thickness: 1.2,
              width: 1,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Important Note:',
                  style: TextStyle(
                    color: AppColors.deepPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Make sure the account name matches the bank account details to avoid payment delays.',
                  style: TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
            key: widget.step == 5 && field.label == 'Business Category'
                ? ValueKey(
                    'business-vendor-category-'
                    '${_selections[field.label] ?? widget.data.value(field.label)}',
                  )
                : null,
            isExpanded: true,
            initialValue:
                _selections[field.label] ??
                (widget.data.value(field.label).isEmpty
                    ? null
                    : widget.data.value(field.label)),
            validator: field.required
                ? (value) {
                    final selectedValue =
                        value ??
                        _selections[field.label] ??
                        widget.data.value(field.label);
                    return selectedValue.isEmpty
                        ? 'Select ${field.label.toLowerCase()}'
                        : null;
                  }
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
    const documents = [
      ('Business Registration Certificate', 'PDF, JPG or PNG • Max 5MB', true),
      ('Owner’s ID Card', 'National ID, Driver’s License or Passport', true),
      ('Business Logo', 'JPG or PNG • Max 2MB', false),
      ('Additional Documents', 'Business License, Tax ID, etc.', false),
    ];
    return Column(
      children: [
        for (final (label, details, isRequired) in documents) ...[
          _fieldLabel('$label${isRequired ? ' *' : ' (Optional)'}'),
          _uploadTile(context, label, details, isRequired: isRequired),
          const SizedBox(height: 12),
        ],
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.palePurple,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.verified_user_rounded,
                color: AppColors.onboardingPurple,
                size: 36,
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your information is secure',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'We use industry-standard encryption to protect your data.',
                      style: TextStyle(
                        color: AppColors.deepPurple,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _uploadTile(
    BuildContext context,
    String label,
    String details, {
    required bool isRequired,
  }) {
    return CustomPaint(
      painter: const _DashedRoundedBorderPainter(),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDFF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: () => showAppNotice(
              context,
              'File uploads are not connected in this prototype.',
            ),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.cloud_upload_outlined,
                    color: AppColors.onboardingPurple,
                    size: 36,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tap to upload',
                          style: TextStyle(
                            color: AppColors.onboardingPurple,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          details,
                          style: const TextStyle(
                            color: AppColors.deepPurple,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => showAppNotice(
                      context,
                      isRequired
                          ? '$label is required to verify your business.'
                          : '$label is optional.',
                    ),
                    tooltip: 'About $label',
                    icon: const Icon(
                      Icons.info_outline,
                      color: AppColors.onboardingPurple,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emailVerification() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'We’ve sent a 6-digit verification code to your email address.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.deepPurple,
            fontSize: 16,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.palePurple,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.email_outlined,
                color: AppColors.onboardingPurple,
                size: 29,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.data.ownerEmail.isEmpty
                      ? 'Owner email address'
                      : widget.data.ownerEmail,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF101020),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => showAppNotice(
                  context,
                  'Go back to owner information to change this email address.',
                ),
                child: const Text('Change'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (
              var index = 0;
              index < _verificationControllers.length;
              index++
            )
              SizedBox(
                width: 48,
                height: 56,
                child: TextField(
                  key: index == 0
                      ? const ValueKey('business-vendor-verification-code')
                      : ValueKey('business-vendor-verification-code-$index'),
                  controller: _verificationControllers[index],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 1,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(1),
                  ],
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '—',
                    hintStyle: const TextStyle(color: AppColors.deepPurple),
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.onboardingPurple,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFFD8C5FF),
                        width: 1.4,
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    _selections['verificationCode'] = _verificationControllers
                        .map((controller) => controller.text)
                        .join();
                    if (value.isNotEmpty && index < 5) {
                      FocusScope.of(context).nextFocus();
                    }
                  },
                ),
              ),
          ],
        ),
        const SizedBox(height: 32),
        const Text(
          'Didn’t receive the code?',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.deepPurple, fontSize: 16),
        ),
        TextButton(
          onPressed: () => showAppNotice(
            context,
            'For this prototype, use verification code 123456.',
          ),
          child: const Text('Resend Code'),
        ),
      ],
    );
  }

  Widget _passwordContent() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _passwordField('Password', 'Create a password'),
          const SizedBox(height: 12),
          _passwordRequirements(),
          const SizedBox(height: 20),
          _passwordField('Confirm Password', 'Confirm your password'),
          const SizedBox(height: 20),
          _securityNotice(),
        ],
      ),
    );
  }

  Widget _passwordRequirements() {
    final password = _controllers['Password']?.text ?? '';
    final requirements = [
      ('Minimum 8 characters', password.length >= 8),
      ('Include uppercase letter', RegExp(r'[A-Z]').hasMatch(password)),
      ('Include lowercase letter', RegExp(r'[a-z]').hasMatch(password)),
      ('Include number', RegExp(r'\d').hasMatch(password)),
      (
        'Include special character (@, #, etc.)',
        RegExp(r'[^A-Za-z0-9]').hasMatch(password),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, valid) in requirements)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Icon(
                  valid ? Icons.check_circle : Icons.check_circle_outline,
                  color: AppColors.onboardingPurple,
                  size: 19,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.deepPurple,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _securityNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.verified_user_rounded,
            color: AppColors.onboardingPurple,
            size: 38,
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your information is protected',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'We use industry-standard security measures to keep your data safe.',
                  style: TextStyle(color: AppColors.deepPurple, fontSize: 12),
                ),
              ],
            ),
          ),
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
          obscureText: !_passwordVisible,
          onChanged: label == 'Password' ? (_) => setState(() {}) : null,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Enter ${label.toLowerCase()}';
            }
            if (label == 'Confirm Password' &&
                value != _controllers['Password']!.text) {
              return 'Passwords do not match';
            }
            if (label == 'Password' && !_isPasswordStrong(value)) {
              return 'Meet all password requirements';
            }
            return null;
          },
          decoration: _decoration(
            hint,
            Icons.lock_outline,
            suffix: IconButton(
              onPressed: () =>
                  setState(() => _passwordVisible = !_passwordVisible),
              tooltip: _passwordVisible ? 'Hide password' : 'Show password',
              icon: Icon(
                _passwordVisible ? Icons.visibility_off : Icons.visibility,
                color: AppColors.deepPurple,
              ),
            ),
          ),
        ),
      ],
    );
  }

  bool _isPasswordStrong(String password) =>
      password.length >= 8 &&
      RegExp(r'[A-Z]').hasMatch(password) &&
      RegExp(r'[a-z]').hasMatch(password) &&
      RegExp(r'\d').hasMatch(password) &&
      RegExp(r'[^A-Za-z0-9]').hasMatch(password);

  Widget _registrationSuccess() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle, color: AppColors.onboardingPurple, size: 50),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to MarketPlace!',
                  style: TextStyle(
                    color: Color(0xFF101020),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'You can now start listing your products and growing your business.',
                  style: TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ],
            ),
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
    if (widget.step == 6) {
      showAppNotice(
        context,
        'This prototype lets you continue without uploading files.',
      );
      widget.onContinue(widget.data);
      return;
    }
    if (widget.step == 9) {
      final verificationCode = _verificationControllers
          .map((controller) => controller.text)
          .join();
      if (verificationCode != '123456') {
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

class _BankProgress extends StatelessWidget {
  const _BankProgress();

  static const _stages = [
    'Basic Info',
    'Business Info',
    'Profile Setup',
    'Store Info',
    'Bank Info',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 66,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Positioned(
                left: 28,
                right: 28,
                top: 15,
                child: Container(
                  height: 1.5,
                  color: AppColors.onboardingPurple,
                ),
              ),
              Row(
                children: [
                  for (var index = 0; index < _stages.length; index++)
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            width: 31,
                            height: 31,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppColors.onboardingPurple,
                              shape: BoxShape.circle,
                            ),
                            child: index < _stages.length - 1
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 19,
                                  )
                                : const Text(
                                    '5',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _stages[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: index == _stages.length - 1
                                  ? AppColors.deepPurple
                                  : AppColors.onboardingPurple,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DashedRoundedBorderPainter extends CustomPainter {
  const _DashedRoundedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final border = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
          const Radius.circular(16),
        ),
      );
    final paint = Paint()
      ..color = const Color(0xFFD8C5FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (final metric in border.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += 10) {
        final end = distance + 6 < metric.length ? distance + 6 : metric.length;
        canvas.drawPath(metric.extractPath(distance, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedBorderPainter oldDelegate) =>
      false;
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
  const _BusinessHeader({required this.onBack, this.showBack = true});

  final VoidCallback onBack;
  final bool showBack;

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
          if (showBack)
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
