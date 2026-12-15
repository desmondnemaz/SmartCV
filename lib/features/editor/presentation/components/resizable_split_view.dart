import 'package:flutter/material.dart';

/// A two-pane horizontal split view with a draggable vertical divider.
/// Uses a lightweight drag-guide overlay while dragging so heavy children
/// (such as live PDF previews) do not re-layout on every pointer frame.
class ResizableSplitView extends StatefulWidget {
  final Widget left;
  final Widget right;
  final double initialRatio;
  final double minLeftWidth;
  final double minRightWidth;

  const ResizableSplitView({
    super.key,
    required this.left,
    required this.right,
    this.initialRatio = 0.40,
    this.minLeftWidth = 300,
    this.minRightWidth = 340,
  });

  @override
  State<ResizableSplitView> createState() => _ResizableSplitViewState();
}

class _ResizableSplitViewState extends State<ResizableSplitView> {
  late double _ratio;
  double? _dragRatio;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _ratio = widget.initialRatio;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const dividerHitWidth = 10.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final usableWidth = (totalWidth - dividerHitWidth).clamp(1.0, totalWidth);
        final minRatio = (widget.minLeftWidth / usableWidth).clamp(0.15, 0.75);
        final maxRatio =
            ((usableWidth - widget.minRightWidth) / usableWidth).clamp(minRatio, 0.85);

        final committedRatio = _ratio.clamp(minRatio, maxRatio);
        final leftWidth = usableWidth * committedRatio;
        final rightWidth = usableWidth - leftWidth;

        final isDragging = _dragRatio != null;
        final isActive = _isHovering || isDragging;
        final lineColor = isActive
            ? theme.colorScheme.primary
            : (isDark ? Colors.grey.shade800 : const Color(0xFFDDE3EC));

        final dragLeftWidth = isDragging
            ? usableWidth * _dragRatio!.clamp(minRatio, maxRatio)
            : leftWidth;

        return Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: leftWidth,
                  child: RepaintBoundary(child: widget.left),
                ),
                MouseRegion(
                  cursor: SystemMouseCursors.resizeColumn,
                  onEnter: (_) => setState(() => _isHovering = true),
                  onExit: (_) => setState(() => _isHovering = false),
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragStart: (_) {
                      setState(() => _dragRatio = committedRatio);
                    },
                    onHorizontalDragUpdate: (details) {
                      setState(() {
                        final current = _dragRatio ?? committedRatio;
                        _dragRatio = (current + details.delta.dx / usableWidth)
                            .clamp(minRatio, maxRatio);
                      });
                    },
                    onHorizontalDragEnd: (_) {
                      setState(() {
                        if (_dragRatio != null) {
                          _ratio = _dragRatio!.clamp(minRatio, maxRatio);
                          _dragRatio = null;
                        }
                      });
                    },
                    onHorizontalDragCancel: () {
                      setState(() => _dragRatio = null);
                    },
                    onDoubleTap: () {
                      setState(() {
                        _ratio = widget.initialRatio;
                        _dragRatio = null;
                      });
                    },
                    child: SizedBox(
                      width: dividerHitWidth,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: isActive ? 2 : 1,
                            color: lineColor,
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            width: 4,
                            height: isActive ? 40 : 28,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? theme.colorScheme.primary
                                  : (isDark
                                      ? Colors.grey.shade600
                                      : Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: rightWidth,
                  child: RepaintBoundary(child: widget.right),
                ),
              ],
            ),
            if (isDragging)
              Positioned(
                left: dragLeftWidth,
                top: 0,
                bottom: 0,
                width: dividerHitWidth,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 3,
                      color: theme.colorScheme.primary.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
