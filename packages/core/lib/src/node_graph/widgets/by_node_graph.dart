import 'dart:math' as math;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../engine/by_layout_engine.dart';
import '../models/by_edge.dart';
import '../models/by_expand_icon_config.dart';
import '../models/by_graph_config.dart';
import '../models/by_graph_controls_config.dart';
import '../models/by_graph_legend_config.dart';
import '../models/by_node.dart';
import '../models/by_node_tooltip_config.dart';
import '../painters/by_edge_painter.dart';
import '../painters/by_grid_painter.dart';
import 'by_expand_pulse_button.dart';
import 'by_node_graph_controller.dart';

/// Builder signature for rendering a node card inside [ByNodeGraph].
typedef ByNodeBuilder<T> = Widget Function(
    BuildContext context, ByNode<T> node);

/// Builder signature for rendering a custom tooltip when a node is tapped.
typedef ByNodeTooltipBuilder<T> = Widget Function(
  BuildContext context,
  ByNode<T> node,
);

/// An interactive, collision-free horizontal expandable node graph with
/// infinite 2D pan/zoom, infinite grid background, one-shot radar pulse
/// expand buttons, and optional toggleable node-tap tooltips.
class ByNodeGraph<T> extends StatefulWidget {
  /// Root node of the hierarchy.
  final ByNode<T> rootNode;

  /// Edges connecting nodes (hierarchy Bezier and lateral dashed edges).
  final List<ByEdge> edges;

  /// Builder for rendering each visible node.
  final ByNodeBuilder<T> nodeBuilder;

  /// Layout, grid, and viewport configuration.
  final ByGraphConfig config;

  /// Configuration for the top-right expand/collapse button and radar pulse.
  final ByExpandIconConfig expandIconConfig;

  /// Whether to display the infinite grid background. Defaults to `true`.
  final bool showGrid;

  /// Whether to display the floating canvas zoom/fit action buttons. Defaults to `true`.
  final bool showControls;

  /// Alignment of the floating canvas controls within the viewport.
  ///
  /// Defaults to [Alignment.bottomLeft].
  final AlignmentGeometry controlsAlignment;

  /// Padding from the viewport edges for the floating canvas controls.
  final EdgeInsets controlsPadding;

  /// Comprehensive configuration for the floating canvas zoom/fit controls.
  ///
  /// When provided, overrides [showControls], [controlsAlignment], and
  /// [controlsPadding].
  final ByGraphControlsConfig? controlsConfig;

  /// Configuration for the collapsible legend overlay (defaults to top-left).
  final ByGraphLegendConfig? legendConfig;

  /// Shorthand list of legend items when [legendConfig] is not provided.
  final List<ByGraphLegendItem>? legendItems;

  /// Whether the camera automatically pans/zooms to frame a node and its
  /// children after expanding. Defaults to `false`.
  final bool autoFocusOnExpand;

  /// Whether the graph automatically fits all visible nodes inside the
  /// viewport on initial mount. Defaults to `false`.
  final bool initialFitToScreen;

  /// Optional programmatic controller for camera focus, zoom reset, and expand/collapse.
  final ByNodeGraphController? controller;

  /// Optional async callback to lazy-load children when a node is expanded.
  final Future<List<ByNode<T>>> Function(ByNode<T> node)? onExpandRequest;

  /// Optional async hook invoked before expanding a collapsed node.
  ///
  /// While awaiting the returned [Future], the node's expand button enters
  /// its rotating dynamic border loading state. Return `true` to proceed with
  /// expanding, or `false` to cancel.
  final Future<bool> Function(ByNode<T> node)? onBeforeExpand;

  /// Optional callback fired whenever a node is tapped.
  final ValueChanged<ByNode<T>>? onNodeTap;

  /// Optional callback fired whenever a node is double-tapped.
  final ValueChanged<ByNode<T>>? onNodeDoubleTap;

  /// Optional callback fired whenever a node is long-pressed.
  final ValueChanged<ByNode<T>>? onNodeLongPress;

  /// Toggles whether tapping a node displays a custom tooltip anchored to it.
  ///
  /// Defaults to `false`. When `true`, [nodeTooltipBuilder] is used to render
  /// the tooltip content.
  final bool enableNodeTooltip;

  /// Custom layout builder for the tooltip shown when a node is tapped
  /// while [enableNodeTooltip] is `true`.
  final ByNodeTooltipBuilder<T>? nodeTooltipBuilder;

  /// Visual and behavior configuration for the node-tap tooltip.
  final ByNodeTooltipConfig tooltipConfig;

  /// Optional callback fired when the active tooltip node changes or closes.
  final ValueChanged<ByNode<T>?>? onNodeTooltipChanged;

  /// Enables node focus mode when a node is tapped, highlighting the correlation
  /// path from [rootNode] to the tapped node and optionally centering the camera.
  ///
  /// Defaults to `false`.
  final bool enableNodeFocus;

  /// Whether tapping a node while [enableNodeFocus] is `true` smoothly centers
  /// the viewport on that node. Defaults to `true`.
  final bool autoCenterOnFocus;

  /// Whether tapping empty canvas area clears the active node focus.
  ///
  /// Defaults to `true`.
  final bool clearFocusOnTapOutside;

