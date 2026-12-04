// ignore: deprecated_member_use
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
  VoidCallback? _clearFocusCallback;
  VoidCallback? _toggleLegendCallback;
  void Function(bool expanded)? _setLegendExpandedCallback;

  String? _focusedNodeId;
  Set<String> _focusedPathNodeIds = const {};
  bool _isLegendExpanded = true;

  /// Currently focused node ID, or `null` if no node is focused.
  String? get focusedNodeId => _focusedNodeId;

  /// Ordered/set IDs of all nodes along the correlation path from root to [focusedNodeId].
  Set<String> get focusedPathNodeIds => _focusedPathNodeIds;

  /// Whether the legend overlay is currently expanded.
  bool get isLegendExpanded => _isLegendExpanded;

  /// Whether [id] is the currently focused node.
  bool isNodeFocused(String id) => _focusedNodeId == id;

  /// Whether [id] lies on the correlation path from root to [focusedNodeId].
  bool isNodeInFocusedPath(String id) => _focusedPathNodeIds.contains(id);

  /// Updates the tracked focus state from [ByNodeGraph] and notifies listeners.
  void updateFocusState({
    required String? focusedNodeId,
    required Set<String> focusedPathNodeIds,
  }) {
    if (_focusedNodeId == focusedNodeId &&
        _focusedPathNodeIds.length == focusedPathNodeIds.length &&
        _focusedPathNodeIds.containsAll(focusedPathNodeIds)) {
      return;
    }
    _focusedNodeId = focusedNodeId;
    _focusedPathNodeIds = Set<String>.unmodifiable(focusedPathNodeIds);
    notifyListeners();
  }

  /// Updates the tracked legend expanded state from [ByNodeGraph].
  void updateLegendState(bool isExpanded) {
    if (_isLegendExpanded == isExpanded) return;
    _isLegendExpanded = isExpanded;
    notifyListeners();
  }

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
    VoidCallback? onClearFocus,
    VoidCallback? onToggleLegend,
    void Function(bool expanded)? onSetLegendExpanded,
  }) {
    _focusCallback = onFocusNode;
    _resetZoomCallback = onResetZoom;
    _zoomInCallback = onZoomIn;
    _zoomOutCallback = onZoomOut;
    _fitToScreenCallback = onFitToScreen;
    _expandAllCallback = onExpandAll;
    _collapseAllCallback = onCollapseAll;
    _dismissTooltipCallback = onDismissTooltip;
    _clearFocusCallback = onClearFocus;
    _toggleLegendCallback = onToggleLegend;
    _setLegendExpandedCallback = onSetLegendExpanded;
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
    _clearFocusCallback = null;
    _toggleLegendCallback = null;
    _setLegendExpandedCallback = null;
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

  /// Clears the currently focused node and correlation path highlight.
  void clearFocus() => _clearFocusCallback?.call();

  /// Toggles the legend overlay between expanded and collapsed states.
  void toggleLegend() => _toggleLegendCallback?.call();

  /// Explicitly expands or collapses the legend overlay.
  void setLegendExpanded(bool expanded) =>
      _setLegendExpandedCallback?.call(expanded);

  @override
  void dispose() {
    detach();
    transformationController.dispose();
    super.dispose();
  }
}
