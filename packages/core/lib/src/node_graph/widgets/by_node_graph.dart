import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../engine/by_layout_engine.dart';
import '../models/by_edge.dart';
import '../models/by_expand_icon_config.dart';
import '../models/by_graph_config.dart';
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
    this.controller,
    this.onExpandRequest,
    this.onBeforeExpand,
    this.onNodeTap,
    this.enableNodeTooltip = false,
    this.nodeTooltipBuilder,
    this.tooltipConfig = const ByNodeTooltipConfig(),
    this.onNodeTooltipChanged,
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
    with SingleTickerProviderStateMixin {
  late final AnimationController _edgeAnimController;
  ByNodeGraphController? _internalController;
  final Map<String, LayerLink> _nodeLinks = {};
  final Set<String> _loadingNodeIds = {};
  final Object _tooltipGroupId = Object();

  Map<String, Offset> _previousPositions = {};
  Map<String, Offset> _currentPositions = {};
  List<ByNode<T>> _visibleNodes = [];
  Size _graphSize = Size.zero;
  String? _activeTooltipNodeId;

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
    _attachController();
    _recomputeLayout(animate: false);
  }

  void _attachController() {
    _effectiveController.attach(
      onFocusNode: _focusOnNode,
      onResetZoom: _resetZoom,
      onExpandAll: _expandAll,
      onCollapseAll: _collapseAll,
      onDismissTooltip: _dismissTooltip,
    );
  }

  @override
  void didUpdateWidget(covariant ByNodeGraph<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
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
    super.dispose();
  }

  void _recomputeLayout({required bool animate}) {
    _previousPositions = Map<String, Offset>.from(_currentPositions);
    final engine = ByLayoutEngine(widget.config);
    _graphSize = engine.calculateLayout(widget.rootNode);

    final collected = <ByNode<T>>[];
    _collectVisibleNodes(widget.rootNode, collected);
    _visibleNodes = collected;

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

  void _collectVisibleNodes(ByNode<T> node, List<ByNode<T>> out) {
    out.add(node);
    if (!node.isExpanded) return;
    for (final child in node.children) {
      _collectVisibleNodes(child, out);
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
        }
      }
      return;
    }

    setState(() {
      node.isExpanded = !node.isExpanded;
      _recomputeLayout(animate: true);
    });
  }

  void _handleNodeTap(ByNode<T> node) {
    widget.onNodeTap?.call(node);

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
    final centerX = pos.dx + (widget.config.nodeWidth / 2);
    final centerY = pos.dy + (widget.config.nodeHeight / 2);
    final tx = (viewport.width / 2) - centerX;
    final ty = (viewport.height / 2) - centerY;

    _effectiveController.transformationController.value =
        Matrix4.translationValues(tx, ty, 0);
  }

  void _resetZoom() {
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
                    ],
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
          ],
        ),
      ),
    );
  }

  Widget _buildNodePositioned({
    required BuildContext context,
    required ByNode<T> node,
    required ByGraphConfig cfg,
    required ByExpandIconConfig expandCfg,
  }) {
    final bool shouldShowExpandIcon =
        (node.showExpandIcon ?? expandCfg.enabled) &&
            (!expandCfg.hideWhenNoChildren ||
                node.hasChildren ||
                widget.onExpandRequest != null);
    final link = _nodeLinks.putIfAbsent(node.id, () => LayerLink());
    final isLoading = node.isLoading || _loadingNodeIds.contains(node.id);

    // Expand the AnimatedPositioned hit-test box to fully enclose the corner
    // expand/collapse button so taps on its outer edge are never clipped.
    final double topPad =
        shouldShowExpandIcon ? math.max(0.0, -expandCfg.offset.dy) : 0.0;
    final double rightPad =
        shouldShowExpandIcon ? math.max(0.0, expandCfg.offset.dx) : 0.0;
    final double bottomPad = shouldShowExpandIcon
        ? math.max(0.0, expandCfg.offset.dy + expandCfg.size - cfg.nodeHeight)
        : 0.0;
    final double leftPad = shouldShowExpandIcon
        ? math.max(0.0, expandCfg.size - expandCfg.offset.dx - cfg.nodeWidth)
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
                    child: widget.nodeBuilder(context, node),
                  ),
                ),
              ),
            ),
            if (shouldShowExpandIcon)
              Positioned(
                right: rightPad - expandCfg.offset.dx,
                top: topPad + expandCfg.offset.dy,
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
