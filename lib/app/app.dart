import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import 'app_shell.dart';
import 'providers/settings_providers.dart';
import 'providers/share_in_providers.dart';

/// Global navigator key so share-in events can push S06 from outside a
/// widget tree. [AppNavigator] keeps its static API for widget callers.
final GlobalKey<NavigatorState> appNavigatorKey =
    GlobalKey<NavigatorState>();

/// Root widget: themes, theme mode and the initial route (the shell).
///
/// The theme mode comes from persisted settings (S09 Theme row). Status bar
/// and navigation bar styles follow the active theme through the
/// [AnnotatedRegion] builder. Share-in events received before the first frame
/// are queued by the coordinator and delivered after the shell is mounted.
class WebPocketApp extends ConsumerStatefulWidget {
  const WebPocketApp({super.key});

  @override
  ConsumerState<WebPocketApp> createState() => _WebPocketAppState();
}

class _WebPocketAppState extends ConsumerState<WebPocketApp>
    with WidgetsBindingObserver {
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final AppLifecycleState? current = WidgetsBinding.instance.lifecycleState;
    if (current != null) _lifecycle = current;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(shareInCoordinatorProvider)
          .start(
            navigatorKey: appNavigatorKey,
            isForeground: () => _lifecycle == AppLifecycleState.resumed,
          );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      navigatorKey: appNavigatorKey,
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
