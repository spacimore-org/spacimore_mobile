import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/vendor_registration_data.dart';
import 'customer_registration_components.dart';
import 'vendor_registration_components.dart';

class IndvenScreen4 extends StatefulWidget {
  const IndvenScreen4({
    required this.data,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final VendorRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<VendorRegistrationData> onContinue;

  @override
  State<IndvenScreen4> createState() => _IndvenScreen4State();
}

class _IndvenScreen4State extends State<IndvenScreen4> {
  static const _banks = [
    'Access Bank',
    'First Bank',
    'Guaranty Trust Bank',
    'United Bank for Africa',
    'Zenith Bank',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _accountNumberController;
  late final TextEditingController _accountNameController;
  String _bankName = '';

  @override
  void initState() {
    super.initState();
    _accountNumberController = TextEditingController(
      text: widget.data.accountNumber,
    );
    _accountNameController = TextEditingController(
      text: widget.data.accountName,
    );
    _bankName = widget.data.bankName;
  }

  @override
  void dispose() {
    _accountNumberController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    widget.onContinue(
      widget.data.copyWith(
        bankName: _bankName,
        accountNumber: _accountNumberController.text.trim(),
        accountName: _accountNameController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return VendorRegistrationPage(
      step: 4,
      onBack: widget.onBack,
      children: [
        const VendorIllustration(
          icon: Icons.account_balance_rounded,
          secondaryIcon: Icons.credit_card_rounded,
          height: 168,
        ),
        const VendorStepHeading(
          title: 'Bank & Payout ',
          accentText: 'Information',
          subtitle:
              'Provide your bank details to receive payments from MarketPlace',
        ),
        const SizedBox(height: 28),
        Form(
          key: _formKey,
          child: Column(
            children: [
              _BankField(
                value: _bankName,
                banks: _banks,
                onChanged: (value) => setState(() => _bankName = value ?? ''),
              ),
              const SizedBox(height: 18),
              RegistrationInput(
                controller: _accountNumberController,
                label: 'Account Number *',
                hint: 'Enter account number',
                keyboardType: TextInputType.number,
                prefixIcon: Icons.credit_card_outlined,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter your account number';
                  }
                  if (value.trim().length != 10) {
                    return 'Enter a valid 10-digit account number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              RegistrationInput(
                controller: _accountNameController,
                label: 'Account Name *',
                hint: 'Account name as seen in bank account',
                prefixIcon: Icons.person_outline,
                validator: (value) =>
                    requiredFieldValidator(value, 'Enter the account name'),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppColors.palePurple,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      color: AppColors.deepPurple,
                      size: 20,
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Prototype only: payout details are not stored or sent.',
                        style: TextStyle(
                          color: AppColors.deepPurple,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              VendorContinueButton(label: 'Continue', onPressed: _continue),
            ],
          ),
        ),
      ],
    );
  }
}

class _BankField extends StatelessWidget {
  const _BankField({
    required this.value,
    required this.banks,
    required this.onChanged,
  });

  final String value;
  final List<String> banks;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            'Bank Name *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: value.isEmpty ? null : value,
          validator: (selected) => selected == null ? 'Select your bank' : null,
          decoration: InputDecoration(
            hintText: 'Select Bank',
            prefixIcon: const Icon(
              Icons.account_balance_outlined,
              color: AppColors.onboardingPurple,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFD0D0D0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFD0D0D0)),
            ),
          ),
          items: [
            for (final bank in banks)
              DropdownMenuItem(value: bank, child: Text(bank)),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
