import 'package:material_ui/material_ui.dart';

import '../../../data/models/collection.dart';
import 'widgets/create_collection_form.dart';

/// S08 - Create Collection bottom sheet, also used in INVENTED edit mode
/// (prefilled name, description and icon; same layout and tokens).
class CreateCollectionSheet extends StatelessWidget {
  const CreateCollectionSheet({this.collection, super.key});

  /// Non-null opens the sheet in edit mode for this collection.
  final Collection? collection;

  @override
  Widget build(BuildContext context) {
    return CreateCollectionForm(collection: collection);
  }
}
