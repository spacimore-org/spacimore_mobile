import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/platform/system_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureSystemUi();
  runApp(const SpacimoreApp());
}
