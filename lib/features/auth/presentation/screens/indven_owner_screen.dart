import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/vendor_registration_data.dart';
import 'customer_registration_components.dart';
import 'vendor_registration_components.dart';

class IndvenOwnerScreen extends StatefulWidget {
  const IndvenOwnerScreen({
    required this.data,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final VendorRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<VendorRegistrationData> onContinue;

  @override
  State<IndvenOwnerScreen> createState() => _IndvenOwnerScreenState();
}

class _IndvenOwnerScreenState extends State<IndvenOwnerScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _dateOfBirthController;
  late final TextEditingController _phoneController;
  String _gender = '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.data.ownerName);
    _emailController = TextEditingController(text: widget.data.email);
    _dateOfBirthController = TextEditingController(
      text: _formatDate(widget.data.ownerDateOfBirth),
    );
    _phoneController = TextEditingController(text: widget.data.ownerPhone);
    _gender = widget.data.ownerGender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dateOfBirthController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return '';
    return '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final selectedDate = DateTime.tryParse(widget.data.ownerDateOfBirth);
    final initialDate = selectedDate != null && !selectedDate.isAfter(now)
        ? selectedDate
        : DateTime(now.year - 18, now.month, now.day);
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (date == null) return;
    setState(() {
      _dateOfBirthController.text =
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.day.toString().padLeft(2, '0')}/'
          '${date.year}';
    });
  }

  String? _phoneValidator(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Enter the owner’s phone number';
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    final dateParts = _dateOfBirthController.text.split('/');
    widget.onContinue(
      widget.data.copyWith(
        ownerName: _nameController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        ownerDateOfBirth: '${dateParts[2]}-${dateParts[0]}-${dateParts[1]}',
        ownerGender: _gender,
        ownerPhone: _phoneController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        children: [
          CustomerRegistrationHeader(onBack: widget.onBack),
          const SizedBox(height: 18),
          const VendorRegistrationProgress(step: 1),
          const SizedBox(height: 24),
          const _OwnerIllustration(),
          const SizedBox(height: 8),
          const RegistrationStepHeading(
            title: 'Owner’s Personal ',
            accentText: 'Information',
            subtitle: 'Tell us about the business owner.',
            centered: true,
          ),
          const SizedBox(height: 20),
          Form(
            key: _formKey,
            child: Column(
              children: [
                RegistrationInput(
                  controller: _nameController,
                  label: 'Full Name *',
                  hint: 'Enter owner’s full name',
                  prefixIcon: Icons.person,
                  validator: (value) => requiredFieldValidator(
                    value,
                    'Enter the owner’s full name',
                  ),
                ),
                const SizedBox(height: 14),
                RegistrationInput(
                  controller: _emailController,
                  label: 'Email Address *',
                  hint: 'Enter owner’s email address',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: emailValidator,
                ),
                const SizedBox(height: 14),
                RegistrationInput(
                  controller: _dateOfBirthController,
                  label: 'Date of Birth *',
                  hint: 'Select date of birth',
                  prefixIcon: Icons.calendar_month_outlined,
                  readOnly: true,
                  onTap: _selectDate,
                  suffix: IconButton(
                    onPressed: _selectDate,
                    tooltip: 'Choose date of birth',
                    icon: const Icon(Icons.keyboard_arrow_down),
                  ),
                  validator: (value) => requiredFieldValidator(
                    value,
                    'Select the owner’s date of birth',
                  ),
                ),
                const SizedBox(height: 14),
                _GenderField(
                  value: _gender,
                  onChanged: (value) => setState(() => _gender = value ?? ''),
                ),
                const SizedBox(height: 14),
                RegistrationInput(
                  controller: _phoneController,
                  label: 'Phone Number *',
                  hint: 'Enter owner’s phone number',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone,
                  validator: _phoneValidator,
                ),
                const SizedBox(height: 20),
                VendorContinueButton(label: 'Continue', onPressed: _continue),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GenderField extends StatelessWidget {
  const _GenderField({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            'Gender *',
            style: TextStyle(
              color: Color(0xFF222222),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: value.isEmpty ? null : value,
          validator: (selected) =>
              selected == null ? 'Select the owner’s gender' : null,
          decoration: InputDecoration(
            hintText: 'Select gender',
            prefixIcon: const Icon(
              Icons.wc_outlined,
              color: AppColors.onboardingPurple,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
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
          items: const [
            DropdownMenuItem(value: 'Female', child: Text('Female')),
            DropdownMenuItem(value: 'Male', child: Text('Male')),
            DropdownMenuItem(
              value: 'Prefer not to say',
              child: Text('Prefer not to say'),
            ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _OwnerIllustration extends StatelessWidget {
  const _OwnerIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 218,
      child: Center(
        child: SizedBox(
          width: 280,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 260,
                height: 174,
                decoration: BoxDecoration(
                  color: AppColors.palePurple,
                  borderRadius: BorderRadius.circular(120),
                ),
              ),
              const Positioned(
                top: 20,
                right: 24,
                child: Icon(
                  Icons.auto_awesome,
                  color: AppColors.onboardingPurple,
                  size: 28,
                ),
              ),
              Positioned(
                bottom: 16,
                child: Container(
                  width: 150,
                  height: 118,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFA27BEF), AppColors.deepPurple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(76),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 100,
                  ),
                ),
              ),
              Positioned(
                right: 36,
                bottom: 20,
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.onboardingPurple,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(
                    Icons.business_center_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
