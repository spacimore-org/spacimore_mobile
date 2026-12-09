import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/vendor_registration_data.dart';
import 'customer_registration_components.dart';
import 'vendor_registration_components.dart';

class IndvenScreen6 extends StatefulWidget {
  const IndvenScreen6({
    required this.data,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final VendorRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<VendorRegistrationData> onContinue;

  @override
  State<IndvenScreen6> createState() => _IndvenScreen6State();
}

class _IndvenScreen6State extends State<IndvenScreen6> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmController;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController(text: widget.data.password);
    _confirmController = TextEditingController();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  List<bool> get _requirements {
    final password = _passwordController.text;
    return [
      password.length >= 8,
      RegExp(r'[A-Z]').hasMatch(password),
      RegExp(r'[a-z]').hasMatch(password),
      RegExp(r'\d').hasMatch(password),
      RegExp(r'[^A-Za-z0-9]').hasMatch(password),
    ];
  }

  String? _passwordValidator(String? value) {
    final password = value ?? '';
    if (password.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Include an uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Include a lowercase letter';
    }
    if (!RegExp(r'\d').hasMatch(password)) return 'Include a number';
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      return 'Include a special character';
    }
    return null;
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    widget.onContinue(widget.data.copyWith(password: _passwordController.text));
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        children: [
          CustomerRegistrationHeader(onBack: widget.onBack),
          const SizedBox(height: 4),
          const VendorIllustration(
            icon: Icons.lock_rounded,
            secondaryIcon: Icons.password_rounded,
            height: 190,
          ),
          const VendorStepHeading(
            title: 'Password Creation & ',
            accentText: 'Account Security',
            subtitle: 'Create a strong password to keep your account safe and secure.',
          ),
          const SizedBox(height: 22),
          Form(
            key: _formKey,
            child: Column(
              children: [
                RegistrationInput(
                  controller: _passwordController,
                  label: 'Password *',
                  hint: 'Enter password',
                  obscureText: _obscurePassword,
                  prefixIcon: Icons.lock_outline,
                  validator: _passwordValidator,
                  onChanged: (_) => setState(() {}),
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    tooltip: _obscurePassword
                        ? 'Show password'
                        : 'Hide password',
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.deepPurple,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _PasswordRequirements(requirements: _requirements),
                const SizedBox(height: 18),
                RegistrationInput(
                  controller: _confirmController,
                  label: 'Confirm Password *',
                  hint: 'Confirm password',
                  obscureText: _obscureConfirm,
                  prefixIcon: Icons.lock_outline,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    tooltip: _obscureConfirm
                        ? 'Show password'
                        : 'Hide password',
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.deepPurple,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.palePurple,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.verified_user_rounded,
                        color: AppColors.deepPurple,
                        size: 32,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Your information is protected. Passwords are kept only in this demo flow.',
                          style: TextStyle(
                            color: AppColors.deepPurple,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                VendorContinueButton(label: 'Continue', onPressed: _continue),
                const SizedBox(height: 8),
                VendorSkipButton(label: 'Back', onPressed: widget.onBack),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordRequirements extends StatelessWidget {
  const _PasswordRequirements({required this.requirements});

  final List<bool> requirements;

  static const _labels = [
    'Minimum 8 characters',
    'Include uppercase letter',
    'Include lowercase letter',
    'Include number',
    'Include special character (@, #, etc.)',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < _labels.length; index++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Icon(
                  requirements[index]
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: requirements[index]
                      ? const Color(0xFF5CC325)
                      : AppColors.onboardingPurple,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _labels[index],
                    style: TextStyle(
                      color: requirements[index]
                          ? AppColors.deepPurple
                          : AppColors.muted,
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
}