  /// Highlight color for hierarchy edges along the correlation path from
  /// [rootNode] to the focused node.
  final Color? focusedEdgeColor;

  /// Stroke width for highlighted hierarchy edges when focused. Defaults to `2.6`.
  final double focusedEdgeWidth;

  /// Optional callback fired when the focused node changes or is cleared (`null`).
  final ValueChanged<ByNode<T>?>? onNodeFocusChanged;

  /// Optional override color for hierarchy edges.
  final Color? hierarchyEdgeColor;

  /// Optional override color for lateral dashed edges.
  final Color? lateralEdgeColor;

  /// Optional override background color for edge label pills.
  final Color? edgeLabelBackgroundColor;

  /// Optional override text color for edge label pills.
  final Color? edgeLabelTextColor;

  /// Optional override border color for edge label pills.
  final Color? edgeLabelBorderColor;

  /// Creates a [ByNodeGraph].
  const ByNodeGraph({
    super.key,
    required this.rootNode,
    this.edges = const [],
    required this.nodeBuilder,
    this.config = const ByGraphConfig(),
    this.expandIconConfig = const ByExpandIconConfig(),
    this.showGrid = true,
    this.showControls = true,
    this.controlsAlignment = Alignment.bottomLeft,
    this.controlsPadding = const EdgeInsets.all(12),
    this.controlsConfig,
    this.legendConfig,
    this.legendItems,
    this.autoFocusOnExpand = false,
    this.initialFitToScreen = false,
    this.controller,
    this.onExpandRequest,
    this.onBeforeExpand,
    this.onNodeTap,
    this.onNodeDoubleTap,
    this.onNodeLongPress,
    this.enableNodeTooltip = false,
    this.nodeTooltipBuilder,
    this.tooltipConfig = const ByNodeTooltipConfig(),
    this.onNodeTooltipChanged,
    this.enableNodeFocus = false,
    this.autoCenterOnFocus = true,
    this.clearFocusOnTapOutside = true,
    this.focusedEdgeColor,
    this.focusedEdgeWidth = 2.6,
    this.onNodeFocusChanged,
    this.hierarchyEdgeColor,
    this.lateralEdgeColor,
    this.edgeLabelBackgroundColor,
    this.edgeLabelTextColor,
    this.edgeLabelBorderColor,
  });

  @override
  State<ByNodeGraph<T>> createState() => _ByNodeGraphState<T>();
}

