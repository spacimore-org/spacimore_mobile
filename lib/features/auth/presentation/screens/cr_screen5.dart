import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/customer_registration_data.dart';
import 'customer_registration_components.dart';

class CrScreen5 extends StatelessWidget {
  const CrScreen5({
    required this.data,
    required this.onBack,
    required this.onDashboard,
    super.key,
  });

  final CustomerRegistrationData data;
  final VoidCallback onBack;
  final VoidCallback onDashboard;

  @override
  Widget build(BuildContext context) {
    final initial = data.firstName.isEmpty ? 'C' : data.firstName[0];

    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        children: [
          CustomerRegistrationHeader(onBack: onBack),
          const SizedBox(height: 130),
          const RegistrationStepHeading(
            title: 'Registration ',
            accentText: 'Success',
            subtitle: 'Your prototype account is ready. Connect Supabase to create a real account.',
            centered: true,
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.palePurple,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: const Color(0xFFE1D5FD),
                  child: Text(
                    initial.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.deepPurple,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.fullName.isEmpty ? 'New Customer' : data.fullName,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Customer ID: DEMO-0001',
                        style: TextStyle(color: AppColors.muted, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.verified,
                  color: AppColors.onboardingPurple,
                  size: 28,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          RegistrationContinueButton(
            label: 'Go to Dashboard',
            onPressed: onDashboard,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: onDashboard,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.onboardingPurple,
                side: const BorderSide(color: AppColors.onboardingPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Continue Shopping'),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Prototype only: registration is not yet saved to Supabase.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.deepPurple,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
