/// Builds the backup file name: `web-pocket-backup-YYYYMMDD-HHmm.json`.
///
/// Uses the supplied local time so the name matches the user's clock.
String backupFileName(DateTime localTime) {
  String two(int value) => value.toString().padLeft(2, '0');
  final String date =
      '${localTime.year.toString().padLeft(4, '0')}'
      '${two(localTime.month)}${two(localTime.day)}';
  final String time = '${two(localTime.hour)}${two(localTime.minute)}';
  return 'web-pocket-backup-$date-$time.json';
}
