import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../models/customer_registration_data.dart';
import 'customer_registration_components.dart';

class CrScreen3 extends StatefulWidget {
  const CrScreen3({
    required this.data,
    required this.onBack,
    required this.onContinue,
    this.isSubmitting = false,
    super.key,
  });

  final CustomerRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<CustomerRegistrationData> onContinue;
  final bool isSubmitting;

  @override
  State<CrScreen3> createState() => _CrScreen3State();
}

class _CrScreen3State extends State<CrScreen3> {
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

  int get _strength {
    final password = _passwordController.text;
    if (password.isEmpty) return 0;
    var score = 0;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'\d').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    return score;
  }

  String get _strengthLabel {
    if (_strength == 5) return 'Strong';
    if (_strength >= 2) return 'Medium';
    return 'Weak';
  }

  Color get _strengthColor {
    if (_strength == 5) return const Color(0xFF5CC325);
    if (_strength >= 2) return const Color(0xFFE6A100);
    return AppColors.onboardingPurple;
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    widget.onContinue(widget.data.copyWith(password: _passwordController.text));
  }

  String? _customerPasswordValidator(String? value) {
    if (value == null || value.isEmpty) return 'Enter a new password';
    if (value.length < 12) return 'Use at least 12 characters';
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Include an uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Include a lowercase letter';
    }
    if (!RegExp(r'\d').hasMatch(value)) return 'Include a number';
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
      return 'Include a special character';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return CustomerRegistrationPage(
      step: 2,
      onBack: widget.onBack,
      children: [
        const RegistrationStepHeading(
          title: 'Security',
          subtitle: 'Create a secured password',
          titleColor: AppColors.onboardingPurple,
        ),
        const SizedBox(height: 34),
        Form(
          key: _formKey,
          child: Column(
            children: [
              RegistrationInput(
                controller: _passwordController,
                label: 'New Password *',
                hint: 'Enter a new password',
                obscureText: _obscurePassword,
                prefixIcon: Icons.lock_outline,
                validator: _customerPasswordValidator,
                onChanged: (_) => setState(() {}),
                suffix: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.onboardingPurple,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _PasswordStrength(
                score: _strength,
                label: _strengthLabel,
                color: _strengthColor,
              ),
              const SizedBox(height: 16),
              RegistrationInput(
                controller: _confirmController,
                label: 'Confirm New Password *',
                hint: 'Confirm your new password',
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
                  tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.onboardingPurple,
                  ),
                ),
              ),
              const SizedBox(height: 48),
              RegistrationContinueButton(
                label: widget.isSubmitting ? 'Creating Account...' : 'Continue',
                onPressed: widget.isSubmitting ? () {} : _continue,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PasswordStrength extends StatelessWidget {
  const _PasswordStrength({
    required this.score,
    required this.label,
    required this.color,
  });

  final int score;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < 4; index++) ...[
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: score > index ? color : const Color(0xFFD8D8D8),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          if (index < 3) const SizedBox(width: 8),
        ],
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
