/// Edge connection style in [ByNodeGraph].
enum ByEdgeType {
  /// Curved Bezier hierarchy connection from parent to child.
  hierarchy,

  /// Dashed lateral connection between nodes (e.g. siblings in the same column).
  lateral,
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

  /// Creates a [ByEdge].
  const ByEdge({
    required this.sourceId,
    required this.targetId,
    this.label,
    this.type = ByEdgeType.hierarchy,
  });
}
