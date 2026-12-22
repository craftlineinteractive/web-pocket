import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import 'app_shell.dart';
import 'providers/settings_providers.dart';

/// Root widget: themes, theme mode and the initial route (the shell).
///
/// The theme mode comes from persisted settings (S09 Theme row). Status bar
/// and navigation bar styles follow the active theme through the
/// [AnnotatedRegion] builder.
class WebPocketApp extends ConsumerWidget {
  const WebPocketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: SharedStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (BuildContext context, Widget? child) =>
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: AppTheme.overlayStyle(Theme.of(context).brightness),
            child: child ?? const SizedBox.shrink(),
          ),
      home: const AppShell(),
    );
  }
}
