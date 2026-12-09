import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/vendor_registration_data.dart';
import 'customer_registration_components.dart';
import 'vendor_registration_components.dart';

class IndvenScreen3 extends StatefulWidget {
  const IndvenScreen3({
    required this.data,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final VendorRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<VendorRegistrationData> onContinue;

  @override
  State<IndvenScreen3> createState() => _IndvenScreen3State();
}

class _IndvenScreen3State extends State<IndvenScreen3> {
  static const _categories = [
    'Fashion & Clothing',
    'Electronics',
    'Home & Living',
    'Beauty & Personal Care',
    'Food & Groceries',
    'Sports & Outdoors',
    'Other',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _addressController;
  String _category = '';
  late TimeOfDay _openingTime;
  late TimeOfDay _closingTime;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(text: widget.data.address);
    _category = widget.data.category;
    _openingTime = _parseTime(
      widget.data.openingTime,
      const TimeOfDay(hour: 9, minute: 0),
    );
    _closingTime = _parseTime(
      widget.data.closingTime,
      const TimeOfDay(hour: 17, minute: 0),
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  TimeOfDay _parseTime(String value, TimeOfDay fallback) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$').firstMatch(value);
    if (match == null) return fallback;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (match.group(3) == 'PM' && hour < 12) hour += 12;
    if (match.group(3) == 'AM' && hour == 12) hour = 0;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(TimeOfDay value) {
    final hour = value.hourOfPeriod == 0 ? 12 : value.hourOfPeriod;
    final minute = value.minute.toString().padLeft(2, '0');
    final period = value.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Future<void> _selectTime({required bool opening}) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: opening ? _openingTime : _closingTime,
    );
    if (selected == null) return;
    setState(() {
      if (opening) {
        _openingTime = selected;
      } else {
        _closingTime = selected;
      }
    });
  }

  VendorRegistrationData _updatedData() {
    return widget.data.copyWith(
      category: _category,
      address: _addressController.text.trim(),
      openingTime: _formatTime(_openingTime),
      closingTime: _formatTime(_closingTime),
    );
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    widget.onContinue(_updatedData());
  }

  @override
  Widget build(BuildContext context) {
    return VendorRegistrationPage(
      step: 2,
      onBack: widget.onBack,
      children: [
        const SizedBox(height: 58),
        const VendorStepHeading(
          title: 'Business ',
          accentText: 'Category',
          subtitle: 'Let’s complete your profile to make your store more trustworthy and visible',
        ),
        const SizedBox(height: 28),
        Form(
          key: _formKey,
          child: Column(
            children: [
              _StoreCategoryField(
                value: _category,
                categories: _categories,
                onChanged: (value) => setState(() => _category = value ?? ''),
              ),
              const SizedBox(height: 18),
              RegistrationInput(
                controller: _addressController,
                label: 'Store Address *',
                hint: 'Enter your business address',
                keyboardType: TextInputType.streetAddress,
                prefixIcon: Icons.location_on_outlined,
                validator: (value) =>
                    requiredFieldValidator(value, 'Enter your store address'),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _TimePickerField(
                      label: 'Opening',
                      value: _openingTime.format(context),
                      onTap: () => _selectTime(opening: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimePickerField(
                      label: 'Closing',
                      value: _closingTime.format(context),
                      onTap: () => _selectTime(opening: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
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

class _StoreCategoryField extends StatelessWidget {
  const _StoreCategoryField({
    required this.value,
    required this.categories,
    required this.onChanged,
  });

  final String value;
  final List<String> categories;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            'Store Category *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: value.isEmpty ? null : value,
          validator: (selected) =>
              selected == null ? 'Select a store category' : null,
          decoration: InputDecoration(
            hintText: 'Select Store Category',
            prefixIcon: const Icon(
              Icons.grid_view_rounded,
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
            for (final category in categories)
              DropdownMenuItem(value: category, child: Text(category)),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _TimePickerField extends StatelessWidget {
  const _TimePickerField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.onboardingPurple,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.muted,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              side: const BorderSide(color: Color(0xFFBDBDBD)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                const Icon(
                  Icons.access_time,
                  color: AppColors.onboardingPurple,
                  size: 17,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
