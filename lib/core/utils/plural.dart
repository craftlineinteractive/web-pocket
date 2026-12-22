/// Count label helper so singular and plural text is correct everywhere.
library;

/// Returns `<count> <singular>` when [count] is 1, otherwise
/// `<count> <plural>`. The words come from the app strings files.
String pluralCount(int count, String singular, String plural) =>
    '$count ${count == 1 ? singular : plural}';
