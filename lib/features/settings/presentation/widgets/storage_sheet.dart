import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/backup_providers.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/format_bytes.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../data/repositories/storage_repository.dart';
import 'settings_stat_row.dart';

/// INVENTED (C4): Storage Management sheet with the real database files
/// (db + WAL + SHM), the temporary cache size and row counts.
class StorageSheet extends ConsumerWidget {
  const StorageSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const StorageSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<StorageSnapshot> async = ref.watch(
      storageSnapshotProvider,
    );
    final StorageSnapshot? snapshot = async.asData?.value;
    final String none = SettingsStrings.settingsStorageNone;

    return AppBottomSheet(
      title: SettingsStrings.settingsStorage,
      subtitle: SettingsStrings.settingsStorageSheetSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SettingsStatRow(
            label: SettingsStrings.settingsStorageDatabase,
            value: snapshot == null
                ? none
                : formatBytes(snapshot.databaseBytes),
            subtitle: snapshot == null
                ? null
                : SettingsStrings.settingsStorageDatabaseParts(
                    formatBytes(snapshot.dbFileBytes),
                    formatBytes(snapshot.walBytes),
                    formatBytes(snapshot.shmBytes),
                  ),
          ),
          SettingsStatRow(
            label: SettingsStrings.settingsStorageCache,
            value: snapshot == null ? none : formatBytes(snapshot.cacheBytes),
          ),
          SettingsStatRow(
            label: SettingsStrings.settingsStorageItems,
            value: snapshot == null ? none : '${snapshot.itemCount}',
          ),
          SettingsStatRow(
            label: SettingsStrings.settingsStorageCollections,
            value: snapshot == null ? none : '${snapshot.collectionCount}',
          ),
          SettingsStatRow(
            label: SettingsStrings.settingsStorageTags,
            value: snapshot == null ? none : '${snapshot.tagCount}',
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}
