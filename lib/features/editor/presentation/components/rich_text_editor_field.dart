import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' as fq;

/// A self-contained rich text editor widget using Flutter Quill.
/// Designed for smooth scrolling inside parent forms and precise cursor
/// control on mobile devices, with an optional full-screen focus mode.
class RichTextEditorField extends StatefulWidget {
  /// The initial JSON string representing the Quill delta document.
  final String initialValue;

  /// Callback triggered whenever the text content changes.
  final Function(String) onChanged;

  /// Minimum height of the inline editor area.
  final double height;

  /// Placeholder text shown when the editor is empty.
  final String placeholder;

  /// Optional title shown in the full-screen editor modal.
  final String? modalTitle;

  const RichTextEditorField({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.height = 150,
    this.placeholder = 'Describe...',
    this.modalTitle,
  });

  @override
  State<RichTextEditorField> createState() => _RichTextEditorFieldState();
}

class _RichTextEditorFieldState extends State<RichTextEditorField> {
  late fq.QuillController _quillController;
  final ScrollController _inlineScrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;
  bool _isExpandedModalOpen = false;
  String _lastEmittedJson = '';

  @override
  void initState() {
    super.initState();
    _initializeController();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted && _isFocused != _focusNode.hasFocus) {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    }
  }

  void _initializeController() {
    try {
      if (widget.initialValue.isEmpty) {
        _quillController = fq.QuillController.basic();
      } else if (widget.initialValue.startsWith('[') ||
          widget.initialValue.startsWith('{')) {
        _quillController = fq.QuillController(
          document: fq.Document.fromJson(jsonDecode(widget.initialValue)),
          selection: const TextSelection.collapsed(offset: 0),
        );
      } else {
        _quillController = fq.QuillController.basic();
        _quillController.document.insert(0, widget.initialValue);
      }
    } catch (e) {
      _quillController = fq.QuillController.basic();
      if (widget.initialValue.isNotEmpty) {
        _quillController.document.insert(0, widget.initialValue);
      }
    }

    _lastEmittedJson = jsonEncode(_quillController.document.toDelta().toJson());
    _quillController.addListener(_onContentChanged);
  }

  void _onContentChanged() {
    final jsonString = jsonEncode(_quillController.document.toDelta().toJson());
    // QuillController notifies on cursor/selection changes too; only propagate
    // actual document changes so parent forms/previews don't rebuild on cursor moves.
    if (jsonString == _lastEmittedJson) return;
    _lastEmittedJson = jsonString;
    widget.onChanged(jsonString);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _quillController.removeListener(_onContentChanged);
    _quillController.dispose();
    _inlineScrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _openExpandedEditor() async {
    _focusNode.unfocus();
    setState(() => _isExpandedModalOpen = true);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _ExpandedQuillEditorSheet(
          controller: _quillController,
          placeholder: widget.placeholder,
          title: widget.modalTitle ?? 'Edit Text',
        );
      },
    );

    if (mounted) {
      setState(() => _isExpandedModalOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = _isFocused
        ? theme.colorScheme.primary
        : (isDark ? Colors.grey.shade700 : Colors.grey.shade300);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        border: Border.all(
          color: borderColor,
          width: _isFocused ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(10),
        color: isDark ? const Color(0xFF23262E) : Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
            child: _QuillFormattingToolbar(controller: _quillController),
          ),
          Divider(
            height: 1,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
          // Unmount the inline QuillEditor while the expanded modal is open so
          // only one QuillEditor is attached to _quillController at a time.
          if (_isExpandedModalOpen)
            SizedBox(height: widget.height)
          else
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => _focusNode.requestFocus(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: widget.height),
                child: fq.QuillEditor(
                  controller: _quillController,
                  scrollController: _inlineScrollController,
                  focusNode: _focusNode,
                  config: fq.QuillEditorConfig(
                    placeholder: widget.placeholder,
                    scrollable: false,
                    expands: false,
                    minHeight: widget.height,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    scrollBottomInset: 48,
                    floatingCursorDisabled: false,
                    enableInteractiveSelection: true,
                    enableSelectionToolbar: true,
                  ),
                ),
              ),
            ),
          Divider(
            height: 1,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
          _CursorControlBar(
            controller: _quillController,
            focusNode: _focusNode,
            isFocused: _isFocused,
            isExpandedModal: false,
            onExpandPressed: _openExpandedEditor,
          ),
        ],
      ),
    );
  }
}

class _ExpandedQuillEditorSheet extends StatefulWidget {
  final fq.QuillController controller;
  final String placeholder;
  final String title;

  const _ExpandedQuillEditorSheet({
    required this.controller,
    required this.placeholder,
    required this.title,
  });

  @override
  State<_ExpandedQuillEditorSheet> createState() =>
      _ExpandedQuillEditorSheetState();
}

