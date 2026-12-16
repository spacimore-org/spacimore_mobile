import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/backend/supabase_config.dart';
import 'core/platform/system_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureSystemUi();
  await SupabaseConfig.initialize();
  runApp(const SpacimoreApp());
}
