import 'dart:ui';

/// Data model representing a node in [ByNodeGraph].
class ByNode<T> {
  /// Unique identifier for this node.
  final String id;

  /// Domain payload associated with this node.
  final T data;

  /// Child nodes connected hierarchically to this node.
  final List<ByNode<T>> children;

  /// Whether this node's children are currently expanded.
  bool isExpanded;

  /// Whether this node is currently in a loading state (e.g. fetching children).
  bool isLoading;

  /// Controls visibility of the expand/collapse button for this specific node.
  ///
  /// When `null`, falls back to the global [ByExpandIconConfig.enabled].
  final bool? showExpandIcon;

  /// Computed top-left position on the graph canvas (populated by [ByLayoutEngine]).
  Offset position = Offset.zero;

  /// Computed vertical height of this node's subtree (populated by [ByLayoutEngine]).
  double subtreeHeight = 0;

  /// Computed horizontal width of this node's subtree (populated by [ByLayoutEngine]).
  double subtreeWidth = 0;

  /// Creates a [ByNode].
  ByNode({
    required this.id,
    required this.data,
    List<ByNode<T>>? children,
    this.isExpanded = false,
    this.isLoading = false,
    this.showExpandIcon,
  }) : children = children ?? <ByNode<T>>[];

  /// Whether this node has one or more child nodes.
  bool get hasChildren => children.isNotEmpty;
}
