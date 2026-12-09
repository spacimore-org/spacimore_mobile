import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';

class CustomerRegistrationPage extends StatelessWidget {
  const CustomerRegistrationPage({
    required this.step,
    required this.onBack,
    required this.children,
    super.key,
  });

  final int step;
  final VoidCallback onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        children: [
          CustomerRegistrationHeader(onBack: onBack),
          const SizedBox(height: 18),
          CustomerRegistrationProgress(step: step),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }
}

class CustomerRegistrationHeader extends StatelessWidget {
  const CustomerRegistrationHeader({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            'assets/images/marketplace-logo.png',
            width: 215,
            height: 60,
            fit: BoxFit.contain,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.palePurple,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: onBack,
                tooltip: 'Back',
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.purple,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomerRegistrationProgress extends StatelessWidget {
  const CustomerRegistrationProgress({required this.step, super.key});

  final int step;

  static const _labels = [
    'Personal\nInfo',
    'Contact\nInfo',
    'Security',
    'Verify',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  children: [
                    for (var index = 0; index < 3; index++)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: index < step
                              ? AppColors.onboardingPurple
                              : const Color(0xFFD8D8E0),
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var index = 0; index < _labels.length; index++)
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: index == step
                            ? AppColors.onboardingPurple
                            : index < step
                            ? const Color(0xFF777780)
                            : const Color(0xFFF4F3F8),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: index <= step
                              ? Colors.transparent
                              : const Color(0xFFE0DFE7),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: index <= step ? Colors.white : AppColors.muted,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var index = 0; index < _labels.length; index++)
              Expanded(
                child: Text(
                  _labels[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: index == step
                        ? AppColors.onboardingPurple
                        : AppColors.muted,
                    fontSize: 14,
                    fontWeight: index == step
                        ? FontWeight.w700
                        : FontWeight.w500,
                    height: 1.15,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class RegistrationStepHeading extends StatelessWidget {
  const RegistrationStepHeading({
    required this.title,
    required this.subtitle,
    this.accentText,
    this.titleColor = Colors.black,
    this.centered = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final String? accentText;
  final Color titleColor;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final titleText = accentText == null
        ? TextSpan(text: title)
        : TextSpan(
            children: [
              TextSpan(text: title),
              TextSpan(
                text: accentText,
                style: const TextStyle(color: AppColors.onboardingPurple),
              ),
            ],
          );
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            style: TextStyle(
              color: titleColor,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
            children: [titleText],
          ),
          textAlign: centered ? TextAlign.center : TextAlign.start,
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class RegistrationInput extends StatelessWidget {
  const RegistrationInput({
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffix,
    this.onTap,
    this.onChanged,
    this.readOnly = false,
    this.inputFormatters,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF222222),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          obscureText: obscureText,
          readOnly: readOnly,
          onTap: onTap,
          onChanged: onChanged,
          inputFormatters: inputFormatters,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.muted, fontSize: 15),
            prefixIcon: prefixIcon == null
                ? null
                : Icon(prefixIcon, color: AppColors.onboardingPurple, size: 22),
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 15,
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: AppColors.onboardingPurple,
                width: 1.5,
              ),
            ),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}

class RegistrationContinueButton extends StatelessWidget {
  const RegistrationContinueButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(label: label, height: 50, onPressed: onPressed);
  }
}