class _ExpandedQuillEditorSheetState extends State<_ExpandedQuillEditorSheet> {
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2128) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
              child: Row(
                children: [
                  Icon(
                    Icons.edit_note_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Done'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            _QuillFormattingToolbar(controller: widget.controller),
            const Divider(height: 1),
            Expanded(
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                child: fq.QuillEditor(
                  controller: widget.controller,
                  scrollController: _scrollController,
                  focusNode: _focusNode,
                  config: fq.QuillEditorConfig(
                    placeholder: widget.placeholder,
                    autoFocus: true,
                    expands: true,
                    scrollable: true,
                    padding: const EdgeInsets.all(16),
                    scrollBottomInset: 36,
                    floatingCursorDisabled: false,
                    enableInteractiveSelection: true,
                    enableSelectionToolbar: true,
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            _CursorControlBar(
              controller: widget.controller,
              focusNode: _focusNode,
              isFocused: true,
              isExpandedModal: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuillFormattingToolbar extends StatelessWidget {
  final fq.QuillController controller;

  const _QuillFormattingToolbar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return fq.QuillSimpleToolbar(
      controller: controller,
      config: fq.QuillSimpleToolbarConfig(
        showInlineCode: false,
        showCodeBlock: false,
        showSubscript: false,
        showSuperscript: false,
        showClearFormat: false,
        showSearchButton: false,
        showFontFamily: false,
        showFontSize: false,
        showHeaderStyle: false,
        showBoldButton: true,
        showItalicButton: true,
        showUnderLineButton: true,
        showStrikeThrough: false,
        showColorButton: true,
        showBackgroundColorButton: false,
        showAlignmentButtons: true,
        showLeftAlignment: true,
        showCenterAlignment: true,
        showRightAlignment: true,
        showJustifyAlignment: true,
        showListNumbers: true,
        showListBullets: true,
        showListCheck: false,
        showQuote: false,
        showIndent: false,
        showLink: false,
        showUndo: true,
        showRedo: true,
        multiRowsDisplay: false,
        buttonOptions: fq.QuillSimpleToolbarButtonOptions(
          base: fq.QuillToolbarBaseButtonOptions(
            iconTheme: fq.QuillIconTheme(
              iconButtonSelectedData: fq.IconButtonData(
                color: theme.colorScheme.primary,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                    theme.colorScheme.primary.withValues(alpha: 0.14),
                  ),
                ),
              ),
              iconButtonUnselectedData: fq.IconButtonData(
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                    Colors.transparent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CursorControlBar extends StatelessWidget {
  final fq.QuillController controller;
  final FocusNode focusNode;
  final bool isFocused;
  final bool isExpandedModal;
  final VoidCallback? onExpandPressed;

  const _CursorControlBar({
    required this.controller,
    required this.focusNode,
    required this.isFocused,
    required this.isExpandedModal,
    this.onExpandPressed,
  });

  void _moveCursorBy(int delta) {
    focusNode.requestFocus();
    final maxOffset = (controller.document.length - 1).clamp(0, 1 << 30);
    final current = controller.selection.extentOffset;
    final next = (current + delta).clamp(0, maxOffset);
    controller.updateSelection(
      TextSelection.collapsed(offset: next),
      fq.ChangeSource.local,
    );
  }

  void _moveCursorToLineEdge({required bool toEnd}) {
    focusNode.requestFocus();
    final plainText = controller.document.toPlainText();
    final maxOffset = (plainText.length - 1).clamp(0, 1 << 30);
    final current = controller.selection.extentOffset.clamp(0, maxOffset);

    int target;
    if (!toEnd) {
      if (current == 0) {
        target = 0;
      } else {
        final prevNewline = plainText.lastIndexOf('\n', current - 1);
        target = prevNewline == -1 ? 0 : prevNewline + 1;
      }
    } else {
      final nextNewline = plainText.indexOf('\n', current);
      target = nextNewline == -1 ? maxOffset : nextNewline;
    }

    controller.updateSelection(
      TextSelection.collapsed(offset: target.clamp(0, maxOffset)),
      fq.ChangeSource.local,
    );
  }

  void _selectAll() {
    focusNode.requestFocus();
    final maxOffset = (controller.document.length - 1).clamp(0, 1 << 30);
    controller.updateSelection(
      TextSelection(baseOffset: 0, extentOffset: maxOffset),
      fq.ChangeSource.local,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252830) : const Color(0xFFF3F5F9),
        borderRadius: isExpandedModal
            ? null
            : const BorderRadius.vertical(bottom: Radius.circular(9)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CursorActionButton(
                        icon: Icons.first_page_rounded,
                        tooltip: 'Start of line',
                        onPressed: () => _moveCursorToLineEdge(toEnd: false),
                      ),
                      _CursorActionButton(
                        icon: Icons.chevron_left_rounded,
                        tooltip: 'Move cursor left',
                        onPressed: () => _moveCursorBy(-1),
                      ),
                      _CursorActionButton(
                        icon: Icons.chevron_right_rounded,
                        tooltip: 'Move cursor right',
                        onPressed: () => _moveCursorBy(1),
                      ),
                      _CursorActionButton(
                        icon: Icons.last_page_rounded,
                        tooltip: 'End of line',
                        onPressed: () => _moveCursorToLineEdge(toEnd: true),
                      ),
                      _CursorActionButton(
                        icon: Icons.select_all_rounded,
                        tooltip: 'Select all',
                        onPressed: _selectAll,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isExpandedModal && onExpandPressed != null)
                        TextButton.icon(
                          onPressed: onExpandPressed,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(Icons.open_in_full_rounded, size: 14),
                          label: const Text('Expand',
                              style: TextStyle(fontSize: 12)),
                        ),
                      if (isFocused || isExpandedModal) ...[
                        const SizedBox(width: 2),
                        _CursorActionButton(
                          icon: Icons.keyboard_hide_outlined,
                          tooltip: 'Hide keyboard',
                          onPressed: () => focusNode.unfocus(),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CursorActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _CursorActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      icon: Icon(icon, size: 17),
      tooltip: tooltip,
      onPressed: onPressed,
      color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(4),
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
    );
  }
}
