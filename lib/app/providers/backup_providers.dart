import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../data/repositories/device_storage_repository.dart';
import '../../data/repositories/storage_repository.dart';
import '../../data/services/backup_file_gateway.dart';
import 'database_provider.dart';

/// Real storage reader wired to the app database and platform directories.
final Provider<StorageRepository> storageRepositoryProvider =
    Provider<StorageRepository>((Ref ref) {
      return DeviceStorageRepository(database: ref.watch(databaseProvider));
    });

/// File picking and saving for backup export and import. Tests override this.
final Provider<BackupFileGateway> backupFileGatewayProvider =
    Provider<BackupFileGateway>((Ref ref) => const FilePickerBackupFileGateway());

/// Storage usage for the S09 Storage row and Storage Management sheet.
final FutureProvider<StorageSnapshot> storageSnapshotProvider =
    FutureProvider.autoDispose<StorageSnapshot>((Ref ref) {
      return ref.watch(storageRepositoryProvider).read();
    });

/// App version read from the platform. [AppVersion] fields are the raw
/// `pubspec.yaml` version and build number.
class AppVersion {
  const AppVersion({required this.version, required this.buildNumber});

  final String version;
  final String buildNumber;
}

/// Returns `null` when the platform does not report a version (for example
/// in widget tests). The UI then hides the version instead of inventing one.
final FutureProvider<AppVersion?> appVersionProvider =
    FutureProvider<AppVersion?>((Ref ref) async {
      try {
        final PackageInfo info = await PackageInfo.fromPlatform();
        return AppVersion(
          version: info.version,
          buildNumber: info.buildNumber,
        );
      } catch (_) {
        return null;
      }
    });
