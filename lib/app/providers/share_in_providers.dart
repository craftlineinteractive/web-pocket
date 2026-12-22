import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/save/presentation/save_content_screen.dart';
import '../../features/share/providers/share_in_session.dart';
import '../share/share_in_coordinator.dart';
import 'clock_provider.dart';
import 'share_providers.dart';

/// App-wide share-in coordinator. Created once per ProviderScope.
final Provider<ShareInCoordinator> shareInCoordinatorProvider =
    Provider<ShareInCoordinator>((Ref ref) {
      final ShareInCoordinator coordinator = ShareInCoordinator(
        gateway: ref.watch(shareInGatewayProvider),
        clock: () => ref.read(clockProvider)(),
        onOpenSession: (ShareInSession session) =>
            ref.read(shareInSessionProvider.notifier).open(session),
        onReplaceSession: (int id, content) =>
            ref.read(shareInSessionProvider.notifier).replaceContent(id, content),
        onPushSession: (NavigatorState navigator, ShareInSession session) {
          navigator.push<void>(
            MaterialPageRoute<void>(
              builder: (_) => SaveContentScreen(shareIn: session),
            ),
          );
        },
        isEdited: () => ref.read(shareInSessionProvider)?.edited ?? false,
        activeSessionId: () => ref.read(shareInSessionProvider)?.id,
      );
      ref.onDispose(coordinator.dispose);
      return coordinator;
    });
