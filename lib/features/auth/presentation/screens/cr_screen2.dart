import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/customer_registration_data.dart';
import 'customer_registration_components.dart';

class CrScreen2 extends StatefulWidget {
  const CrScreen2({
    required this.data,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final CustomerRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<CustomerRegistrationData> onContinue;

  @override
  State<CrScreen2> createState() => _CrScreen2State();
}

class _CrScreen2State extends State<CrScreen2> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.data.email);
    _phoneController = TextEditingController(text: widget.data.phone);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _phoneValidator(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Enter your phone number';
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    widget.onContinue(
      widget.data.copyWith(
        email: _emailController.text.trim().toLowerCase(),
        phone: _phoneController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomerRegistrationPage(
      step: 1,
      onBack: widget.onBack,
      children: [
        const RegistrationStepHeading(
          title: 'Contact ',
          accentText: 'Info',
          subtitle: 'Enter your contact information',
        ),
        const SizedBox(height: 32),
        Form(
          key: _formKey,
          child: Column(
            children: [
              RegistrationInput(
                controller: _emailController,
                label: 'Email Address *',
                hint: 'Enter your email address',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
                validator: emailValidator,
              ),
              const SizedBox(height: 22),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 2, bottom: 7),
                    child: Text(
                      'Phone No *',
                      style: TextStyle(
                        color: Color(0xFF222222),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFD0D0D0)),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Row(
                          children: [
                            Text(
                              '+234',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.keyboard_arrow_down, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          validator: _phoneValidator,
                          style: const TextStyle(fontSize: 16),
                          decoration: InputDecoration(
                            hintText: '700 000 0000',
                            suffixIcon: const Icon(
                              Icons.phone,
                              color: AppColors.onboardingPurple,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 15,
                              horizontal: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: const BorderSide(
                                color: Color(0xFFD0D0D0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: const BorderSide(
                                color: Color(0xFFD0D0D0),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 30),
              RegistrationContinueButton(
                label: 'Continue',
                onPressed: _continue,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
