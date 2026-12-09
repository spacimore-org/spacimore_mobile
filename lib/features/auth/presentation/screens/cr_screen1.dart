import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';

class CrScreen1 extends StatefulWidget {
  const CrScreen1({required this.onBack, required this.onContinue, super.key});

  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  State<CrScreen1> createState() => _CrScreen1State();
}

class _CrScreen1State extends State<CrScreen1> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_formKey.currentState!.validate()) {
      widget.onContinue();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          SizedBox(
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/images/marketplace-logo.png',
                  width: 215,
                  height: 69,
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
                      onPressed: widget.onBack,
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
          ),
          const SizedBox(height: 18),
          const _ProgressIndicator(),
          const SizedBox(height: 20),
          const Text.rich(
            TextSpan(
              style: TextStyle(
                color: Colors.black,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
              children: [
                TextSpan(text: 'Create '),
                TextSpan(
                  text: 'Your Account',
                  style: TextStyle(color: AppColors.onboardingPurple),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            "Let's get started, tell us a little bit about\nyourself",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 22),
          InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: () =>
                showAppNotice(context, 'Photo upload is not connected yet.'),
            child: Column(
              children: [
                SizedBox(
                  width: 104,
                  height: 104,
                  child: Stack(
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1EFFD),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 70,
                          color: AppColors.onboardingPurple,
                        ),
                      ),
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.onboardingPurple,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tap to upload Photo',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const Text(
                  'JPG, PNG (Max 2MB)',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              children: [
                AppFormField(
                  controller: _firstNameController,
                  label: 'First Name',
                  hint: 'Enter your first name',
                  icon: Icons.person_outline,
                  validator: (value) =>
                      requiredFieldValidator(value, 'Enter your first name'),
                ),
                const SizedBox(height: 18),
                AppFormField(
                  controller: _lastNameController,
                  label: 'Last Name',
                  hint: 'Enter your last name',
                  icon: Icons.person_outline,
                  validator: (value) =>
                      requiredFieldValidator(value, 'Enter your last name'),
                ),
                const SizedBox(height: 28),
                PrimaryButton(label: 'Continue', onPressed: _continue),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressIndicator extends StatelessWidget {
  const _ProgressIndicator();

  @override
  Widget build(BuildContext context) {
    const labels = ['Personal\nInfo', 'Contact\nInfo', 'Security', 'Complete'];

    return Column(
      children: [
        Row(
          children: [
            for (var index = 0; index < 4; index++) ...[
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: index == 0 ? AppColors.onboardingPurple : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: index == 0
                        ? AppColors.onboardingPurple
                        : const Color(0xFFD2D2D2),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: index == 0 ? Colors.white : AppColors.muted,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (index < 3)
                Expanded(
                  child: Container(
                    height: 2,
                    color: index == 0
                        ? AppColors.onboardingPurple
                        : const Color(0xFF767676),
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < labels.length; index++)
              Expanded(
                child: Text(
                  labels[index],
                  textAlign: index == 0
                      ? TextAlign.left
                      : index == 3
                      ? TextAlign.right
                      : TextAlign.center,
                  style: TextStyle(
                    color: index == 0
                        ? AppColors.onboardingPurple
                        : AppColors.muted,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
