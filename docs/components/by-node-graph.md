# ByNodeGraph

Interactive, collision-free expandable node graph with horizontal & vertical (family-tree/pedigree) layouts, infinite 2D pan/zoom, collapsible legends, focus paths, and node tooltips.

![ByNodeGraph Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_node_graph.png)

## Usage

```dart
ByNodeGraph<String>(
  rootNode: rootNode,
  edges: edges,
  showGrid: true,
  enableNodeTooltip: true,
  enableNodeFocus: true,
  autoFocusOnExpand: true,
  nodeTooltipBuilder: (context, node) => Container(
    padding: const EdgeInsets.all(10),
    child: Text('Node: ${node.data}'),
  ),
  nodeBuilder: (context, node) => ByCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    child: Text(node.data),
  ),
);
```

## Vertical Family Tree, Partner Midpoint & Edge Labels

```dart
ByNodeGraph<String>(
  rootNode: rootNode,
  config: const ByGraphConfig(
    direction: ByGraphDirection.vertical,
    edgeStyle: ByEdgeStyle.orthogonal,
    partnerSpacing: 72.0,
    edgeLabelPosition: ByEdgeLabelPosition.aboveLine,
    edgeLabelLineGap: 14.0,
  ),
  expandIconConfig: const ByExpandIconConfig(
    placement: ByExpandPlacement.partnerMidpoint,
  ),
  edges: const [
    ByEdge(
      sourceId: 'father',
      targetId: 'mother',
      label: 'Spouse',
      type: ByEdgeType.lateral,
    ),
  ],
  nodeBuilder: (context, node) => ByCard(child: Text(node.data)),
);
```
