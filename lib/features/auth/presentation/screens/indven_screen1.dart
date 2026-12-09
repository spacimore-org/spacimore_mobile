import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/vendor_registration_data.dart';
import 'customer_registration_components.dart';
import 'vendor_registration_components.dart';

class IndvenScreen1 extends StatefulWidget {
  const IndvenScreen1({
    required this.data,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final VendorRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<VendorRegistrationData> onContinue;

  @override
  State<IndvenScreen1> createState() => _IndvenScreen1State();
}

class _IndvenScreen1State extends State<IndvenScreen1> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _socialController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.data.storeName);
    _descriptionController = TextEditingController(
      text: widget.data.description,
    );
    _socialController = TextEditingController(text: widget.data.socialMedia);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _socialController.dispose();
    super.dispose();
  }

  VendorRegistrationData _updatedData() {
    return widget.data.copyWith(
      storeName: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      socialMedia: _socialController.text.trim(),
    );
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    widget.onContinue(_updatedData());
  }

  @override
  Widget build(BuildContext context) {
    return VendorRegistrationPage(
      step: 0,
      onBack: widget.onBack,
      children: [
        const VendorIllustration(
          icon: Icons.storefront_rounded,
          secondaryIcon: Icons.person_rounded,
          height: 170,
        ),
        const VendorStepHeading(
          title: 'Store ',
          accentText: 'Information',
          subtitle: 'Let’s complete your profile to make your store more trustworthy and visible',
        ),
        const SizedBox(height: 22),
        Form(
          key: _formKey,
          child: Column(
            children: [
              RegistrationInput(
                controller: _nameController,
                label: 'Store Name *',
                hint: 'Enter your store name',
                prefixIcon: Icons.storefront_outlined,
                validator: (value) =>
                    requiredFieldValidator(value, 'Enter your store name'),
              ),
              const SizedBox(height: 16),
              _DescriptionField(controller: _descriptionController),
              const SizedBox(height: 16),
              RegistrationInput(
                controller: _socialController,
                label: 'Social Media (Optional)',
                hint: 'https://facebook.com/yourstore',
                keyboardType: TextInputType.url,
                prefixIcon: Icons.link_rounded,
              ),
              const SizedBox(height: 24),
              VendorContinueButton(label: 'Continue', onPressed: _continue),
              const SizedBox(height: 8),
              VendorSkipButton(
                label: 'Skip for now',
                onPressed: () => widget.onContinue(_updatedData()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DescriptionField extends StatelessWidget {
  const _DescriptionField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            'Store Description *',
            style: TextStyle(
              color: Color(0xFF222222),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          maxLength: 500,
          maxLines: 3,
          validator: (value) =>
              requiredFieldValidator(value, 'Tell customers about your store'),
          decoration: InputDecoration(
            hintText: 'Tell customers about your store',
            prefixIcon: const Padding(
              padding: EdgeInsets.only(bottom: 42),
              child: Icon(
                Icons.description_outlined,
                color: AppColors.onboardingPurple,
              ),
            ),
            counterStyle: const TextStyle(color: AppColors.muted),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 14,
              horizontal: 14,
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
        ),
      ],
    );
  }
}
