import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/vendor_registration_data.dart';
import '../services/vendor_email_verification.dart';
import 'customer_registration_components.dart';
import 'vendor_registration_components.dart';

class IndvenScreen5 extends StatefulWidget {
  const IndvenScreen5({
    required this.data,
    required this.verification,
    required this.onBack,
    required this.onVerified,
    super.key,
  });

  final VendorRegistrationData data;
  final VendorEmailVerification verification;
  final VoidCallback onBack;
  final ValueChanged<VendorRegistrationData> onVerified;

  @override
  State<IndvenScreen5> createState() => _IndvenScreen5State();
}

class _IndvenScreen5State extends State<IndvenScreen5> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final List<TextEditingController> _codeControllers;
  late final List<FocusNode> _focusNodes;
  final FocusNode _emailFocusNode = FocusNode();
  bool _editingEmail = true;
  bool _isVerifying = false;

  String get _code =>
      _codeControllers.map((controller) => controller.text).join();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.data.email);
    _codeControllers = List.generate(6, (_) => TextEditingController());
    _focusNodes = List.generate(6, (_) => FocusNode());
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    for (final controller in _codeControllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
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
    if (_isVerifying) return;
    if (!_formKey.currentState!.validate()) return;
    if (_code.length != _codeControllers.length) {
      showAppNotice(context, 'Enter the 6-digit verification code.');
      return;
    }

    setState(() => _isVerifying = true);
    final result = await widget.verification.verifyCode(
      _emailController.text.trim().toLowerCase(),
      _code,
    );
    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (result == VendorEmailVerificationResult.invalidCode) {
      showAppNotice(context, 'That verification code is not valid.');
      return;
    }
    widget.onVerified(
      widget.data.copyWith(email: _emailController.text.trim().toLowerCase()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        children: [
          CustomerRegistrationHeader(onBack: widget.onBack),
          const SizedBox(height: 8),
          const VendorIllustration(
            icon: Icons.mark_email_unread_rounded,
            secondaryIcon: Icons.verified_user_rounded,
            height: 184,
          ),
          const SizedBox(height: 6),
          const VendorStepHeading(
            title: 'Email ',
            accentText: 'Verification',
            subtitle: 'Enter the 6-digit code to verify your email address.',
          ),
          const SizedBox(height: 18),
          Form(
            key: _formKey,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.palePurple,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.email_outlined,
                        color: AppColors.onboardingPurple,
                        size: 23,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _emailController,
                          focusNode: _emailFocusNode,
                          readOnly: !_editingEmail,
                          keyboardType: TextInputType.emailAddress,
                          validator: emailValidator,
                          decoration: const InputDecoration(
                            hintText: 'Enter your email address',
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() => _editingEmail = !_editingEmail);
                          if (_editingEmail) {
                            FocusScope.of(context)
                                .requestFocus(_emailFocusNode);
                          }
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.deepPurple,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                        child: Text(_editingEmail ? 'Done' : 'Change'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5D6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Prototype only: no email is sent. Enter 123456 to continue.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF795B00),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    for (
                      var index = 0;
                      index < _codeControllers.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(width: 7),
                      Expanded(
                        child: SizedBox(
                          height: 54,
                          child: TextField(
                            key: ValueKey('vendor-verification-digit-$index'),
                            controller: _codeControllers[index],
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
                                borderSide: const BorderSide(
                                  color: AppColors.onboardingPurple,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.deepPurple,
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
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => showAppNotice(
                    context,
                    'Prototype only: no email is sent. Use 123456 to continue.',
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.deepPurple,
                  ),
                  child: const Text('Didn’t receive the code?  Resend Code'),
                ),
                const SizedBox(height: 16),
                VendorContinueButton(label: 'Verify Email', onPressed: _verify),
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
