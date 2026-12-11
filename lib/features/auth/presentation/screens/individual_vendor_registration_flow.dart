import 'package:material_ui/material_ui.dart';

import '../../../marketplace/presentation/screens/customer_dashboard_screen.dart';
import '../../../marketplace/presentation/screens/indstore_screen.dart';
import '../models/vendor_registration_data.dart';
import '../services/vendor_email_verification.dart';
import 'indven_screen.dart';
import 'indven_screen1.dart';
import 'indven_screen2.dart';
import 'indven_screen3.dart';
import 'indven_screen4.dart';
import 'indven_screen5.dart';
import 'indven_screen6.dart';
import 'indven_screen7.dart';
import 'indven_owner_screen.dart';

class IndividualVendorRegistrationFlow extends StatefulWidget {
  const IndividualVendorRegistrationFlow({super.key});

  @override
  State<IndividualVendorRegistrationFlow> createState() =>
      _IndividualVendorRegistrationFlowState();
}

class _IndividualVendorRegistrationFlowState
    extends State<IndividualVendorRegistrationFlow> {
  final VendorEmailVerification _verification =
      const DemoVendorEmailVerification();
  VendorRegistrationData _data = const VendorRegistrationData();
  int _step = 0;

  void _updateData(VendorRegistrationData data) {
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

  void _openStore() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => IndstoreScreen(
          storeName: _data.storeName.isEmpty ? 'Your Store' : _data.storeName,
          email: _data.email,
        ),
      ),
    );
  }

  void _continueShopping() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => CustomerDashboardScreen(
          customerName: _data.storeName,
          email: _data.email,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return switch (_step) {
      0 => IndvenScreen(
        onBack: _previous,
        onContinue: () => _updateData(_data),
      ),
      1 => IndvenScreen1(
        data: _data,
        onBack: _previous,
        onContinue: _updateData,
      ),
      2 => IndvenOwnerScreen(
        data: _data,
        onBack: _previous,
        onContinue: _updateData,
      ),
      3 => IndvenScreen2(
        data: _data,
        onBack: _previous,
        onContinue: _updateData,
      ),
      4 => IndvenScreen3(
        data: _data,
        onBack: _previous,
        onContinue: _updateData,
      ),
      5 => IndvenScreen4(
        data: _data,
        onBack: _previous,
        onContinue: _updateData,
      ),
      6 => IndvenScreen5(
        data: _data,
        verification: _verification,
        onBack: _previous,
        onVerified: _updateData,
      ),
      7 => IndvenScreen6(
        data: _data,
        onBack: _previous,
        onContinue: _updateData,
      ),
      _ => IndvenScreen7(
        data: _data.copyWith(password: ''),
        onBack: _previous,
        onGoToStore: _openStore,
        onContinueShopping: _continueShopping,
      ),
    };
  }
}
