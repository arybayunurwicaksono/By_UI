import 'dart:ui';
import '../models/by_graph_config.dart';
import '../models/by_node.dart';

/// Collision-free 2-pass tree layout engine for [ByNodeGraph].
///
/// Supports both [ByGraphDirection.horizontal] (left-to-right) and
/// [ByGraphDirection.vertical] (top-to-bottom).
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
    if (config.direction == ByGraphDirection.vertical) {
      return _calculateVerticalLayout(root, startOffset: startOffset);
    }
    return _calculateHorizontalLayout(root, startOffset: startOffset);
  }

  Size _calculateHorizontalLayout<T>(
    ByNode<T> root, {
    required Offset startOffset,
  }) {
    _calculateSubtreeHeight(root);

    double maxX = 0;
    _assignHorizontalCoordinates(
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

  Size _calculateVerticalLayout<T>(
    ByNode<T> root, {
    required Offset startOffset,
  }) {
    _calculateSubtreeWidth(root);

    double maxY = 0;
    _assignVerticalCoordinates(
      node: root,
      depth: 0,
      leftX: startOffset.dx,
      startY: startOffset.dy,
      onMaxY: (y) {
        if (y > maxY) maxY = y;
      },
    );

    return Size(
      root.subtreeWidth + (startOffset.dx * 2),
      maxY + config.nodeHeight + 100,
    );
  }

  double _pairWidth<T>(ByNode<T> node) {
    final int count = node.showPartners ? node.partners.length : 0;
    if (count == 0) return config.nodeWidth;
    return ((1 + count) * config.nodeWidth) + (count * config.partnerSpacing);
  }

  double _pairHeight<T>(ByNode<T> node) {
    final int count = node.showPartners ? node.partners.length : 0;
    if (count == 0) return config.nodeHeight;
    return ((1 + count) * config.nodeHeight) + (count * config.partnerSpacing);
  }

  double _calculateSubtreeHeight<T>(ByNode<T> node) {
    final double pHeight = _pairHeight(node);
    if (!node.isExpanded || node.children.isEmpty) {
      node.subtreeHeight = pHeight;
      return node.subtreeHeight;
    }

    double totalHeight = 0;
    for (int i = 0; i < node.children.length; i++) {
      totalHeight += _calculateSubtreeHeight(node.children[i]);
      if (i < node.children.length - 1) {
        totalHeight += config.verticalSpacing;
      }
    }

    node.subtreeHeight = totalHeight < pHeight ? pHeight : totalHeight;
    return node.subtreeHeight;
  }

  double _calculateSubtreeWidth<T>(ByNode<T> node) {
    final double pWidth = _pairWidth(node);
    if (!node.isExpanded || node.children.isEmpty) {
      node.subtreeWidth = pWidth;
      return node.subtreeWidth;
    }

    double totalWidth = 0;
    for (int i = 0; i < node.children.length; i++) {
      totalWidth += _calculateSubtreeWidth(node.children[i]);
      if (i < node.children.length - 1) {
        totalWidth += config.horizontalSpacing;
      }
    }

    node.subtreeWidth = totalWidth < pWidth ? pWidth : totalWidth;
    return node.subtreeWidth;
  }

  void _assignHorizontalCoordinates<T>({
    required ByNode<T> node,
    required int depth,
    required double topY,
    required double startX,
    required void Function(double x) onMaxX,
  }) {
    final double x =
        startX + depth * (config.nodeWidth + config.horizontalSpacing);
    final double pHeight = _pairHeight(node);
    final double pairTopY = topY + (node.subtreeHeight / 2) - (pHeight / 2);

    node.position = Offset(x, pairTopY);
    if (node.showPartners) {
      for (int i = 0; i < node.partners.length; i++) {
        node.partners[i].position = Offset(
          x,
          pairTopY + (i + 1) * (config.nodeHeight + config.partnerSpacing),
        );
      }
    }
    onMaxX(x);

    if (!node.isExpanded || node.children.isEmpty) return;

    double childrenTotalHeight = 0;
    for (int i = 0; i < node.children.length; i++) {
      childrenTotalHeight += node.children[i].subtreeHeight;
      if (i < node.children.length - 1) {
        childrenTotalHeight += config.verticalSpacing;
      }
    }

    double currentY = topY + (node.subtreeHeight - childrenTotalHeight) / 2;
    for (final child in node.children) {
      _assignHorizontalCoordinates(
        node: child,
        depth: depth + 1,
        topY: currentY,
        startX: startX,
        onMaxX: onMaxX,
      );
      currentY += child.subtreeHeight + config.verticalSpacing;
    }
  }

  void _assignVerticalCoordinates<T>({
    required ByNode<T> node,
    required int depth,
    required double leftX,
    required double startY,
    required void Function(double y) onMaxY,
  }) {
    final double pWidth = _pairWidth(node);
    final double pairLeftX = leftX + (node.subtreeWidth / 2) - (pWidth / 2);
    final double y =
        startY + depth * (config.nodeHeight + config.verticalSpacing);

    node.position = Offset(pairLeftX, y);
    if (node.showPartners) {
      for (int i = 0; i < node.partners.length; i++) {
        node.partners[i].position = Offset(
          pairLeftX + (i + 1) * (config.nodeWidth + config.partnerSpacing),
          y,
        );
      }
    }
    onMaxY(y);

    if (!node.isExpanded || node.children.isEmpty) return;

    double childrenTotalWidth = 0;
    for (int i = 0; i < node.children.length; i++) {
      childrenTotalWidth += node.children[i].subtreeWidth;
      if (i < node.children.length - 1) {
        childrenTotalWidth += config.horizontalSpacing;
      }
    }

    double currentX = leftX + (node.subtreeWidth - childrenTotalWidth) / 2;
    for (final child in node.children) {
      _assignVerticalCoordinates(
        node: child,
        depth: depth + 1,
        leftX: currentX,
        startY: startY,
        onMaxY: onMaxY,
      );
      currentX += child.subtreeWidth + config.horizontalSpacing;
    }
  }
}
