part of 'save_form.dart';

/// Share-in helpers for S06: prefill, replacement of an untouched form,
/// edited tracking and close behaviour (finishShare vs return to screen).
extension _SaveFormShareIn on _SaveFormState {
  bool get _isShareIn => widget.shareIn != null;

  void _initShareIn() {
    final ParsedSharedText content = widget.shareIn!.content;
    _segment = content.type == ItemType.note
        ? 1
        : content.type == ItemType.custom
        ? 2
        : 0;
    _type = content.type;
    _typeTouched = true;
    _collectionId = null;
    _favorite = false;
    _tagNames = <String>[];
    _urlController = TextEditingController(text: content.url ?? '');
    _titleController = TextEditingController(text: content.title);
    _descController = TextEditingController(text: content.description);
  }

  void _reportEdited() {
    final ShareInSession? session = widget.shareIn;
    if (session == null || !mounted) return;
    ref
        .read(shareInSessionProvider.notifier)
        .markEdited(session.id, _dirty);
  }

  /// Replaces the form content when a second share intent arrives while this
  /// share-in form is still untouched.
  void _applySharedContent(ParsedSharedText content) {
    if (!mounted) return;
    _urlController.removeListener(_onFieldChanged);
    _titleController.removeListener(_onFieldChanged);
    _descController.removeListener(_onFieldChanged);
    _refresh(() {
      _segment = content.type == ItemType.note
          ? 1
          : content.type == ItemType.custom
          ? 2
          : 0;
      _type = content.type;
      _typeTouched = true;
      _collectionId = null;
      _favorite = false;
      _tagNames = <String>[];
      _urlError = null;
      _titleError = null;
      _descError = null;
      _saved = false;
      _urlController.text = content.url ?? '';
      _titleController.text = content.title;
      _descController.text = content.description;
    });
    _urlController.addListener(_onFieldChanged);
    _titleController.addListener(_onFieldChanged);
    _descController.addListener(_onFieldChanged);
    _initial = _snapshot();
    _reportEdited();
  }

  Future<void> _handleShareInBack() async {
    if (_dirty) {
      final bool discard = await ConfirmDialog.show(
        context,
        title: SaveStrings.saveDiscardTitle,
        message: SaveStrings.saveDiscardBody,
        confirmLabel: SaveStrings.saveDiscardConfirm,
      );
      if (discard && mounted) await _closeShareIn();
      return;
    }
    await _closeShareIn();
  }

  /// Pops the share-in S06 route. A background share moves the task back to
  /// the source app (finishShare); a foreground share returns to the screen
  /// under S06 and shows [savedMessage] when provided.
  Future<void> _closeShareIn({String? savedMessage}) async {
    final ShareInSession? session = widget.shareIn;
    if (session == null || !mounted) return;
    final NavigatorState navigator = Navigator.of(context);
    final ShareInGateway gateway = ref.read(shareInGatewayProvider);
    final ShareInSessionController sessionController = ref.read(
      shareInSessionProvider.notifier,
    );
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    _refresh(() => _saved = true);
    navigator.pop();
    sessionController.close(session.id);
    if (session.finishOnClose) {
      try {
        await gateway.finishShare();
      } catch (_) {
        // Returning to the source app is best effort; the save already worked.
      }
    } else if (savedMessage != null) {
      AppFeedback.showOn(messenger, context, savedMessage);
    }
  }
}
