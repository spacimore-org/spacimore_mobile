import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/vendor_registration_data.dart';
import 'customer_registration_components.dart';
import 'vendor_registration_components.dart';

class IndvenScreen7 extends StatelessWidget {
  const IndvenScreen7({
    required this.data,
    required this.onBack,
    required this.onGoToStore,
    required this.onContinueShopping,
    super.key,
  });

  final VendorRegistrationData data;
  final VoidCallback onBack;
  final VoidCallback onGoToStore;
  final VoidCallback onContinueShopping;

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        children: [
          CustomerRegistrationHeader(onBack: onBack),
          const SizedBox(height: 66),
          const Icon(
            Icons.verified_rounded,
            color: AppColors.onboardingPurple,
            size: 126,
          ),
          const SizedBox(height: 22),
          const VendorStepHeading(
            title: 'Store ',
            accentText: 'Created',
            subtitle: 'Your prototype store is ready. Connect Supabase to create and save a real vendor account.',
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
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFE1D5FD),
                  child: Icon(
                    Icons.storefront_rounded,
                    color: AppColors.onboardingPurple,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.storeName.isEmpty ? 'Your Store' : data.storeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Store ID: DEMO-MP0001',
                        style: TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4F8ED),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Demo Active',
                    style: TextStyle(
                      color: Color(0xFF16934A),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          VendorContinueButton(label: 'Go to Store', onPressed: onGoToStore),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: onContinueShopping,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.onboardingPurple,
                side: const BorderSide(color: AppColors.onboardingPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Continue Shopping'),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Prototype only: registration and payout information are not saved.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.deepPurple, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
