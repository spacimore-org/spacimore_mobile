import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import 'customer_registration_components.dart';

class VendorRegistrationPage extends StatelessWidget {
  const VendorRegistrationPage({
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
          VendorRegistrationProgress(step: step),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }
}

class VendorRegistrationProgress extends StatelessWidget {
  const VendorRegistrationProgress({required this.step, super.key});

  final int step;

  static const _labels = [
    'Store\nInfo',
    'Owner\nInfo',
    'Store\nLogo',
    'Store\nCategory',
    'Bank\nInfo',
    'Review',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 36,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    for (var index = 0; index < _labels.length - 1; index++)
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
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: index == step
                            ? AppColors.onboardingPurple
                            : index < step
                            ? const Color(0xFF777780)
                            : const Color(0xFFF4F3F8),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: index <= step ? Colors.white : AppColors.muted,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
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
                    fontSize: 11,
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

class VendorStepHeading extends StatelessWidget {
  const VendorStepHeading({
    required this.title,
    required this.subtitle,
    this.accentText,
    this.centered = true,
    super.key,
  });

  final String title;
  final String subtitle;
  final String? accentText;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return RegistrationStepHeading(
      title: title,
      accentText: accentText,
      subtitle: subtitle,
      centered: centered,
    );
  }
}

class VendorIllustration extends StatelessWidget {
  const VendorIllustration({
    required this.icon,
    this.secondaryIcon,
    this.height = 154,
    super.key,
  });

  final IconData icon;
  final IconData? secondaryIcon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: SizedBox(
          width: 236,
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 220,
                height: height * 0.68,
                decoration: BoxDecoration(
                  color: AppColors.palePurple,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              Container(
                width: 110,
                height: 86,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFA27BEF), AppColors.deepPurple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x337538E8),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 58),
              ),
              if (secondaryIcon case final icon?)
                Positioned(
                  right: 24,
                  bottom: 20,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: AppColors.onboardingPurple,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: Colors.white, size: 32),
                  ),
                ),
              const Positioned(
                right: 22,
                top: 16,
                child: Icon(
                  Icons.auto_awesome,
                  color: AppColors.onboardingPurple,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VendorContinueButton extends StatelessWidget {
  const VendorContinueButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      label: label,
      height: 50,
      backgroundColor: AppColors.onboardingPurple,
      onPressed: onPressed,
    );
  }
}

class VendorSkipButton extends StatelessWidget {
  const VendorSkipButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.deepPurple,
          textStyle: const TextStyle(
            decoration: TextDecoration.underline,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}