class _ByNodeGraphState<T> extends State<ByNodeGraph<T>>
    with TickerProviderStateMixin {
  late final AnimationController _edgeAnimController;
  late final AnimationController _cameraAnimController;
  Animation<Matrix4>? _cameraAnim;
  ByNodeGraphController? _internalController;
  final Map<String, LayerLink> _nodeLinks = {};
  final Set<String> _loadingNodeIds = {};
  final Object _tooltipGroupId = Object();

  Map<String, Offset> _previousPositions = {};
  Map<String, Offset> _currentPositions = {};
  List<ByNode<T>> _visibleNodes = [];
  Map<String, List<String>> _partnerLinks = {};
  Size _graphSize = Size.zero;
  String? _activeTooltipNodeId;
  String? _focusedNodeId;
  Set<String> _focusedPathNodeIds = const {};
  Set<String> _focusedEdgeKeys = const {};
  late bool _isLegendExpanded;

  ByNodeGraphController get _effectiveController =>
      widget.controller ?? (_internalController ??= ByNodeGraphController());

  @override
  void initState() {
    super.initState();
    _edgeAnimController = AnimationController(
      vsync: this,
      duration: widget.config.layoutAnimationDuration,
      value: 1.0,
    );
    _cameraAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..addListener(() {
        if (_cameraAnim != null) {
          _effectiveController.transformationController.value =
              _cameraAnim!.value;
        }
      });
    _isLegendExpanded = _effectiveLegendConfig?.initiallyExpanded ?? true;
    _attachController();
    _effectiveController.updateLegendState(_isLegendExpanded);
    _recomputeLayout(animate: false);

    if (widget.initialFitToScreen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _fitToScreen(const EdgeInsets.all(28));
        }
      });
    }
  }

  void _attachController() {
    _effectiveController.attach(
      onFocusNode: _focusOnNode,
      onResetZoom: _resetZoom,
      onZoomIn: (factor) => _zoomBy(factor),
      onZoomOut: (factor) => _zoomBy(1.0 / factor),
      onFitToScreen: _fitToScreen,
      onExpandAll: _expandAll,
      onCollapseAll: _collapseAll,
      onDismissTooltip: _dismissTooltip,
      onClearFocus: _clearFocus,
      onToggleLegend: _toggleLegend,
      onSetLegendExpanded: _setLegendExpanded,
    );
  }

  @override
  void didUpdateWidget(covariant ByNodeGraph<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enableNodeFocus && !widget.enableNodeFocus) {
      _clearFocus();
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach();
      _attachController();
    }
    if (oldWidget.config.layoutAnimationDuration !=
        widget.config.layoutAnimationDuration) {
      _edgeAnimController.duration = widget.config.layoutAnimationDuration;
    }
    if (!widget.enableNodeTooltip && _activeTooltipNodeId != null) {
      _activeTooltipNodeId = null;
    }
    _recomputeLayout(animate: true);
  }

  @override
  void dispose() {
    widget.controller?.detach();
    _internalController?.dispose();
    _edgeAnimController.dispose();
    _cameraAnimController.dispose();
    super.dispose();
  }

  void _recomputeLayout({required bool animate}) {
    _previousPositions = Map<String, Offset>.from(_currentPositions);
    final engine = ByLayoutEngine(widget.config);
    _graphSize = engine.calculateLayout(widget.rootNode);

    final collected = <ByNode<T>>[];
    final partnerLinks = <String, List<String>>{};
    _collectVisibleNodes(widget.rootNode, collected, partnerLinks);
    _visibleNodes = collected;
    _partnerLinks = partnerLinks;

    final nextPositions = <String, Offset>{};
    for (final node in collected) {
      nextPositions[node.id] = node.position;
      _nodeLinks.putIfAbsent(node.id, () => LayerLink());
    }
    _currentPositions = nextPositions;

    if (_activeTooltipNodeId != null &&
        !_currentPositions.containsKey(_activeTooltipNodeId)) {
      _activeTooltipNodeId = null;
      widget.onNodeTooltipChanged?.call(null);
    }

    if (animate && _previousPositions.isNotEmpty) {
      _edgeAnimController.forward(from: 0.0);
    } else {
      _edgeAnimController.value = 1.0;
    }
  }

  void _collectVisibleNodes(
    ByNode<T> node,
    List<ByNode<T>> out,
    Map<String, List<String>> partnerLinks,
  ) {
    out.add(node);
    if (node.showPartners && node.partners.isNotEmpty) {
      partnerLinks[node.id] = [
        for (final partner in node.partners) partner.id,
      ];
      out.addAll(node.partners);
    }
    if (!node.isExpanded) return;
    for (final child in node.children) {
      _collectVisibleNodes(child, out, partnerLinks);
    }
  }

  Future<void> _toggleNodeExpand(ByNode<T> node) async {
    if (node.isLoading || _loadingNodeIds.contains(node.id)) {
      return;
    }

    final bool needsAsyncFetch = !node.isExpanded &&
        (widget.onBeforeExpand != null ||
            (node.children.isEmpty && widget.onExpandRequest != null));

    if (needsAsyncFetch) {
      setState(() => _loadingNodeIds.add(node.id));
      try {
        if (widget.onBeforeExpand != null) {
          final shouldExpand = await widget.onBeforeExpand!(node);
          if (!mounted || !shouldExpand) return;
        }
        if (node.children.isEmpty && widget.onExpandRequest != null) {
          final fetched = await widget.onExpandRequest!(node);
          if (!mounted) return;
          node.children.addAll(fetched);
        }
        node.isExpanded = true;
      } finally {
        if (mounted) {
          setState(() {
            _loadingNodeIds.remove(node.id);
            _recomputeLayout(animate: true);
          });
          if (widget.autoFocusOnExpand && node.isExpanded) {
            _focusOnExpandedBranch(node);
          }
        }
      }
      return;
    }

    setState(() {
      node.isExpanded = !node.isExpanded;
      _recomputeLayout(animate: true);
    });
    if (widget.autoFocusOnExpand && node.isExpanded) {
      _focusOnExpandedBranch(node);
    }
  }

  List<String>? _computeAncestorPath(ByNode<T> current, String targetId) {
    if (current.id == targetId) {
      return [current.id];
    }
    for (final child in current.children) {
      final subPath = _computeAncestorPath(child, targetId);
      if (subPath != null) {
        return [current.id, ...subPath];
      }
    }
    return null;
  }

  void _setFocusedNode(ByNode<T> node) {
    final path = _computeAncestorPath(widget.rootNode, node.id) ?? [node.id];
    final pathNodeIds = path.toSet();
    final edgeKeys = <String>{};
    for (int i = 0; i < path.length - 1; i++) {
      edgeKeys.add('${path[i]}->${path[i + 1]}');
    }

    setState(() {
      _focusedNodeId = node.id;
      _focusedPathNodeIds = pathNodeIds;
      _focusedEdgeKeys = edgeKeys;
    });
    _effectiveController.updateFocusState(
      focusedNodeId: node.id,
      focusedPathNodeIds: pathNodeIds,
    );
    widget.onNodeFocusChanged?.call(node);

    if (widget.autoCenterOnFocus) {
      _focusOnNode(node.id);
    }
  }

  void _clearFocus() {
    if (_focusedNodeId == null && _focusedPathNodeIds.isEmpty) return;
    setState(() {
      _focusedNodeId = null;
      _focusedPathNodeIds = const {};
      _focusedEdgeKeys = const {};
    });
    _effectiveController.updateFocusState(
      focusedNodeId: null,
      focusedPathNodeIds: const {},
    );
    widget.onNodeFocusChanged?.call(null);
  }

  void _toggleLegend() {
    _setLegendExpanded(!_isLegendExpanded);
  }

  void _setLegendExpanded(bool expanded) {
    if (_isLegendExpanded == expanded) return;
    setState(() {
      _isLegendExpanded = expanded;
    });
    _effectiveController.updateLegendState(expanded);
  }

  void _handleNodeTap(ByNode<T> node) {
    widget.onNodeTap?.call(node);

    if (widget.enableNodeFocus) {
      _setFocusedNode(node);
    }

    if (!widget.enableNodeTooltip || widget.nodeTooltipBuilder == null) {
      return;
    }

    setState(() {
      if (_activeTooltipNodeId == node.id) {
        _activeTooltipNodeId = null;
        widget.onNodeTooltipChanged?.call(null);
      } else {
        _activeTooltipNodeId = node.id;
        widget.onNodeTooltipChanged?.call(node);
      }
    });
  }

  void _dismissTooltip() {
    if (_activeTooltipNodeId == null) return;
    setState(() {
      _activeTooltipNodeId = null;
    });
    widget.onNodeTooltipChanged?.call(null);
  }

  void _focusOnNode(String id) {
    final pos = _currentPositions[id];
    if (pos == null || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final viewport = box.size;
    final currentScale =
        _effectiveController.transformationController.value.storage[0];
    final scale = currentScale > 0 ? currentScale : 1.0;
    final centerX = pos.dx + (widget.config.nodeWidth / 2);
    final centerY = pos.dy + (widget.config.nodeHeight / 2);
    final tx = (viewport.width / 2) - (centerX * scale);
    final ty = (viewport.height / 2) - (centerY * scale);

    final target = Matrix4.identity()
      ..setEntry(0, 0, scale)
      ..setEntry(1, 1, scale)
      ..setEntry(0, 3, tx)
      ..setEntry(1, 3, ty);
    _animateMatrixTo(target);
  }

  void _focusOnExpandedBranch(ByNode<T> parent) {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final viewport = box.size;
    final cfg = widget.config;
    final branchNodes = <ByNode<T>>[parent, ...parent.children];

    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (final n in branchNodes) {
      final pos = _currentPositions[n.id] ?? n.position;
      minX = math.min(minX, pos.dx);
      minY = math.min(minY, pos.dy);
      maxX = math.max(maxX, pos.dx + cfg.nodeWidth);
      maxY = math.max(maxY, pos.dy + cfg.nodeHeight);
    }

    const padding = EdgeInsets.all(28);
    final contentWidth = math.max(1.0, maxX - minX);
    final contentHeight = math.max(1.0, maxY - minY);
    final availWidth = math.max(1.0, viewport.width - padding.horizontal);
    final availHeight = math.max(1.0, viewport.height - padding.vertical);

    final currentScale =
        _effectiveController.transformationController.value.storage[0];
    final safeCurrentScale = currentScale > 0 ? currentScale : 1.0;
    final fitBranchScale = math.min(
      availWidth / contentWidth,
      availHeight / contentHeight,
    );
    final targetScale = math.min(safeCurrentScale, fitBranchScale).clamp(
          cfg.minScale,
          cfg.maxScale,
        );

    final contentCenterX = (minX + maxX) / 2;
    final contentCenterY = (minY + maxY) / 2;
    final tx = (viewport.width / 2) - (contentCenterX * targetScale);
    final ty = (viewport.height / 2) - (contentCenterY * targetScale);

    final target = Matrix4.identity()
      ..setEntry(0, 0, targetScale)
      ..setEntry(1, 1, targetScale)
      ..setEntry(0, 3, tx)
      ..setEntry(1, 3, ty);
    _animateMatrixTo(target);
  }

  void _animateMatrixTo(Matrix4 target) {
    final current = Matrix4.copy(
      _effectiveController.transformationController.value,
    );
    _cameraAnim = Matrix4Tween(begin: current, end: target).animate(
      CurvedAnimation(
        parent: _cameraAnimController,
        curve: Curves.easeOutCubic,
      ),
    );
    _cameraAnimController.forward(from: 0.0);
  }

  void _zoomBy(double factor) {
    if (!mounted || factor <= 0) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final viewport = box.size;
    final current = _effectiveController.transformationController.value;
    final currentScale = current.storage[0];
    if (currentScale <= 0) return;

    final targetScale = (currentScale * factor).clamp(
      widget.config.minScale,
      widget.config.maxScale,
    );
    final actualFactor = targetScale / currentScale;
    if ((actualFactor - 1.0).abs() < 0.0001) return;

    final focalX = viewport.width / 2;
    final focalY = viewport.height / 2;
    final scaleMatrix = Matrix4.identity()
      ..setEntry(0, 0, actualFactor)
      ..setEntry(1, 1, actualFactor)
      ..setEntry(0, 3, focalX * (1.0 - actualFactor))
      ..setEntry(1, 3, focalY * (1.0 - actualFactor));
    final target = scaleMatrix.multiplied(current);
    _animateMatrixTo(target);
  }

  void _fitToScreen(EdgeInsets padding) {
    if (!mounted || _visibleNodes.isEmpty) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final viewport = box.size;
    final cfg = widget.config;
    final expandCfg = widget.expandIconConfig;
    final extraRight =
        expandCfg.enabled ? math.max(0.0, expandCfg.offset.dx) : 0.0;
    final extraTop =
        expandCfg.enabled ? math.max(0.0, -expandCfg.offset.dy) : 0.0;

    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (final node in _visibleNodes) {
      final pos = _currentPositions[node.id] ?? node.position;
      minX = math.min(minX, pos.dx);
      minY = math.min(minY, pos.dy - extraTop);
      maxX = math.max(maxX, pos.dx + cfg.nodeWidth + extraRight);
      maxY = math.max(maxY, pos.dy + cfg.nodeHeight);
    }

    final contentWidth = math.max(1.0, maxX - minX);
    final contentHeight = math.max(1.0, maxY - minY);
    final availWidth = math.max(1.0, viewport.width - padding.horizontal);
    final availHeight = math.max(1.0, viewport.height - padding.vertical);

    final scale = math
        .min(
          availWidth / contentWidth,
          availHeight / contentHeight,
        )
        .clamp(cfg.minScale, cfg.maxScale);

    final contentCenterX = (minX + maxX) / 2;
    final contentCenterY = (minY + maxY) / 2;
    final viewportCenterX = padding.left + (availWidth / 2);
    final viewportCenterY = padding.top + (availHeight / 2);

    final tx = viewportCenterX - (contentCenterX * scale);
    final ty = viewportCenterY - (contentCenterY * scale);

    final target = Matrix4.identity()
      ..setEntry(0, 0, scale)
      ..setEntry(1, 1, scale)
      ..setEntry(0, 3, tx)
      ..setEntry(1, 3, ty);
    _animateMatrixTo(target);
  }

  void _resetZoom() {
    _cameraAnimController.stop();
    _effectiveController.transformationController.value = Matrix4.identity();
  }

  void _expandAll() {
    void walk(ByNode<T> node) {
      if (node.hasChildren) node.isExpanded = true;
      for (final child in node.children) {
        walk(child);
      }
    }

    setState(() {
      walk(widget.rootNode);
      _recomputeLayout(animate: true);
    });
  }

  void _collapseAll() {
    void walk(ByNode<T> node) {
      node.isExpanded = false;
      for (final child in node.children) {
        walk(child);
      }
    }

    setState(() {
      walk(widget.rootNode);
      _recomputeLayout(animate: true);
    });
  }

  ByNode<T>? get _activeTooltipNode {
    if (_activeTooltipNodeId == null) return null;
    for (final node in _visibleNodes) {
      if (node.id == _activeTooltipNodeId) return node;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cfg = widget.config;
    final expandCfg = widget.expandIconConfig;

    final canvasBg = cfg.canvasBackgroundColor ??
        (isDark ? const Color(0xFF090E1A) : const Color(0xFFF8FAFC));
    final gridColor = cfg.gridColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.06)
            : const Color(0xFF94A3B8).withValues(alpha: 0.18));

    final hierarchyColor = widget.hierarchyEdgeColor ??
        (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8));
    final lateralColor = widget.lateralEdgeColor ??
        (isDark ? const Color(0xFF818CF8) : const Color(0xFF6366F1));
    final labelBg = widget.edgeLabelBackgroundColor ??
        (isDark ? const Color(0xFF1E293B) : Colors.white);
    final labelText = widget.edgeLabelTextColor ??
        (isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155));
    final labelBorder = widget.edgeLabelBorderColor ??
        (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));

    final activeTooltipNode = _activeTooltipNode;
    final activeTooltipLink =
        activeTooltipNode != null ? _nodeLinks[activeTooltipNode.id] : null;

    return ClipRect(
      child: DecoratedBox(
        decoration: BoxDecoration(color: canvasBg),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Layer 1: Infinite viewport-synced grid
            if (widget.showGrid)
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: ByGridPainter(
                      transformationController:
                          _effectiveController.transformationController,
                      spacing: cfg.gridSpacing,
                      color: gridColor,
                      strokeWidth: cfg.gridStrokeWidth,
                    ),
                  ),
                ),
              ),

            // Layer 2 & 3: Interactive 2D Pan/Zoom Canvas (Edges + Nodes)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: (widget.enableNodeFocus && widget.clearFocusOnTapOutside)
                    ? _clearFocus
                    : null,
                child: InteractiveViewer(
                  transformationController:
                      _effectiveController.transformationController,
                  constrained: false,
                  boundaryMargin: cfg.boundaryMargin,
                  minScale: cfg.minScale,
                  maxScale: cfg.maxScale,
                  child: SizedBox(
                    width: _graphSize.width,
                    height: _graphSize.height,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Layer 2: Edges
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: AnimatedBuilder(
                              animation: _edgeAnimController,
                              builder: (context, _) {
                                return CustomPaint(
                                  painter: ByEdgePainter(
                                    edges: widget.edges,
                                    nodePositions: _currentPositions,
                                    previousPositions: _previousPositions,
                                    animationProgress: Curves.easeOutCubic
                                        .transform(_edgeAnimController.value),
                                    config: cfg,
                                    hierarchyColor: hierarchyColor,
                                    lateralColor: lateralColor,
                                    labelBackgroundColor: labelBg,
                                    labelTextColor: labelText,
                                    labelBorderColor: labelBorder,
                                    focusedEdgeKeys: _focusedEdgeKeys,
                                    focusedEdgeColor: widget.focusedEdgeColor,
                                    focusedEdgeWidth: widget.focusedEdgeWidth,
                                    partnerLinks: _partnerLinks,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        // Layer 3: Nodes + Expand Pulse Buttons
                        for (final node in _visibleNodes)
                          _buildNodePositioned(
                            context: context,
                            node: node,
                            cfg: cfg,
                            expandCfg: expandCfg,
                          ),
                        for (final node in _visibleNodes)
                          if (_shouldShowExpandIcon(node, expandCfg) &&
                              _usesPartnerMidpointPlacement(node, expandCfg))
                            _buildPartnerMidpointExpandPositioned(
                              node: node,
                              cfg: cfg,
                              expandCfg: expandCfg,
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Layer 4: Toggleable Node-Tap Tooltip (anchored via LayerLink)
            if (widget.enableNodeTooltip &&
                widget.nodeTooltipBuilder != null &&
                activeTooltipNode != null &&
                activeTooltipLink != null)
              _buildNodeTooltipOverlay(
                context: context,
                node: activeTooltipNode,
                link: activeTooltipLink,
                isDark: isDark,
              ),

            // Layer 5: Floating Canvas Controls (Zoom In, Zoom Out, Fit All Nodes)
            if (_effectiveControlsConfig.enabled)
              Positioned.fill(
                child: Padding(
                  padding: _effectiveControlsConfig.padding,
                  child: Align(
                    alignment: _effectiveControlsConfig.alignment,
                    child: _buildCanvasControls(
                      isDark: isDark,
                      ctrlCfg: _effectiveControlsConfig,
                    ),
                  ),
                ),
              ),

            // Layer 6: Collapsible Legend Overlay
            if (_hasActiveLegend)
              Positioned.fill(
                child: Padding(
                  padding: _effectiveLegendConfig!.padding,
                  child: Align(
                    alignment: _effectiveLegendConfig!.alignment,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.94, end: 1.0)
                              .animate(animation),
                          alignment: _effectiveLegendConfig!.alignment
                              .resolve(Directionality.of(context)),
                          child: child,
                        ),
                      ),
                      child: _isLegendExpanded
                          ? _buildLegendCard(
                              context: context,
                              isDark: isDark,
                              legendCfg: _effectiveLegendConfig!,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  ByGraphLegendConfig? get _effectiveLegendConfig {
    if (widget.legendConfig != null) return widget.legendConfig;
    if (widget.legendItems != null && widget.legendItems!.isNotEmpty) {
      return ByGraphLegendConfig(items: widget.legendItems!);
    }
    return null;
  }

  bool get _hasActiveLegend {
    final cfg = _effectiveLegendConfig;
    if (cfg == null || !cfg.enabled) return false;
    return cfg.customBuilder != null || cfg.items.isNotEmpty;
  }

  ByGraphControlsConfig get _effectiveControlsConfig =>
      widget.controlsConfig ??
      ByGraphControlsConfig(
        enabled: widget.showControls,
        alignment: widget.controlsAlignment,
        padding: widget.controlsPadding,
      );

  Widget _buildLegendCard({
    required BuildContext context,
    required bool isDark,
    required ByGraphLegendConfig legendCfg,
  }) {
    final bgColor = legendCfg.backgroundColor ??
        (isDark ? const Color(0xFF1E293B) : Colors.white);
    final borderColor = legendCfg.borderColor ??
        (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));
    final defaultTextStyle = legendCfg.textStyle ??
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
          height: 1.25,
        );

    return ConstrainedBox(
      key: const ValueKey('by_node_graph_legend_card'),
      constraints: BoxConstraints(maxWidth: legendCfg.maxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bgColor.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(legendCfg.borderRadius),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: legendCfg.customBuilder != null
              ? DefaultTextStyle(
                  style: defaultTextStyle,
                  child: legendCfg.customBuilder!(context),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < legendCfg.items.length; i++) ...[
                      if (i > 0) SizedBox(height: legendCfg.itemSpacing),
                      _buildLegendItemRow(
                        item: legendCfg.items[i],
                        defaultTextStyle: defaultTextStyle,
                        isDark: isDark,
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildLegendItemRow({
    required ByGraphLegendItem item,
    required TextStyle defaultTextStyle,
    required bool isDark,
  }) {
    if (item.type == ByGraphLegendItemType.custom) {
      return DefaultTextStyle(
        style: defaultTextStyle,
        child: item.child ?? const SizedBox.shrink(),
      );
    }

    final effectiveStyle = item.labelStyle != null
        ? defaultTextStyle.merge(item.labelStyle)
        : defaultTextStyle;
    final Color indicatorColor = item.color ??
        (isDark ? const Color(0xFF94A3B8) : const Color(0xFF334155));

    final Widget indicator;
    switch (item.type) {
      case ByGraphLegendItemType.line:
      case ByGraphLegendItemType.dashedLine:
        indicator = SizedBox(
          width: item.lineWidth,
          height: 14,
          child: CustomPaint(
            painter: _LegendLinePainter(
              color: indicatorColor,
              strokeWidth: item.strokeWidth,
              isDashed: item.type == ByGraphLegendItemType.dashedLine,
              dashWidth: item.dashWidth,
              dashGap: item.dashGap,
            ),
          ),
        );
      case ByGraphLegendItemType.badge:
        final badgeBg = item.backgroundColor ??
            indicatorColor.withValues(alpha: isDark ? 0.22 : 0.14);
        indicator = Container(
          constraints: const BoxConstraints(minWidth: 22),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: item.icon != null
              ? Icon(item.icon, size: 12, color: indicatorColor)
              : Text(
                  item.text ?? '•',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: indicatorColor,
                    height: 1.2,
                  ),
                ),
        );
      case ByGraphLegendItemType.custom:
        indicator = const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        indicator,
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            item.label ?? '',
            style: effectiveStyle,
          ),
        ),
      ],
    );
  }

  Widget _buildCanvasControls({
    required bool isDark,
    required ByGraphControlsConfig ctrlCfg,
  }) {
    final bgColor = ctrlCfg.backgroundColor ??
        (isDark ? const Color(0xFF1E293B) : Colors.white);
    final borderColor = ctrlCfg.borderColor ??
        (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));
    final iconColor = ctrlCfg.iconColor ??
        (isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155));
    final size = ctrlCfg.buttonSize;

    Widget controlButton({
      required IconData icon,
      required String tooltip,
      required VoidCallback onTap,
    }) {
      return Tooltip(
        message: tooltip,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, size: size * 0.53, color: iconColor),
            ),
          ),
        ),
      );
    }

    Widget divider() {
      return ctrlCfg.axis == Axis.vertical
          ? Container(width: size, height: 1, color: borderColor)
          : Container(width: 1, height: size, color: borderColor);
    }

    final buttons = <Widget>[
      controlButton(
        icon: Icons.zoom_in_rounded,
        tooltip: 'Zoom In',
        onTap: () => _zoomBy(1.25),
      ),
      divider(),
      controlButton(
        icon: Icons.zoom_out_rounded,
        tooltip: 'Zoom Out',
        onTap: () => _zoomBy(1.0 / 1.25),
      ),
      divider(),
      controlButton(
        icon: Icons.fit_screen_rounded,
        tooltip: 'Fit All Nodes',
        onTap: () => _fitToScreen(const EdgeInsets.all(28)),
      ),
      if (ctrlCfg.showResetZoomButton) ...[
        divider(),
        controlButton(
          icon: Icons.center_focus_strong_rounded,
          tooltip: 'Reset Zoom',
          onTap: _resetZoom,
        ),
      ],
      if (_hasActiveLegend && ctrlCfg.showLegendToggleButton) ...[
        divider(),
        controlButton(
          icon: Icons.legend_toggle_rounded,
          tooltip: _isLegendExpanded ? 'Collapse Legend' : 'Expand Legend',
          onTap: _toggleLegend,
        ),
      ],
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(ctrlCfg.borderRadius),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          math.max(0.0, ctrlCfg.borderRadius - 1),
        ),
        child: ctrlCfg.axis == Axis.vertical
            ? Column(mainAxisSize: MainAxisSize.min, children: buttons)
            : Row(mainAxisSize: MainAxisSize.min, children: buttons),
      ),
    );
  }

  bool _shouldShowExpandIcon(ByNode<T> node, ByExpandIconConfig expandCfg) {
    return (node.showExpandIcon ?? expandCfg.enabled) &&
        (!expandCfg.hideWhenNoChildren ||
            node.hasChildren ||
            widget.onExpandRequest != null);
  }

  bool _usesPartnerMidpointPlacement(
    ByNode<T> node,
    ByExpandIconConfig expandCfg,
  ) {
    return expandCfg.placement == ByExpandPlacement.partnerMidpoint &&
        node.showPartners &&
        node.partners.isNotEmpty;
  }

  Widget _buildPartnerMidpointExpandPositioned({
    required ByNode<T> node,
    required ByGraphConfig cfg,
    required ByExpandIconConfig expandCfg,
  }) {
    final partnerPos = node.partners.last.position;
    final bool isVertical = cfg.direction == ByGraphDirection.vertical;
    final double centerX = isVertical
        ? (node.position.dx + partnerPos.dx + cfg.nodeWidth) / 2
        : node.position.dx + (cfg.nodeWidth / 2);
    final double centerY = isVertical
        ? node.position.dy + (cfg.nodeHeight / 2)
        : (node.position.dy + partnerPos.dy + cfg.nodeHeight) / 2;
    final isLoading = node.isLoading || _loadingNodeIds.contains(node.id);

    return AnimatedPositioned(
      key: ValueKey('${node.id}_expand_midpoint'),
      duration: cfg.layoutAnimationDuration,
      curve: Curves.easeOutCubic,
      left: centerX - (expandCfg.size / 2),
      top: centerY - (expandCfg.size / 2),
      width: expandCfg.size,
      height: expandCfg.size,
      child: ByExpandPulseButton(
        isExpanded: node.isExpanded,
        isLoading: isLoading,
        config: expandCfg,
        onTap: () => _toggleNodeExpand(node),
      ),
    );
  }

  Widget _buildNodePositioned({
    required BuildContext context,
    required ByNode<T> node,
    required ByGraphConfig cfg,
    required ByExpandIconConfig expandCfg,
  }) {
    final bool shouldShowExpandIcon = _shouldShowExpandIcon(node, expandCfg) &&
        !_usesPartnerMidpointPlacement(node, expandCfg);
    final link = _nodeLinks.putIfAbsent(node.id, () => LayerLink());
    final isLoading = node.isLoading || _loadingNodeIds.contains(node.id);

    final bool isVertical = cfg.direction == ByGraphDirection.vertical;

    // Expand the AnimatedPositioned hit-test box to fully enclose the
    // expand/collapse button so taps on its outer edge are never clipped.
    final double topPad = shouldShowExpandIcon && !isVertical
        ? math.max(0.0, -expandCfg.offset.dy)
        : 0.0;
    final double rightPad = shouldShowExpandIcon
        ? (isVertical
            ? math.max(0.0, (expandCfg.size - cfg.nodeWidth) / 2)
            : math.max(0.0, expandCfg.offset.dx))
        : 0.0;
    final double bottomPad = shouldShowExpandIcon
        ? (isVertical
            ? expandCfg.size / 2
            : math.max(
                0.0, expandCfg.offset.dy + expandCfg.size - cfg.nodeHeight))
        : 0.0;
    final double leftPad = shouldShowExpandIcon
        ? (isVertical
            ? math.max(0.0, (expandCfg.size - cfg.nodeWidth) / 2)
            : math.max(
                0.0, expandCfg.size - expandCfg.offset.dx - cfg.nodeWidth))
        : 0.0;

    return AnimatedPositioned(
      key: ValueKey(node.id),
      duration: cfg.layoutAnimationDuration,
      curve: Curves.easeOutCubic,
      left: node.position.dx - leftPad,
      top: node.position.dy - topPad,
      width: cfg.nodeWidth + leftPad + rightPad,
      height: cfg.nodeHeight + topPad + bottomPad,
      child: RepaintBoundary(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: leftPad,
              top: topPad,
              width: cfg.nodeWidth,
              height: cfg.nodeHeight,
              child: CompositedTransformTarget(
                link: link,
                child: TapRegion(
                  groupId: _tooltipGroupId,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _handleNodeTap(node),
                    onDoubleTap: widget.onNodeDoubleTap != null
                        ? () => widget.onNodeDoubleTap!(node)
                        : null,
                    onLongPress: widget.onNodeLongPress != null
                        ? () => widget.onNodeLongPress!(node)
                        : null,
                    child: widget.nodeBuilder(context, node),
                  ),
                ),
              ),
            ),
            if (shouldShowExpandIcon)
              Positioned(
                left: isVertical
                    ? leftPad + (cfg.nodeWidth - expandCfg.size) / 2
                    : null,
                right: isVertical ? null : rightPad - expandCfg.offset.dx,
                top: isVertical
                    ? topPad + cfg.nodeHeight - (expandCfg.size / 2)
                    : topPad + expandCfg.offset.dy,
                child: ByExpandPulseButton(
                  isExpanded: node.isExpanded,
                  isLoading: isLoading,
                  config: expandCfg,
                  onTap: () => _toggleNodeExpand(node),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNodeTooltipOverlay({
    required BuildContext context,
    required ByNode<T> node,
    required LayerLink link,
    required bool isDark,
  }) {
    final tCfg = widget.tooltipConfig;
    final bgColor = tCfg.backgroundColor ??
        (isDark ? const Color(0xFF0F172A) : Colors.white);
    final border = tCfg.border ??
        Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1.0,
        );

    return Positioned.fill(
      child: Align(
        alignment: Alignment.topLeft,
        child: CompositedTransformFollower(
          link: link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.topCenter,
          followerAnchor: Alignment.bottomCenter,
          offset: tCfg.offset,
          child: TapRegion(
            groupId: _tooltipGroupId,
            enabled: tCfg.dismissOnTapOutside,
            onTapOutside: (_) => _dismissTooltip(),
            child: TweenAnimationBuilder<double>(
              key: ValueKey('tooltip_${node.id}'),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: tCfg.animationDuration,
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: 0.92 + (0.08 * value),
                    alignment: Alignment.bottomCenter,
                    child: child,
                  ),
                );
              },
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: tCfg.maxWidth),
                  child: Container(
                    padding: tCfg.padding,
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: tCfg.borderRadius,
                      border: border,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: isDark ? 0.45 : 0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: widget.nodeTooltipBuilder!(context, node),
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

class _LegendLinePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final bool isDashed;
  final double dashWidth;
  final double dashGap;

  const _LegendLinePainter({
    required this.color,
    required this.strokeWidth,
    required this.isDashed,
    required this.dashWidth,
    required this.dashGap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final y = size.height / 2;
    if (!isDashed) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      return;
    }

    double x = 0;
    while (x < size.width) {
      final endX = math.min(x + dashWidth, size.width);
      canvas.drawLine(Offset(x, y), Offset(endX, y), paint);
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _LegendLinePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.isDashed != isDashed ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashGap != dashGap;
  }
}
