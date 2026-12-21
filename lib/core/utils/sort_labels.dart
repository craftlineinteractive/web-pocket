import '../constants/app_strings.dart';
import '../widgets/sort_options_sheet.dart';
import '../../data/models/sort_order.dart';

/// Visible label for an item sort order (S02, S04).
String itemSortLabel(ItemSort sort) {
  return switch (sort) {
    ItemSort.newest => SavedStrings.savedSortLabel,
    ItemSort.oldest => SavedStrings.savedSortOldest,
    ItemSort.titleAsc => SavedStrings.savedSortTitleAZ,
    ItemSort.titleDesc => SavedStrings.savedSortTitleZA,
  };
}

/// Choices shown in the item sort sheet.
const List<SortChoice<ItemSort>> itemSortChoices = <SortChoice<ItemSort>>[
  SortChoice(value: ItemSort.newest, label: SavedStrings.savedSortLabel),
  SortChoice(value: ItemSort.oldest, label: SavedStrings.savedSortOldest),
  SortChoice(value: ItemSort.titleAsc, label: SavedStrings.savedSortTitleAZ),
  SortChoice(value: ItemSort.titleDesc, label: SavedStrings.savedSortTitleZA),
];

/// Visible label for a collection sort order (S03).
String collectionSortLabel(CollectionSort sort) {
  return switch (sort) {
    CollectionSort.nameAZ => CollectionsStrings.collectionsSortNameAZ,
    CollectionSort.newest => CollectionsStrings.collectionsSortNewest,
    CollectionSort.mostItems => CollectionsStrings.collectionsSortMostItems,
  };
}

/// Choices shown in the collection sort sheet.
const List<SortChoice<CollectionSort>> collectionSortChoices =
    <SortChoice<CollectionSort>>[
      SortChoice(
        value: CollectionSort.nameAZ,
        label: CollectionsStrings.collectionsSortNameAZ,
      ),
      SortChoice(
        value: CollectionSort.newest,
        label: CollectionsStrings.collectionsSortNewest,
      ),
      SortChoice(
        value: CollectionSort.mostItems,
        label: CollectionsStrings.collectionsSortMostItems,
      ),
    ];
