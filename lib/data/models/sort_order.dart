/// Sort orders for saved item lists (S02, S04).
///
/// Sorting always happens in SQL ORDER BY, never in Dart. Titles compare
/// case-insensitively; ties break on `createdAt DESC`, then `id ASC`.
enum ItemSort { newest, oldest, titleAsc, titleDesc }

/// Sort orders for the S03 collection list.
///
/// Item counts come from SQL. Ties break on name (case-insensitive), then id.
enum CollectionSort { nameAZ, newest, mostItems }
