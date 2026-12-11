import 'package:material_ui/material_ui.dart';

import '../../../marketplace/presentation/screens/business_vendor_dashboard_screen.dart';
import '../models/business_vendor_registration_data.dart';
import 'busven_screen.dart';
import 'busven_screen1.dart';
import 'busven_screen2.dart';
import 'busven_screen3.dart';
import 'busven_screen4.dart';
import 'busven_screen5.dart';
import 'busven_screen6.dart';
import 'busven_screen7.dart';
import 'busven_screen8.dart';
import 'busven_screen9.dart';
import 'busven_screen10.dart';

class BusinessVendorRegistrationFlow extends StatefulWidget {
  const BusinessVendorRegistrationFlow({super.key});

  @override
  State<BusinessVendorRegistrationFlow> createState() =>
      _BusinessVendorRegistrationFlowState();
}

class _BusinessVendorRegistrationFlowState
    extends State<BusinessVendorRegistrationFlow> {
  BusinessVendorRegistrationData _data = const BusinessVendorRegistrationData();
  int _step = 0;

  void _continue(BusinessVendorRegistrationData data) {
    if (_step == 10) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              BusinessVendorDashboardScreen(storeName: data.storeName),
        ),
      );
      return;
    }
    setState(() {
      _data = data;
      _step++;
    });
  }

  void _back() {
    if (_step == 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _step--);
  }

  @override
  Widget build(BuildContext context) {
    final onContinue = _continue;
    final onBack = _back;
    final data = _data;
    return switch (_step) {
      0 => BusvenScreen(data: data, onBack: onBack, onContinue: onContinue),
      1 => BusvenScreen1(data: data, onBack: onBack, onContinue: onContinue),
      2 => BusvenScreen2(data: data, onBack: onBack, onContinue: onContinue),
      3 => BusvenScreen3(data: data, onBack: onBack, onContinue: onContinue),
      4 => BusvenScreen4(data: data, onBack: onBack, onContinue: onContinue),
      5 => BusvenScreen5(data: data, onBack: onBack, onContinue: onContinue),
      6 => BusvenScreen6(data: data, onBack: onBack, onContinue: onContinue),
      7 => BusvenScreen7(data: data, onBack: onBack, onContinue: onContinue),
      8 => BusvenScreen8(data: data, onBack: onBack, onContinue: onContinue),
      9 => BusvenScreen9(data: data, onBack: onBack, onContinue: onContinue),
      _ => BusvenScreen10(data: data, onBack: onBack, onContinue: onContinue),
    };
  }
}
