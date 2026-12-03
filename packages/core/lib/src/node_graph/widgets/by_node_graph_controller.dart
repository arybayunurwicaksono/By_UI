import 'package:flutter/material.dart';

/// Programmatic controller for [ByNodeGraph] camera and node state.
class ByNodeGraphController extends ChangeNotifier {
  /// Underlying transformation controller used by [InteractiveViewer].
  final TransformationController transformationController =
      TransformationController();

  void Function(String id)? _focusCallback;
  VoidCallback? _resetZoomCallback;
  VoidCallback? _expandAllCallback;
  VoidCallback? _collapseAllCallback;
  VoidCallback? _dismissTooltipCallback;

  /// Attaches internal state callbacks from [ByNodeGraph].
  void attach({
    required void Function(String id) onFocusNode,
    required VoidCallback onResetZoom,
    required VoidCallback onExpandAll,
    required VoidCallback onCollapseAll,
    required VoidCallback onDismissTooltip,
  }) {
    _focusCallback = onFocusNode;
    _resetZoomCallback = onResetZoom;
    _expandAllCallback = onExpandAll;
    _collapseAllCallback = onCollapseAll;
    _dismissTooltipCallback = onDismissTooltip;
  }

  /// Detaches internal state callbacks when [ByNodeGraph] unmounts.
  void detach() {
    _focusCallback = null;
    _resetZoomCallback = null;
    _expandAllCallback = null;
    _collapseAllCallback = null;
    _dismissTooltipCallback = null;
  }

  /// Centers the viewport on the visible node with [id].
  void focusOnNode(String id) => _focusCallback?.call(id);

  /// Resets the viewport zoom and pan back to the origin.
  void resetZoom() => _resetZoomCallback?.call();

  /// Expands all nodes in the graph.
  void expandAll() => _expandAllCallback?.call();

  /// Collapses all nodes in the graph.
  void collapseAll() => _collapseAllCallback?.call();

  /// Dismisses any currently visible node-tap tooltip.
  void dismissTooltip() => _dismissTooltipCallback?.call();

  @override
  void dispose() {
    detach();
    transformationController.dispose();
    super.dispose();
  }
}
