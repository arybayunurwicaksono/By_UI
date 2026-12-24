import 'dart:ui';

/// Edge connection style in [ByNodeGraph].
enum ByEdgeType {
  /// Curved Bezier hierarchy connection from parent to child.
  hierarchy,

  /// Dashed lateral connection between nodes (e.g. siblings in the same column).
  lateral,
}

/// Vertical positioning of an edge label relative to its connector line.
enum ByEdgeLabelPosition {
  /// Centered directly on top of the edge line (default).
  onLine,

  /// Positioned cleanly above the edge line.
  aboveLine,

  /// Positioned cleanly below the edge line.
  belowLine,
}

/// Connection model between two nodes in [ByNodeGraph].
class ByEdge {
  /// Identifier of the source node.
  final String sourceId;

  /// Identifier of the target node.
  final String targetId;

  /// Optional text label rendered along the edge (e.g. "15 calls").
  final String? label;

  /// Visual connection type. Defaults to [ByEdgeType.hierarchy].
  final ByEdgeType type;

  /// Optional label position relative to the edge line.
  ///
  /// When `null`, falls back to [ByGraphConfig.edgeLabelPosition].
  final ByEdgeLabelPosition? labelPosition;

  /// Additional offset applied to the resolved label position. Defaults to [Offset.zero].
  final Offset labelOffset;

  /// Creates a [ByEdge].
  const ByEdge({
    required this.sourceId,
    required this.targetId,
    this.label,
    this.type = ByEdgeType.hierarchy,
    this.labelPosition,
    this.labelOffset = Offset.zero,
  });
}
