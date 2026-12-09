import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/vendor_registration_data.dart';
import 'vendor_registration_components.dart';

class IndvenScreen2 extends StatelessWidget {
  const IndvenScreen2({
    required this.data,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final VendorRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<VendorRegistrationData> onContinue;

  @override
  Widget build(BuildContext context) {
    return VendorRegistrationPage(
      step: 1,
      onBack: onBack,
      children: [
        const VendorIllustration(
          icon: Icons.image_outlined,
          secondaryIcon: Icons.file_upload_outlined,
          height: 166,
        ),
        const VendorStepHeading(
          title: 'Store ',
          accentText: 'Media',
          subtitle: 'Upload your store logo and banner so customers can connect easily',
        ),
        const SizedBox(height: 22),
        _UploadPanel(
          label: 'Store Logo *',
          recommendation: 'Recommended: 200 x 200px\n(PNG, JPG)',
          onTap: () => _showUploadNotice(context),
        ),
        const SizedBox(height: 12),
        _UploadPanel(
          label: 'Store Banner *',
          recommendation: 'Recommended: 1200 x 400px\n(PNG, JPG)',
          onTap: () => _showUploadNotice(context),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.palePurple,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.onboardingPurple),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Prototype only: photo uploads become available when storage is connected.',
                  style: TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        VendorContinueButton(
          label: 'Continue',
          onPressed: () => onContinue(data),
        ),
        const SizedBox(height: 8),
        VendorSkipButton(
          label: 'Skip for now',
          onPressed: () => onContinue(data),
        ),
      ],
    );
  }

  void _showUploadNotice(BuildContext context) {
    showAppNotice(
      context,
      'Photo uploads are not connected in this prototype.',
    );
  }
}

class _UploadPanel extends StatelessWidget {
  const _UploadPanel({
    required this.label,
    required this.recommendation,
    required this.onTap,
  });

  final String label;
  final String recommendation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  recommendation,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 122,
            height: 92,
            child: OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.onboardingPurple,
                backgroundColor: Colors.white.withValues(alpha: 0.6),
                side: const BorderSide(
                  color: Color(0xFFB8A0DD),
                  style: BorderStyle.solid,
                ),
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 24),
                  SizedBox(height: 2),
                  Text(
                    'Tap to upload',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontSize: 11),
                  ),
                  Text(
                    'Or drag and drop',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted, fontSize: 9),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
