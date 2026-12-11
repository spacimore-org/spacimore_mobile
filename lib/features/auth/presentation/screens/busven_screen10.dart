import 'package:material_ui/material_ui.dart';

import '../models/business_vendor_registration_data.dart';
import 'business_vendor_registration_step.dart';

class BusvenScreen10 extends StatelessWidget {
  const BusvenScreen10({
    required this.data,
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  final BusinessVendorRegistrationData data;
  final VoidCallback onBack;
  final ValueChanged<BusinessVendorRegistrationData> onContinue;

  @override
  Widget build(BuildContext context) => BusinessVendorRegistrationStep(
    step: 10,
    data: data,
    onBack: onBack,
    onContinue: onContinue,
  );
}
