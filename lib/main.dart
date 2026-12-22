import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/providers/settings_providers.dart';
import 'data/repositories/shared_prefs_settings_repository.dart';
import 'data/seed/debug_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load settings before the first frame so the saved theme applies at once
  // and the app never flashes the wrong theme.
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final SharedPrefsSettingsRepository settings =
      SharedPrefsSettingsRepository(prefs);
  await seedDebugDataIfEnabled();
  runApp(
    ProviderScope(
      overrides: [settingsRepositoryProvider.overrideWithValue(settings)],
      child: const WebPocketApp(),
    ),
  );
}
