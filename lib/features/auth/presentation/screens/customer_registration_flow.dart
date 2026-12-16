import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/backend/supabase_config.dart';
import '../../../marketplace/presentation/screens/customer_dashboard_screen.dart';
import '../models/customer_registration_data.dart';
import '../services/customer_email_verification.dart';
import '../../../../shared/widgets/auth_components.dart';
import 'cr_screen1.dart';
import 'cr_screen2.dart';
import 'cr_screen3.dart';
import 'cr_screen4.dart';
import 'cr_screen5.dart';
import 'marketplace_dashboard_router.dart';

class CustomerRegistrationFlow extends StatefulWidget {
  const CustomerRegistrationFlow({this.verification, super.key});

  final CustomerEmailVerification? verification;

  @override
  State<CustomerRegistrationFlow> createState() =>
      _CustomerRegistrationFlowState();
}

class _CustomerRegistrationFlowState extends State<CustomerRegistrationFlow> {
  late final CustomerEmailVerification _verification =
      widget.verification ?? SupabaseCustomerEmailVerification();
  CustomerRegistrationData _data = const CustomerRegistrationData();
  int _step = 0;
  bool _isCreatingAccount = false;

  void _updateData(CustomerRegistrationData data) {
    setState(() {
      _data = data;
      _step++;
    });
  }

  void _createAccount(CustomerRegistrationData data) {
    unawaited(_registerCustomer(data));
  }

  Future<void> _registerCustomer(CustomerRegistrationData data) async {
    setState(() => _isCreatingAccount = true);
    try {
      final needsEmailVerification = await _verification.createAccount(data);
      if (!mounted) return;
      setState(() {
        _data = data;
        _step = needsEmailVerification ? 3 : 4;
      });
    } catch (error) {
      if (mounted) showAppNotice(context, error.toString());
    } finally {
      if (mounted) setState(() => _isCreatingAccount = false);
    }
  }

  void _previous() {
    if (_step == 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _step--);
  }

  void _openDashboard() {
    final user = SupabaseConfig.isConfigured
        ? Supabase.instance.client.auth.currentUser
        : null;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => user == null
            ? CustomerDashboardScreen(
                customerName: _data.fullName,
                email: _data.email,
              )
            : dashboardForUser(user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return switch (_step) {
      0 => CrScreen1(data: _data, onBack: _previous, onContinue: _updateData),
      1 => CrScreen2(data: _data, onBack: _previous, onContinue: _updateData),
      2 => CrScreen3(
        data: _data,
        onBack: _previous,
        onContinue: _createAccount,
        isSubmitting: _isCreatingAccount,
      ),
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
