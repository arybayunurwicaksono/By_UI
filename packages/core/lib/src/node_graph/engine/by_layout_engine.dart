import 'dart:ui';
import '../models/by_graph_config.dart';
import '../models/by_node.dart';

/// Collision-free 2-pass horizontal tree layout engine for [ByNodeGraph].
///
/// Pass 1 (Bottom-Up) computes each node's `subtreeHeight`.
/// Pass 2 (Top-Down) assigns each node's `position` without overlap.
class ByLayoutEngine {
  /// Layout geometry configuration.
  final ByGraphConfig config;

  /// Creates a [ByLayoutEngine].
  const ByLayoutEngine(this.config);

  /// Calculates positions for [root] and all expanded descendants.
  ///
  /// Returns the bounding [Size] of the laid-out graph.
  Size calculateLayout<T>(
    ByNode<T> root, {
    Offset startOffset = const Offset(50, 50),
  }) {
    _calculateSubtreeHeight(root);

    double maxX = 0;
    _assignCoordinates(
      node: root,
      depth: 0,
      topY: startOffset.dy,
      startX: startOffset.dx,
      onMaxX: (x) {
        if (x > maxX) maxX = x;
      },
    );

    return Size(
      maxX + config.nodeWidth + 100,
      root.subtreeHeight + (startOffset.dy * 2),
    );
  }

  double _calculateSubtreeHeight<T>(ByNode<T> node) {
    if (!node.isExpanded || node.children.isEmpty) {
      node.subtreeHeight = config.nodeHeight;
      return node.subtreeHeight;
    }

    double totalHeight = 0;
    for (int i = 0; i < node.children.length; i++) {
      totalHeight += _calculateSubtreeHeight(node.children[i]);
      if (i < node.children.length - 1) {
        totalHeight += config.verticalSpacing;
      }
    }

    node.subtreeHeight =
        totalHeight < config.nodeHeight ? config.nodeHeight : totalHeight;
    return node.subtreeHeight;
  }

  void _assignCoordinates<T>({
    required ByNode<T> node,
    required int depth,
    required double topY,
    required double startX,
    required void Function(double x) onMaxX,
  }) {
    final double x =
        startX + depth * (config.nodeWidth + config.horizontalSpacing);
    final double y = topY + (node.subtreeHeight / 2) - (config.nodeHeight / 2);

    node.position = Offset(x, y);
    onMaxX(x);

    if (!node.isExpanded || node.children.isEmpty) return;

    double currentY = topY;
    for (final child in node.children) {
      _assignCoordinates(
        node: child,
        depth: depth + 1,
        topY: currentY,
        startX: startX,
        onMaxX: onMaxX,
      );
      currentY += child.subtreeHeight + config.verticalSpacing;
    }
  }
}
