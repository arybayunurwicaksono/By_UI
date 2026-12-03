import 'package:flutter/material.dart';

/// Programmatic controller for [ByNodeGraph] camera and node state.
class ByNodeGraphController extends ChangeNotifier {
  /// Underlying transformation controller used by [InteractiveViewer].
  final TransformationController transformationController =
      TransformationController();

  void Function(String id)? _focusCallback;
  VoidCallback? _resetZoomCallback;
  void Function(double factor)? _zoomInCallback;
  void Function(double factor)? _zoomOutCallback;
  void Function(EdgeInsets padding)? _fitToScreenCallback;
  VoidCallback? _expandAllCallback;
  VoidCallback? _collapseAllCallback;
  VoidCallback? _dismissTooltipCallback;

  /// Attaches internal state callbacks from [ByNodeGraph].
  void attach({
    required void Function(String id) onFocusNode,
    required VoidCallback onResetZoom,
    void Function(double factor)? onZoomIn,
    void Function(double factor)? onZoomOut,
    void Function(EdgeInsets padding)? onFitToScreen,
    required VoidCallback onExpandAll,
    required VoidCallback onCollapseAll,
    required VoidCallback onDismissTooltip,
  }) {
    _focusCallback = onFocusNode;
    _resetZoomCallback = onResetZoom;
    _zoomInCallback = onZoomIn;
    _zoomOutCallback = onZoomOut;
    _fitToScreenCallback = onFitToScreen;
    _expandAllCallback = onExpandAll;
    _collapseAllCallback = onCollapseAll;
    _dismissTooltipCallback = onDismissTooltip;
  }

  /// Detaches internal state callbacks when [ByNodeGraph] unmounts.
  void detach() {
    _focusCallback = null;
    _resetZoomCallback = null;
    _zoomInCallback = null;
    _zoomOutCallback = null;
    _fitToScreenCallback = null;
    _expandAllCallback = null;
    _collapseAllCallback = null;
    _dismissTooltipCallback = null;
  }

  /// Centers the viewport on the visible node with [id].
  void focusOnNode(String id) => _focusCallback?.call(id);

  /// Resets the viewport zoom and pan back to the origin.
  void resetZoom() => _resetZoomCallback?.call();

  /// Smoothly zooms in around the viewport center by [factor].
  void zoomIn({double factor = 1.25}) => _zoomInCallback?.call(factor);

  /// Smoothly zooms out around the viewport center by [factor].
  void zoomOut({double factor = 1.25}) => _zoomOutCallback?.call(factor);

  /// Fits all currently visible nodes inside the viewport with [padding].
  void fitToScreen({EdgeInsets padding = const EdgeInsets.all(28)}) =>
      _fitToScreenCallback?.call(padding);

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
