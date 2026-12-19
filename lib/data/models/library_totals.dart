/// Library-wide totals derived by SQL COUNT queries.
class LibraryTotals {
  const LibraryTotals({
    required this.totalItems,
    required this.totalCollections,
  });

  final int totalItems;
  final int totalCollections;
}
