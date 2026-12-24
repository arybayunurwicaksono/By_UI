// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'by_edge.dart';

/// Growth direction of the hierarchy tree in [ByNodeGraph].
enum ByGraphDirection {
  /// Parent on the left, children expand to the right (default).
  horizontal,

  /// Parent on top, children expand downwards (ideal for family trees and org charts).
  vertical,
}

/// Visual routing style for hierarchy edges in [ByNodeGraph].
enum ByEdgeStyle {
  /// Smooth cubic Bezier curves between parent and child nodes (default).
  bezier,

  /// Orthogonal pedigree/bracket connectors with a shared horizontal sibling bus.
  orthogonal,
}

/// Layout, canvas, grid, and viewport configuration for [ByNodeGraph].
class ByGraphConfig {
  /// Growth direction of the tree layout. Defaults to [ByGraphDirection.horizontal].
  final ByGraphDirection direction;

  /// Visual routing style for hierarchy edges. Defaults to [ByEdgeStyle.bezier].
  final ByEdgeStyle edgeStyle;

  /// Gap between a primary node and its partner/spouse node(s). Defaults to `24.0`.
  final double partnerSpacing;

  /// Whether hierarchy edges to children originate from the midpoint between a
  /// node and its visible partner(s). Defaults to `true`.
  final bool centerChildrenOnPartnerPair;

  /// Fixed width of each node container. Defaults to `220.0`.
  final double nodeWidth;

  /// Fixed height of each node container. Defaults to `56.0`.
  final double nodeHeight;

  /// Horizontal gap between parent and child columns in [ByGraphDirection.horizontal],
  /// or between sibling subtrees in [ByGraphDirection.vertical]. Defaults to `120.0`.
  final double horizontalSpacing;

  /// Vertical gap between sibling subtrees in [ByGraphDirection.horizontal],
  /// or between parent and child rows in [ByGraphDirection.vertical]. Defaults to `24.0`.
  final double verticalSpacing;

  /// Animation duration when nodes reposition after expand/collapse.
  final Duration layoutAnimationDuration;

  /// Spacing between infinite grid lines in logical pixels. Defaults to `24.0`.
  final double gridSpacing;

  /// Optional override color for grid lines.
  ///
  /// When `null`, adapts automatically to light/dark [Theme.of(context)].
  final Color? gridColor;

  /// Stroke width for grid lines. Defaults to `1.0`.
  final double gridStrokeWidth;

  /// Optional override background color for the graph canvas.
  ///
  /// When `null`, adapts automatically to light/dark [Theme.of(context)].
  final Color? canvasBackgroundColor;

  /// Minimum zoom scale allowed by [InteractiveViewer]. Defaults to `0.25`.
  final double minScale;

  /// Maximum zoom scale allowed by [InteractiveViewer]. Defaults to `2.5`.
  final double maxScale;

  /// Boundary margin for panning in [InteractiveViewer].
  ///
  /// Defaults to `EdgeInsets.all(double.infinity)` for unrestricted 2D panning.
  final EdgeInsets boundaryMargin;

  /// Stroke width for hierarchy Bezier edges in logical pixels. Defaults to `1.8`.
  final double hierarchyEdgeWidth;

  /// Stroke width for lateral dashed edges in logical pixels. Defaults to `1.5`.
  final double lateralEdgeWidth;

  /// Whether to render directional arrowheads at the target end of each edge.
  ///
  /// Defaults to `true`.
  final bool showEdgeArrows;

  /// Size of directional edge arrowheads in logical pixels. Defaults to `7.0`.
  final double edgeArrowSize;

  /// Default label position relative to the edge line. Defaults to [ByEdgeLabelPosition.onLine].
  final ByEdgeLabelPosition edgeLabelPosition;

  /// Extra vertical gap in logical pixels between the edge line and label pill
  /// when using [ByEdgeLabelPosition.aboveLine] or [ByEdgeLabelPosition.belowLine].
  /// Defaults to `6.0`.
  final double edgeLabelLineGap;

  /// Creates a [ByGraphConfig].
  const ByGraphConfig({
    this.direction = ByGraphDirection.horizontal,
    this.edgeStyle = ByEdgeStyle.bezier,
    this.partnerSpacing = 24.0,
    this.centerChildrenOnPartnerPair = true,
    this.nodeWidth = 220.0,
    this.nodeHeight = 56.0,
    this.horizontalSpacing = 120.0,
    this.verticalSpacing = 24.0,
    this.layoutAnimationDuration = const Duration(milliseconds: 300),
    this.gridSpacing = 24.0,
    this.gridColor,
    this.gridStrokeWidth = 1.0,
    this.canvasBackgroundColor,
    this.minScale = 0.25,
    this.maxScale = 2.5,
    this.boundaryMargin = const EdgeInsets.all(double.infinity),
    this.hierarchyEdgeWidth = 1.8,
    this.lateralEdgeWidth = 1.5,
    this.showEdgeArrows = true,
    this.edgeArrowSize = 7.0,
    this.edgeLabelPosition = ByEdgeLabelPosition.onLine,
    this.edgeLabelLineGap = 6.0,
  });
}
