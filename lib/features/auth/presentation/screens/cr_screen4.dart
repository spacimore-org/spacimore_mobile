import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/customer_registration_data.dart';
import '../services/customer_email_verification.dart';
import 'customer_registration_components.dart';

class CrScreen4 extends StatefulWidget {
  const CrScreen4({
    required this.data,
    required this.verification,
    required this.onBack,
    required this.onVerified,
    super.key,
  });

  final CustomerRegistrationData data;
  final CustomerEmailVerification verification;
  final VoidCallback onBack;
  final ValueChanged<CustomerRegistrationData> onVerified;

  @override
  State<CrScreen4> createState() => _CrScreen4State();
}

class _CrScreen4State extends State<CrScreen4> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  String get _code => _controllers.map((controller) => controller.text).join();

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(6, (_) => TextEditingController());
    _focusNodes = List.generate(6, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  String get _maskedEmail {
    final parts = widget.data.email.split('@');
    if (parts.length != 2) return widget.data.email;
    final visible = parts.first.length > 1
        ? parts.first.substring(0, 2)
        : parts.first;
    return '$visible***@${parts.last}';
  }

  void _onDigitChanged(int index, String value) {
    if (value.isNotEmpty && index < _focusNodes.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  Future<void> _verify() async {
    if (_code.length != _controllers.length) {
      showAppNotice(context, 'Enter the 6-digit verification code.');
      return;
    }

    late final EmailVerificationResult result;
    try {
      result = await widget.verification.verifyCode(widget.data.email, _code);
    } catch (error) {
      if (mounted) showAppNotice(context, error.toString());
      return;
    }
    if (!mounted) return;

    switch (result) {
      case EmailVerificationResult.verified:
        widget.onVerified(widget.data);
      case EmailVerificationResult.invalidCode:
        showAppNotice(context, 'That verification code is not valid.');
      case EmailVerificationResult.unavailable:
        showAppNotice(context, 'Email verification is unavailable.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomerRegistrationPage(
      step: 3,
      onBack: widget.onBack,
      children: [
        const _EmailVerificationIllustration(),
        const SizedBox(height: 12),
        RegistrationStepHeading(
          title: 'Verify Your ',
          accentText: 'Email',
          subtitle: 'Enter the verification code for $_maskedEmail',
          centered: true,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.palePurple,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Enter the 6-digit code sent to your email address.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.deepPurple,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            for (var index = 0; index < _controllers.length; index++) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: TextField(
                    key: ValueKey('verification-digit-$index'),
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(1),
                    ],
                    onChanged: (value) => _onDigitChanged(index, value),
                    decoration: InputDecoration(
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFD0D0D0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.onboardingPurple,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Didn’t receive the code?',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            TextButton(
              onPressed: _resendCode,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.onboardingPurple,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: const Text('Resend Code'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        RegistrationContinueButton(label: 'Verify', onPressed: _verify),
      ],
    );
  }

  Future<void> _resendCode() async {
    try {
      await widget.verification.resendCode(widget.data.email);
      if (mounted) showAppNotice(context, 'A new verification code was sent.');
    } catch (error) {
      if (mounted) showAppNotice(context, error.toString());
    }
  }
}

class _EmailVerificationIllustration extends StatelessWidget {
  const _EmailVerificationIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Center(
        child: SizedBox(
          width: 210,
          height: 150,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 200,
                height: 118,
                decoration: BoxDecoration(
                  color: AppColors.palePurple,
                  borderRadius: BorderRadius.circular(70),
                ),
              ),
              Container(
                width: 86,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.deepPurple, width: 7),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.email_outlined,
                  color: AppColors.deepPurple,
                  size: 40,
                ),
              ),
              Positioned(
                right: 28,
                bottom: 22,
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: const BoxDecoration(
                    color: AppColors.onboardingPurple,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_outlined,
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
