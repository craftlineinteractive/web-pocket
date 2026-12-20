import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import 'app_shell.dart';

/// Root widget: themes, theme mode and the initial route (the shell).
///
/// No routing package is used; the only navigation in this batch is the bottom
/// navigation inside [AppShell].
class WebPocketApp extends StatelessWidget {
  const WebPocketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: SharedStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      builder: (BuildContext context, Widget? child) =>
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: AppTheme.overlayStyle(Theme.of(context).brightness),
            child: child ?? const SizedBox.shrink(),
          ),
      home: const AppShell(),
    );
  }
}
