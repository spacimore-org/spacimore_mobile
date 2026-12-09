import 'package:material_ui/material_ui.dart';

import '../../../marketplace/presentation/screens/customer_dashboard_screen.dart';
import '../models/customer_registration_data.dart';
import '../services/customer_email_verification.dart';
import 'cr_screen1.dart';
import 'cr_screen2.dart';
import 'cr_screen3.dart';
import 'cr_screen4.dart';
import 'cr_screen5.dart';

class CustomerRegistrationFlow extends StatefulWidget {
  const CustomerRegistrationFlow({super.key});

  @override
  State<CustomerRegistrationFlow> createState() =>
      _CustomerRegistrationFlowState();
}

class _CustomerRegistrationFlowState extends State<CustomerRegistrationFlow> {
  final CustomerEmailVerification _verification =
      const DemoCustomerEmailVerification();
  CustomerRegistrationData _data = const CustomerRegistrationData();
  int _step = 0;

  void _updateData(CustomerRegistrationData data) {
    setState(() {
      _data = data;
      _step++;
    });
  }

  void _previous() {
    if (_step == 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _step--);
  }

  void _openDashboard() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => CustomerDashboardScreen(
          customerName: _data.fullName,
          email: _data.email,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return switch (_step) {
      0 => CrScreen1(data: _data, onBack: _previous, onContinue: _updateData),
      1 => CrScreen2(data: _data, onBack: _previous, onContinue: _updateData),
      2 => CrScreen3(data: _data, onBack: _previous, onContinue: _updateData),
      3 => CrScreen4(
        data: _data,
        verification: _verification,
        onBack: _previous,
        onVerified: _updateData,
      ),
      _ => CrScreen5(
        data: _data.copyWith(password: ''),
        onBack: _previous,
        onDashboard: _openDashboard,
      ),
    };
  }
}
