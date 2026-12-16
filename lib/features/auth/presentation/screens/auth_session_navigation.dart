import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'welcome_screen.dart';

Future<void> signOutToWelcome(BuildContext context) async {
  await Supabase.instance.client.auth.signOut();
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const AuthWelcomeScreen()),
    (route) => false,
  );
}
