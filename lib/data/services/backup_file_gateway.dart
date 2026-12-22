import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../backup/backup_models.dart';

/// File picking and saving for backup export and import.
abstract interface class BackupFileGateway {
  /// Lets the user pick a backup file and returns its UTF-8 text.
  ///
  /// Returns `null` when the user cancels. The size limit is checked before
  /// reading; oversized or unreadable files throw [BackupException].
  Future<String?> pickBackupText();

  /// Asks the user where to save [text] under [fileName].
  ///
  /// Returns `true` when saved, `false` when canceled. Write failures throw
  /// [BackupException] with [BackupErrorCode.writeFailed].
  Future<bool> saveBackupText({
    required String fileName,
    required String text,
  });
}

/// [BackupFileGateway] backed by `file_picker`.
class FilePickerBackupFileGateway implements BackupFileGateway {
  const FilePickerBackupFileGateway();

  @override
  Future<String?> pickBackupText() async {
    final PlatformFile? file = await FilePicker.pickFile();
    if (file == null) return null;
    if ((file.lengthSync() ?? 0) > kBackupMaxBytes) {
      throw const BackupException(BackupErrorCode.tooLarge);
    }
    final Uint8List bytes;
    try {
      final int? length = await file.length();
      if (length != null && length > kBackupMaxBytes) {
        throw const BackupException(BackupErrorCode.tooLarge);
      }
      bytes = await file.readAsBytes();
    } catch (error) {
      if (error is BackupException) rethrow;
      throw const BackupException(BackupErrorCode.corrupt, 'read');
    }
    if (bytes.length > kBackupMaxBytes) {
      throw const BackupException(BackupErrorCode.tooLarge);
    }
    try {
      return utf8.decode(bytes);
    } on FormatException {
      throw const BackupException(BackupErrorCode.corrupt, 'utf8');
    }
  }

  @override
  Future<bool> saveBackupText({
    required String fileName,
    required String text,
  }) async {
    final Uint8List bytes = Uint8List.fromList(utf8.encode(text));
    try {
      final Uri? uri = await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/json',
      );
      return uri != null;
    } catch (_) {
      throw const BackupException(BackupErrorCode.writeFailed);
    }
  }
}
