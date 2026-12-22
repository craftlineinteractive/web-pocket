part of 'save_form.dart';

extension _SaveFormActions on _SaveFormState {
  void _onFieldChanged() {
    if (!mounted) return;
    _refresh(() {
      if (_segment == 0 && !_typeTouched) {
        _type = detectItemTypeFromUrl(_urlController.text);
      }
      if (_urlError != null) _urlError = null;
    });
  }

  void _selectSegment(int index) {
    _refresh(() {
      _segment = index;
      _urlError = null;
      _titleError = null;
      _typeTouched = false;
      if (index == 1) _type = ItemType.note;
      if (index == 2) _type = ItemType.custom;
      if (index == 0) _type = detectItemTypeFromUrl(_urlController.text);
    });
  }

  void _showError(ValidationException error) {
    if (!mounted) return;
    _refresh(() {
      if (error.field == 'url') _urlError = messageForError(error);
      if (error.field == 'title') _titleError = messageForError(error);
      if (error.field == 'description' || error.field == 'tag') {
        _descError = messageForError(error);
      }
    });
  }

  Future<void> _paste() async {
    final ClipboardData? data = await Clipboard.getData('text/plain');
    final String text = (data?.text ?? '').trim();
    if (!mounted) return;
    if (text.isEmpty) {
      AppFeedback.show(context, SaveStrings.saveClipboardEmpty);
      return;
    }
    _urlController.text = text;
    AppFeedback.show(context, SaveStrings.savePastedMessage);
  }

  Future<void> _pickCollection() async {
    final CollectionPickResult? result = await CollectionPickerSheet.show(
      context,
      selectedId: _collectionId,
    );
    if (result == null || !mounted) return;
    if (result.createNew) {
      final created = await AppNavigator.showCreateCollectionSheet(context);
      if (created != null && mounted) {
        _refresh(() => _collectionId = created.id);
      }
      return;
    }
    _refresh(() => _collectionId = result.collectionId);
  }

  Future<void> _editTags() async {
    final List<String>? result = await TagEditorSheet.show(
      context,
      initialTags: _tagNames,
    );
    if (result != null && mounted) _refresh(() => _tagNames = result);
  }

  Future<void> _pickType() async {
    final ItemType? picked = await ContentTypePickerSheet.show(context, _type);
    if (picked != null && mounted) {
      _refresh(() {
        _type = picked;
        _typeTouched = true;
      });
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    _refresh(() {
      _urlError = null;
      _titleError = null;
      _descError = null;
    });
    final String? url;
    final ResolvedTitle resolved;
    final String? description;
    try {
      url = _segment == 1
          ? null
          : validateUrl(_urlController.text, required: requiresUrl(_type));
      resolved = validateItemTitle(
        rawTitle: _titleController.text,
        type: _type,
        rawUrl: url,
      );
      description = validateDescription(_descController.text);
    } on ValidationException catch (error) {
      _showError(error);
      return;
    }

    final SaveItemController controller = ref.read(
      saveItemControllerProvider.notifier,
    );
    if (ref.read(saveItemControllerProvider).isLoading) return;
    if (url != null) {
      final SavedItem? duplicate = await controller.findDuplicate(url);
      if (!mounted) return;
      if (duplicate != null && duplicate.id != widget.initialItem?.id) {
        final bool proceed = await ConfirmDialog.show(
          context,
          title: SaveStrings.saveDuplicateTitle,
          message: SaveStrings.saveDuplicateBody,
          confirmLabel: SaveStrings.saveDuplicateConfirm,
          destructive: false,
        );
        if (!proceed || !mounted) return;
      }
    }
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final SavedItem? saved;
    try {
      if (_isEdit) {
        saved = await controller.update(
          ItemUpdate(
            id: widget.initialItem!.id,
            title: resolved.title,
            url: url,
            description: description,
            collectionId: _collectionId,
            isFavorite: _favorite,
            tagNames: _tagNames,
          ),
        );
      } else {
        saved = await controller.create(
          NewItem(
            type: _type,
            title: resolved.title,
            url: url,
            description: description,
            collectionId: _collectionId,
            isFavorite: _favorite,
            tagNames: _tagNames,
          ),
        );
      }
    } on ValidationException catch (error) {
      _showError(error);
      return;
    } catch (error) {
      if (mounted) AppFeedback.show(context, messageForError(error));
      return;
    }
    // A null result means a submit was already running (double tap): the
    // first submit owns the navigation and the feedback message.
    if (!mounted || saved == null) return;
    if (_isShareIn) {
      await _closeShareIn(savedMessage: SaveStrings.saveSavedMessage);
      return;
    }
    _refresh(() => _saved = true);
    Navigator.of(context).pop();
    AppFeedback.showOn(
      messenger,
      context,
      _isEdit
          ? SaveStrings.saveChangesSavedMessage
          : SaveStrings.saveSavedMessage,
    );
  }

  Future<void> _confirmDiscard() async {
    final bool discard = await ConfirmDialog.show(
      context,
      title: SaveStrings.saveDiscardTitle,
      message: SaveStrings.saveDiscardBody,
      confirmLabel: SaveStrings.saveDiscardConfirm,
    );
    if (discard && mounted) {
      _refresh(() => _saved = true);
      Navigator.of(context).pop();
    }
  }
}
