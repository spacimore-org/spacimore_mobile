import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/customer_registration_data.dart';
import 'customer_registration_components.dart';

class CrScreen1 extends StatefulWidget {
  const CrScreen1({
    required this.data,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final CustomerRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<CustomerRegistrationData> onContinue;

  @override
  State<CrScreen1> createState() => _CrScreen1State();
}

class _CrScreen1State extends State<CrScreen1> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _dateOfBirthController;
  String _gender = '';

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.data.firstName);
    _lastNameController = TextEditingController(text: widget.data.lastName);
    _dateOfBirthController = TextEditingController(
      text: _formatDate(widget.data.dateOfBirth),
    );
    _gender = widget.data.gender;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _dateOfBirthController.dispose();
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
    final date = await showDatePicker(
      context: context,
      initialDate:
          DateTime.tryParse(widget.data.dateOfBirth) ??
          DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (date == null) return;
    _dateOfBirthController.text =
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    final date = _dateOfBirthController.text;
    final dateParts = date.split('/');
    final storedDate = dateParts.length == 3
        ? '${dateParts[2]}-${dateParts[0]}-${dateParts[1]}'
        : '';
    widget.onContinue(
      widget.data.copyWith(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        dateOfBirth: storedDate,
        gender: _gender,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomerRegistrationPage(
      step: 0,
      onBack: widget.onBack,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(
              child: RegistrationStepHeading(
                title: 'Create ',
                accentText: 'Your Account',
                subtitle:
                    "Let's get started, tell us a little bit about yourself",
              ),
            ),
            const SizedBox(width: 8),
            _ProfilePhotoPlaceholder(
              onTap: () => showAppNotice(
                context,
                'Photo upload will be available when storage is connected.',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Form(
          key: _formKey,
          child: Column(
            children: [
              RegistrationInput(
                controller: _firstNameController,
                label: 'First Name *',
                hint: '',
                validator: (value) =>
                    requiredFieldValidator(value, 'Enter your first name'),
              ),
              const SizedBox(height: 14),
              RegistrationInput(
                controller: _lastNameController,
                label: 'Last Name *',
                hint: '',
                validator: (value) =>
                    requiredFieldValidator(value, 'Enter your last name'),
              ),
              const SizedBox(height: 14),
              RegistrationInput(
                controller: _dateOfBirthController,
                label: 'Date of Birth (optional)',
                hint: 'mm/dd/yyyy',
                readOnly: true,
                onTap: _selectDate,
                suffix: IconButton(
                  onPressed: _selectDate,
                  tooltip: 'Choose date of birth',
                  icon: const Icon(Icons.calendar_today_outlined),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _gender.isEmpty ? null : _gender,
                decoration: InputDecoration(
                  labelText: 'Gender (optional)',
                  hintText: 'Select gender',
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
                onChanged: (value) => setState(() => _gender = value ?? ''),
              ),
              const SizedBox(height: 22),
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

class _ProfilePhotoPlaceholder extends StatelessWidget {
  const _ProfilePhotoPlaceholder({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(60),
      onTap: onTap,
      child: SizedBox(
        width: 118,
        child: Column(
          children: [
            SizedBox(
              width: 74,
              height: 74,
              child: Stack(
                children: [
                  Container(
                    width: 74,
                    height: 74,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE9E1FC),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      size: 52,
                      color: AppColors.onboardingPurple,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.onboardingPurple,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap to upload Photo',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 13,
                height: 1.2,
              ),
            ),
            const Text(
              'JPG, PNG (Max 2MB) • Optional',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
