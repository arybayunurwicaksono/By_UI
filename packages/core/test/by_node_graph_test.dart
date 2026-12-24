import 'package:by_ui/by_ui.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ByLayoutEngine', () {
    test('calculates collision-free positions when multiple branches expand',
        () {
      const config = ByGraphConfig(
        nodeWidth: 200,
        nodeHeight: 50,
        horizontalSpacing: 100,
        verticalSpacing: 20,
      );
      const engine = ByLayoutEngine(config);

      final root = ByNode<String>(
        id: 'root',
        data: 'Root',
        isExpanded: true,
        children: [
          ByNode<String>(
            id: 'c1',
            data: 'Child 1',
            isExpanded: true,
            children: [
              ByNode<String>(id: 'c1a', data: 'Child 1A'),
              ByNode<String>(id: 'c1b', data: 'Child 1B'),
              ByNode<String>(id: 'c1c', data: 'Child 1C'),
            ],
          ),
          ByNode<String>(
            id: 'c2',
            data: 'Child 2',
            isExpanded: true,
            children: [
              ByNode<String>(id: 'c2a', data: 'Child 2A'),
              ByNode<String>(id: 'c2b', data: 'Child 2B'),
            ],
          ),
        ],
      );

      engine.calculateLayout(root);

      final allNodes = <ByNode<String>>[];
      void collect(ByNode<String> n) {
        allNodes.add(n);
        if (n.isExpanded) {
          for (final c in n.children) {
            collect(c);
          }
        }
      }

      collect(root);

      for (int i = 0; i < allNodes.length; i++) {
        final rectA = Rect.fromLTWH(
          allNodes[i].position.dx,
          allNodes[i].position.dy,
          config.nodeWidth,
          config.nodeHeight,
        );
        for (int j = i + 1; j < allNodes.length; j++) {
          final rectB = Rect.fromLTWH(
            allNodes[j].position.dx,
            allNodes[j].position.dy,
            config.nodeWidth,
            config.nodeHeight,
          );
          expect(
            rectA.overlaps(rectB),
            isFalse,
            reason:
                '${allNodes[i].id} ($rectA) should not overlap ${allNodes[j].id} ($rectB)',
          );
        }
      }
    });
  });

  group('ByNodeGraph Widget Tests', () {
    testWidgets('expands and collapses children via ByExpandPulseButton',
        (tester) async {
      final root = ByNode<String>(
        id: 'root',
        data: 'Root Node',
        children: [
          ByNode<String>(id: 'c1', data: 'Child One'),
          ByNode<String>(id: 'c2', data: 'Child Two', showExpandIcon: false),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              edges: const [
                ByEdge(sourceId: 'root', targetId: 'c1', label: '15 calls'),
                ByEdge(sourceId: 'root', targetId: 'c2'),
              ],
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      expect(find.text('Root Node'), findsOneWidget);
      expect(find.text('Child One'), findsNothing);

      // Tap expand button
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Child One'), findsOneWidget);
      expect(find.text('Child Two'), findsOneWidget);

      // Tap collapse button
      await tester.tap(find.byIcon(Icons.remove));
      await tester.pumpAndSettle();

      expect(find.text('Child One'), findsNothing);
    });

    testWidgets('supports async lazy loading via onExpandRequest',
        (tester) async {
      final root = ByNode<String>(id: 'root', data: 'Async Root');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              onExpandRequest: (node) async {
                await Future<void>.delayed(const Duration(milliseconds: 50));
                return [
                  ByNode<String>(id: 'lazy1', data: 'Lazy Child'),
                ];
              },
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pumpAndSettle();

      expect(find.text('Lazy Child'), findsOneWidget);
    });

    testWidgets(
        'enableNodeTooltip toggles custom tooltip on node tap and dismisses on outside tap',
        (tester) async {
      final root = ByNode<String>(
        id: 'root',
        data: 'Origin',
        isExpanded: true,
        children: [
          ByNode<String>(id: 'c1', data: 'Relay'),
        ],
      );
      String? lastTapped;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              enableNodeTooltip: true,
              onNodeTap: (node) => lastTapped = node.id,
              nodeTooltipBuilder: (context, node) =>
                  Text('Tooltip: ${node.data}'),
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      expect(find.text('Tooltip: Origin'), findsNothing);

      // Tap Origin node -> opens tooltip and fires onNodeTap
      await tester.tap(find.text('Origin'));
      await tester.pumpAndSettle();
      expect(lastTapped, equals('root'));
      expect(find.text('Tooltip: Origin'), findsOneWidget);

      // Tap Relay node -> switches tooltip
      await tester.tap(find.text('Relay'));
      await tester.pumpAndSettle();
      expect(lastTapped, equals('c1'));
      expect(find.text('Tooltip: Origin'), findsNothing);
      expect(find.text('Tooltip: Relay'), findsOneWidget);

      // Tap Relay again -> toggles tooltip closed
      await tester.tap(find.text('Relay'));
      await tester.pumpAndSettle();
      expect(find.text('Tooltip: Relay'), findsNothing);

      // Open Origin again, then tap outside area on canvas -> dismisses
      await tester.tap(find.text('Origin'));
      await tester.pumpAndSettle();
      expect(find.text('Tooltip: Origin'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Tooltip: Origin'), findsNothing);
    });

    testWidgets(
        'enableNodeTooltip false never displays tooltip while still calling onNodeTap',
        (tester) async {
      final root = ByNode<String>(id: 'root', data: 'Only Tap');
      String? tappedId;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              enableNodeTooltip: false,
              onNodeTap: (node) => tappedId = node.id,
              nodeTooltipBuilder: (context, node) =>
                  Text('Tooltip: ${node.data}'),
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Only Tap'));
      await tester.pumpAndSettle();

      expect(tappedId, equals('root'));
      expect(find.text('Tooltip: Only Tap'), findsNothing);
    });

    testWidgets('controller expandAll, collapseAll, and dismissTooltip work',
        (tester) async {
      final controller = ByNodeGraphController();
      final root = ByNode<String>(
        id: 'root',
        data: 'Root',
        children: [
          ByNode<String>(
            id: 'c1',
            data: 'Level 1',
            children: [
              ByNode<String>(id: 'c2', data: 'Level 2'),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              controller: controller,
              rootNode: root,
              enableNodeTooltip: true,
              nodeTooltipBuilder: (context, node) => Text('Tip: ${node.data}'),
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      controller.expandAll();
      await tester.pumpAndSettle();
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.text('Level 2'), findsOneWidget);

      await tester.tap(find.text('Root'));
      await tester.pumpAndSettle();
      expect(find.text('Tip: Root'), findsOneWidget);

      controller.dismissTooltip();
      await tester.pumpAndSettle();
      expect(find.text('Tip: Root'), findsNothing);

      controller.collapseAll();
      await tester.pumpAndSettle();
      expect(find.text('Level 1'), findsNothing);
      expect(find.text('Level 2'), findsNothing);

      controller.dispose();
    });

    testWidgets(
        'onBeforeExpand renders ByDynamicBorderLayer while loading and expands on true',
        (tester) async {
      final root = ByNode<String>(
        id: 'root',
        data: 'Root',
        children: [
          ByNode<String>(id: 'c1', data: 'Child 1'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              onBeforeExpand: (_) async {
                await Future<void>.delayed(const Duration(milliseconds: 80));
                return true;
              },
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      expect(find.byType(ByDynamicBorderLayer), findsNothing);
      expect(find.text('Child 1'), findsNothing);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();

      expect(find.byType(ByDynamicBorderLayer), findsOneWidget);
      expect(find.byIcon(Icons.add), findsNothing);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.byType(ByDynamicBorderLayer), findsNothing);
      expect(find.byIcon(Icons.remove), findsOneWidget);
      expect(find.text('Child 1'), findsOneWidget);
    });

    testWidgets('onBeforeExpand returning false cancels expansion',
        (tester) async {
      final root = ByNode<String>(
        id: 'root',
        data: 'Root',
        children: [
          ByNode<String>(id: 'c1', data: 'Blocked Child'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              onBeforeExpand: (_) async => false,
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Blocked Child'), findsNothing);
      expect(root.isExpanded, isFalse);
    });

    testWidgets(
        'tapping outer top-right edge of expand button container triggers expand',
        (tester) async {
      final root = ByNode<String>(
        id: 'root',
        data: 'Root',
        children: [
          ByNode<String>(id: 'c1', data: 'Edge Tap Child'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      // Tap near the top-right edge of the 24x24 circular button container
      // (which extends outside the node card bounds due to Offset(8, -8)).
      final buttonRect = tester.getRect(
        find
            .ancestor(
              of: find.byIcon(Icons.add),
              matching: find.byType(Container),
            )
            .first,
      );
      final outerEdgePoint = Offset(
        buttonRect.right - 2,
        buttonRect.top + 2,
      );
      await tester.tapAt(outerEdgePoint);
      await tester.pumpAndSettle();

      expect(find.text('Edge Tap Child'), findsOneWidget);
    });

    testWidgets(
        'floating canvas controls zoom in, zoom out, and fit all nodes inside viewport',
        (tester) async {
      final controller = ByNodeGraphController();
      final root = ByNode<String>(
        id: 'root',
        data: 'Root',
        isExpanded: true,
        children: [
          ByNode<String>(
            id: 'c1',
            data: 'Branch 1',
            isExpanded: true,
            children: [
              ByNode<String>(id: 'g1', data: 'Leaf 1'),
              ByNode<String>(id: 'g2', data: 'Leaf 2'),
            ],
          ),
          ByNode<String>(id: 'c2', data: 'Branch 2'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 300,
              child: ByNodeGraph<String>(
                controller: controller,
                rootNode: root,
                showControls: true,
                nodeBuilder: (context, node) => Center(child: Text(node.data)),
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.zoom_in_rounded), findsOneWidget);
      expect(find.byIcon(Icons.zoom_out_rounded), findsOneWidget);
      expect(find.byIcon(Icons.fit_screen_rounded), findsOneWidget);

      // Zoom In
      await tester.tap(find.byIcon(Icons.zoom_in_rounded));
      await tester.pumpAndSettle();
      final zoomedInScale =
          controller.transformationController.value.storage[0];
      expect(zoomedInScale, greaterThan(1.0));

      // Zoom Out
      await tester.tap(find.byIcon(Icons.zoom_out_rounded));
      await tester.pumpAndSettle();
      final zoomedOutScale =
          controller.transformationController.value.storage[0];
      expect(zoomedOutScale, closeTo(1.0, 0.01));

      // Fit All Nodes inside 400x300 viewport (graph is much wider than 400px)
      await tester.tap(find.byIcon(Icons.fit_screen_rounded));
      await tester.pumpAndSettle();
      final fitScale = controller.transformationController.value.storage[0];
      expect(fitScale, lessThan(1.0));

      controller.dispose();
    });

    testWidgets('showControls false hides floating canvas controls',
        (tester) async {
      final root = ByNode<String>(id: 'root', data: 'Root');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              showControls: false,
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.zoom_in_rounded), findsNothing);
      expect(find.byIcon(Icons.zoom_out_rounded), findsNothing);
      expect(find.byIcon(Icons.fit_screen_rounded), findsNothing);
    });

    testWidgets('controlsAlignment positions floating controls at bottomLeft',
        (tester) async {
      final root = ByNode<String>(id: 'root', data: 'Root');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 300,
              child: ByNodeGraph<String>(
                rootNode: root,
                controlsAlignment: Alignment.bottomLeft,
                controlsPadding: const EdgeInsets.all(16),
                nodeBuilder: (context, node) => Center(child: Text(node.data)),
              ),
            ),
          ),
        ),
      );

      final zoomInCenter = tester.getCenter(find.byIcon(Icons.zoom_in_rounded));
      expect(zoomInCenter.dx, lessThan(100));
      expect(zoomInCenter.dy, greaterThan(150));
    });

    testWidgets(
        'autoFocusOnExpand pans/zooms camera to expanded node and children',
        (tester) async {
      final controller = ByNodeGraphController();
      final root = ByNode<String>(
        id: 'root',
        data: 'Root',
        children: [
          ByNode<String>(id: 'c1', data: 'Focused Child 1'),
          ByNode<String>(id: 'c2', data: 'Focused Child 2'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 300,
              child: ByNodeGraph<String>(
                controller: controller,
                rootNode: root,
                autoFocusOnExpand: true,
                nodeBuilder: (context, node) => Center(child: Text(node.data)),
              ),
            ),
          ),
        ),
      );

      final beforeMatrix =
          Matrix4.copy(controller.transformationController.value);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      final afterMatrix = controller.transformationController.value;
      expect(afterMatrix, isNot(equals(beforeMatrix)));
      expect(find.text('Focused Child 1'), findsOneWidget);

      controller.dispose();
    });

    testWidgets('initialFitToScreen fits all visible nodes on mount',
        (tester) async {
      final controller = ByNodeGraphController();
      final root = ByNode<String>(
        id: 'root',
        data: 'Root',
        isExpanded: true,
        children: [
          ByNode<String>(
            id: 'c1',
            data: 'Branch',
            isExpanded: true,
            children: [
              ByNode<String>(id: 'g1', data: 'Leaf'),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 300,
              child: ByNodeGraph<String>(
                controller: controller,
                rootNode: root,
                initialFitToScreen: true,
                nodeBuilder: (context, node) => Center(child: Text(node.data)),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(
        controller.transformationController.value.storage[0],
        lessThan(1.0),
      );

      controller.dispose();
    });

    testWidgets(
        'ByGraphControlsConfig supports horizontal axis and reset zoom button',
        (tester) async {
      final root = ByNode<String>(id: 'root', data: 'Root');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 300,
              child: ByNodeGraph<String>(
                rootNode: root,
                controlsConfig: const ByGraphControlsConfig(
                  axis: Axis.horizontal,
                  showResetZoomButton: true,
                ),
                nodeBuilder: (context, node) => Center(child: Text(node.data)),
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.center_focus_strong_rounded), findsOneWidget);
      final zoomInCenter = tester.getCenter(find.byIcon(Icons.zoom_in_rounded));
      final resetCenter =
          tester.getCenter(find.byIcon(Icons.center_focus_strong_rounded));
      expect(zoomInCenter.dy, closeTo(resetCenter.dy, 1.0));
      expect(resetCenter.dx, greaterThan(zoomInCenter.dx));
    });

    testWidgets('onNodeDoubleTap and onNodeLongPress fire on gestures',
        (tester) async {
      final root = ByNode<String>(id: 'root', data: 'Gesture Node');
      String? doubleTappedId;
      String? longPressedId;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              onNodeDoubleTap: (node) => doubleTappedId = node.id,
              onNodeLongPress: (node) => longPressedId = node.id,
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Gesture Node'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Gesture Node'));
      await tester.pumpAndSettle();
      expect(doubleTappedId, equals('root'));

      await tester.longPress(find.text('Gesture Node'));
      await tester.pumpAndSettle();
      expect(longPressedId, equals('root'));
    });

    testWidgets(
        'enableNodeFocus highlights correlation path, centers camera, and resets on tap outside',
        (tester) async {
      final controller = ByNodeGraphController();
      final root = ByNode<String>(
        id: 'root',
        data: 'Root',
        isExpanded: true,
        children: [
          ByNode<String>(
            id: 'c1',
            data: 'Child 1',
            isExpanded: true,
            children: [
              ByNode<String>(id: 'g1', data: 'Grandchild 1'),
            ],
          ),
        ],
      );
      String? lastFocusedId;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 300,
              child: ByNodeGraph<String>(
                controller: controller,
                rootNode: root,
                config: const ByGraphConfig(
                  nodeWidth: 90,
                  nodeHeight: 40,
                  horizontalSpacing: 36,
                ),
                enableNodeFocus: true,
                focusedEdgeColor: Colors.indigo,
                onNodeFocusChanged: (node) => lastFocusedId = node?.id,
                nodeBuilder: (context, node) => Center(child: Text(node.data)),
              ),
            ),
          ),
        ),
      );

      final beforeMatrix =
          Matrix4.copy(controller.transformationController.value);

      // Tap Grandchild 1 -> focuses g1, highlights root->c1->g1, centers camera
      await tester.tap(find.text('Grandchild 1'));
      await tester.pumpAndSettle();

      expect(lastFocusedId, equals('g1'));
      expect(controller.focusedNodeId, equals('g1'));
      expect(
        controller.focusedPathNodeIds,
        containsAll(<String>['root', 'c1', 'g1']),
      );
      expect(
        controller.transformationController.value,
        isNot(equals(beforeMatrix)),
      );

      // Tap empty canvas area outside nodes -> resets focus
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(lastFocusedId, isNull);
      expect(controller.focusedNodeId, isNull);
      expect(controller.focusedPathNodeIds, isEmpty);

      controller.dispose();
    });

    testWidgets(
        'default controls are at bottomLeft, legend at topLeft, and toggle button collapses/expands legend',
        (tester) async {
      final controller = ByNodeGraphController();
      final root = ByNode<String>(id: 'root', data: 'Root');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 450,
              height: 360,
              child: ByNodeGraph<String>(
                controller: controller,
                rootNode: root,
                legendConfig: const ByGraphLegendConfig(
                  textStyle: TextStyle(fontSize: 13),
                  items: [
                    ByGraphLegendItem.line(
                      label: 'Direct contact',
                      color: Color(0xFF334155),
                    ),
                    ByGraphLegendItem.dashedLine(
                      label: 'Correlation',
                      color: Color(0xFF2563EB),
                    ),
                    ByGraphLegendItem.badge(
                      label: 'Below 50%',
                      text: '%',
                      color: Color(0xFF15803D),
                    ),
                    ByGraphLegendItem.custom(
                      child: Text('Custom Legend Row'),
                    ),
                  ],
                ),
                nodeBuilder: (context, node) => Center(child: Text(node.data)),
              ),
            ),
          ),
        ),
      );

      // Default action controls at bottomLeft
      final zoomInCenter = tester.getCenter(find.byIcon(Icons.zoom_in_rounded));
      expect(zoomInCenter.dx, lessThan(100));
      expect(zoomInCenter.dy, greaterThan(180));

      // Legend at topLeft with all 4 item types visible
      final legendRect = tester.getRect(
        find.byKey(const ValueKey('by_node_graph_legend_card')),
      );
      expect(legendRect.left, lessThan(100));
      expect(legendRect.top, lessThan(100));
      expect(find.text('Direct contact'), findsOneWidget);
      expect(find.text('Correlation'), findsOneWidget);
      expect(find.text('Below 50%'), findsOneWidget);
      expect(find.text('Custom Legend Row'), findsOneWidget);
      expect(controller.isLegendExpanded, isTrue);

      // Tap Legend toggle button in action panel -> collapses legend
      await tester.tap(find.byIcon(Icons.legend_toggle_rounded));
      await tester.pumpAndSettle();
      expect(controller.isLegendExpanded, isFalse);
      expect(find.text('Direct contact'), findsNothing);

      // Tap again -> expands legend
      await tester.tap(find.byIcon(Icons.legend_toggle_rounded));
      await tester.pumpAndSettle();
      expect(controller.isLegendExpanded, isTrue);
      expect(find.text('Direct contact'), findsOneWidget);

      controller.dispose();
    });

    test(
        'ByLayoutEngine vertical layout centers parent horizontally above children without overlap',
        () {
      const config = ByGraphConfig(
        direction: ByGraphDirection.vertical,
        nodeWidth: 160,
        nodeHeight: 50,
        horizontalSpacing: 30,
        verticalSpacing: 60,
      );
      const engine = ByLayoutEngine(config);

      final c1 = ByNode<String>(id: 'c1', data: 'Child 1');
      final c2 = ByNode<String>(id: 'c2', data: 'Child 2');
      final c3 = ByNode<String>(id: 'c3', data: 'Child 3');
      final root = ByNode<String>(
        id: 'root',
        data: 'Parent',
        isExpanded: true,
        children: [c1, c2, c3],
      );

      final size = engine.calculateLayout(root);

      // 3 children of width 160 with 2 gaps of 30 => 540 subtree width
      expect(root.subtreeWidth, 540);
      expect(size.width, 540 + 100);
      // Children share the same y row below parent
      expect(c1.position.dy, root.position.dy + 50 + 60);
      expect(c2.position.dy, c1.position.dy);
      expect(c3.position.dy, c1.position.dy);
      // Siblings are laid out left-to-right without overlap
      expect(c2.position.dx, c1.position.dx + 160 + 30);
      expect(c3.position.dx, c2.position.dx + 160 + 30);
      // Parent is horizontally centered above children
      expect(root.position.dx, c2.position.dx);
    });

    testWidgets(
        'ByNodeGraph vertical direction renders top-to-bottom and expands child downwards',
        (tester) async {
      final controller = ByNodeGraphController();
      final grandchild = ByNode<String>(id: 'gc1', data: 'Grandchild');
      final child1 = ByNode<String>(
        id: 'c1',
        data: 'Child 1',
        children: [grandchild],
      );
      final child2 = ByNode<String>(id: 'c2', data: 'Child 2');
      final root = ByNode<String>(
        id: 'root',
        data: 'Grandparent',
        isExpanded: true,
        children: [child1, child2],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: ByNodeGraph<String>(
                controller: controller,
                rootNode: root,
                config: const ByGraphConfig(
                  direction: ByGraphDirection.vertical,
                  nodeWidth: 160,
                  nodeHeight: 52,
                  horizontalSpacing: 32,
                  verticalSpacing: 64,
                ),
                edges: const [
                  ByEdge(sourceId: 'root', targetId: 'c1'),
                  ByEdge(sourceId: 'root', targetId: 'c2'),
                  ByEdge(
                    sourceId: 'c1',
                    targetId: 'c2',
                    label: 'sibling',
                    type: ByEdgeType.lateral,
                  ),
                  ByEdge(sourceId: 'c1', targetId: 'gc1'),
                ],
                nodeBuilder: (context, node) => Center(child: Text(node.data)),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Grandparent'), findsOneWidget);
      expect(find.text('Child 1'), findsOneWidget);
      expect(find.text('Child 2'), findsOneWidget);
      expect(find.text('Grandchild'), findsNothing);

      final parentPos = tester.getCenter(find.text('Grandparent'));
      final child1Pos = tester.getCenter(find.text('Child 1'));
      final child2Pos = tester.getCenter(find.text('Child 2'));
      expect(child1Pos.dy, greaterThan(parentPos.dy));
      expect(child2Pos.dy, closeTo(child1Pos.dy, 1.0));
      expect(child2Pos.dx, greaterThan(child1Pos.dx));

      // Expand Child 1 via its bottom-center expand button
      final expandIcons = find.byIcon(Icons.add);
      expect(expandIcons, findsOneWidget);
      await tester.tap(expandIcons.first);
      await tester.pumpAndSettle();

      expect(find.text('Grandchild'), findsOneWidget);
      final grandchildPos = tester.getCenter(find.text('Grandchild'));
      expect(grandchildPos.dy, greaterThan(child1Pos.dy));

      controller.dispose();
    });

    test(
        'ByLayoutEngine places partner nodes beside primary node on same row and centers pair above children',
        () {
      const config = ByGraphConfig(
        direction: ByGraphDirection.vertical,
        edgeStyle: ByEdgeStyle.orthogonal,
        nodeWidth: 140,
        nodeHeight: 50,
        partnerSpacing: 20,
        horizontalSpacing: 30,
        verticalSpacing: 60,
      );
      const engine = ByLayoutEngine(config);

      final spouse = ByNode<String>(id: 'spouse', data: 'Ibu');
      final c1 = ByNode<String>(id: 'c1', data: 'Anak 1');
      final c2 = ByNode<String>(id: 'c2', data: 'Anak 2');
      final c3 = ByNode<String>(id: 'c3', data: 'Anak 3');
      final root = ByNode<String>(
        id: 'root',
        data: 'Bapak',
        isExpanded: true,
        partners: [spouse],
        children: [c1, c2, c3],
      );

      engine.calculateLayout(root);

      // Spouse sits on the exact same row (dy) to the right of Bapak
      expect(spouse.position.dy, root.position.dy);
      expect(spouse.position.dx, root.position.dx + 140 + 20);

      // Couple pair (total width 300) is centered above the 3 children (total width 480)
      final pairCenterX = (root.position.dx + spouse.position.dx + 140) / 2;
      final childrenCenterX = (c1.position.dx + c3.position.dx + 140) / 2;
      expect(pairCenterX, closeTo(childrenCenterX, 0.01));
    });

    testWidgets(
        'ByNodeGraph renders partner nodes and orthogonal pedigree edges for 3 children',
        (tester) async {
      final controller = ByNodeGraphController();
      final spouse = ByNode<String>(id: 'spouse', data: 'Rina');
      final c1 = ByNode<String>(id: 'c1', data: 'Raka');
      final c2 = ByNode<String>(id: 'c2', data: 'Nadia');
      final c3 = ByNode<String>(id: 'c3', data: 'Fajar');
      final root = ByNode<String>(
        id: 'root',
        data: 'Budi',
        isExpanded: true,
        partners: [spouse],
        children: [c1, c2, c3],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: ByNodeGraph<String>(
                controller: controller,
                rootNode: root,
                config: const ByGraphConfig(
                  direction: ByGraphDirection.vertical,
                  edgeStyle: ByEdgeStyle.orthogonal,
                  nodeWidth: 140,
                  nodeHeight: 50,
                  partnerSpacing: 20,
                  horizontalSpacing: 24,
                  verticalSpacing: 64,
                ),
                edges: const [
                  ByEdge(sourceId: 'root', targetId: 'c1'),
                  ByEdge(sourceId: 'root', targetId: 'c2'),
                  ByEdge(sourceId: 'root', targetId: 'c3'),
                ],
                nodeBuilder: (context, node) => Center(child: Text(node.data)),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Budi'), findsOneWidget);
      expect(find.text('Rina'), findsOneWidget);
      expect(find.text('Raka'), findsOneWidget);
      expect(find.text('Nadia'), findsOneWidget);
      expect(find.text('Fajar'), findsOneWidget);

      final budiCenter = tester.getCenter(find.text('Budi'));
      final rinaCenter = tester.getCenter(find.text('Rina'));
      final rakaCenter = tester.getCenter(find.text('Raka'));
      final fajarCenter = tester.getCenter(find.text('Fajar'));

      expect(rinaCenter.dy, closeTo(budiCenter.dy, 1.0));
      expect(rinaCenter.dx, greaterThan(budiCenter.dx));
      expect(rakaCenter.dy, greaterThan(budiCenter.dy));
      expect(fajarCenter.dx, greaterThan(rakaCenter.dx));

      controller.dispose();
    });

    test(
        'ByLayoutEngine centers single child directly below partner pair midpoint',
        () {
      const config = ByGraphConfig(
        direction: ByGraphDirection.vertical,
        edgeStyle: ByEdgeStyle.orthogonal,
        nodeWidth: 210,
        nodeHeight: 58,
        partnerSpacing: 24,
        horizontalSpacing: 36,
        verticalSpacing: 84,
      );
      const engine = ByLayoutEngine(config);

      final spouse = ByNode<String>(id: 'andi', data: 'Andi Kusuma');
      final child = ByNode<String>(id: 'bima', data: 'Bima Kusuma');
      final parent = ByNode<String>(
        id: 'sari',
        data: 'Sari Kusuma',
        isExpanded: true,
        partners: [spouse],
        children: [child],
      );

      engine.calculateLayout(parent);

      final pairCenterX = (parent.position.dx + spouse.position.dx + 210) / 2;
      final childCenterX = child.position.dx + 210 / 2;
      expect(childCenterX, closeTo(pairCenterX, 0.01));
    });

    testWidgets(
        'ByExpandPlacement.partnerMidpoint places expand button at partner connector midpoint and expands children',
        (tester) async {
      final spouse = ByNode<String>(id: 'mother', data: 'Mother');
      final child = ByNode<String>(id: 'target', data: 'Target');
      final father = ByNode<String>(
        id: 'father',
        data: 'Father',
        isExpanded: false,
        partners: [spouse],
        children: [child],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: father,
              config: const ByGraphConfig(
                direction: ByGraphDirection.vertical,
                edgeStyle: ByEdgeStyle.orthogonal,
                nodeWidth: 180,
                nodeHeight: 56,
                partnerSpacing: 24,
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
                  labelPosition: ByEdgeLabelPosition.aboveLine,
                ),
                ByEdge(sourceId: 'father', targetId: 'target'),
              ],
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final fatherCenter = tester.getCenter(find.text('Father'));
      final motherCenter = tester.getCenter(find.text('Mother'));
      final expandCenter = tester.getCenter(find.byIcon(Icons.add));

      final expectedMidX = (fatherCenter.dx + motherCenter.dx) / 2;
      expect(expandCenter.dx, closeTo(expectedMidX, 1.0));
      expect(expandCenter.dy, closeTo(fatherCenter.dy, 1.0));
      expect(find.text('Target'), findsNothing);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Target'), findsOneWidget);
      expect(find.byIcon(Icons.remove), findsOneWidget);
    });

    testWidgets(
        'ByExpandPlacement.nodeCorner (default) anchors expand button to primary node bottom edge in vertical mode',
        (tester) async {
      final spouse = ByNode<String>(id: 'mother', data: 'Mother');
      final child = ByNode<String>(id: 'target', data: 'Target');
      final father = ByNode<String>(
        id: 'father',
        data: 'Father',
        partners: [spouse],
        children: [child],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: father,
              config: const ByGraphConfig(
                direction: ByGraphDirection.vertical,
                nodeWidth: 180,
                nodeHeight: 56,
                partnerSpacing: 24,
              ),
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final fatherCenter = tester.getCenter(find.text('Father'));
      final expandCenter = tester.getCenter(find.byIcon(Icons.add));

      expect(expandCenter.dx, closeTo(fatherCenter.dx, 1.0));
      expect(expandCenter.dy, closeTo(fatherCenter.dy + 28, 1.0));
    });

    testWidgets(
        'ByExpandPlacement.partnerMidpoint falls back to nodeCorner when node has no visible partners',
        (tester) async {
      final child = ByNode<String>(id: 'c1', data: 'Child');
      final root = ByNode<String>(
        id: 'root',
        data: 'Solo Parent',
        children: [child],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              config: const ByGraphConfig(
                direction: ByGraphDirection.vertical,
                nodeWidth: 180,
                nodeHeight: 56,
              ),
              expandIconConfig: const ByExpandIconConfig(
                placement: ByExpandPlacement.partnerMidpoint,
              ),
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final rootCenter = tester.getCenter(find.text('Solo Parent'));
      final expandCenter = tester.getCenter(find.byIcon(Icons.add));

      expect(expandCenter.dx, closeTo(rootCenter.dx, 1.0));
      expect(expandCenter.dy, closeTo(rootCenter.dy + 28, 1.0));
    });

    testWidgets(
        'renders edge labels with ByEdgeLabelPosition and labelOffset without errors',
        (tester) async {
      final root = ByNode<String>(
        id: 'root',
        data: 'Root',
        isExpanded: true,
        children: [
          ByNode<String>(id: 'c1', data: 'Child 1'),
          ByNode<String>(id: 'c2', data: 'Child 2'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ByNodeGraph<String>(
              rootNode: root,
              config: const ByGraphConfig(
                edgeLabelPosition: ByEdgeLabelPosition.belowLine,
                edgeLabelLineGap: 8.0,
              ),
              edges: const [
                ByEdge(
                  sourceId: 'root',
                  targetId: 'c1',
                  label: 'Above',
                  labelPosition: ByEdgeLabelPosition.aboveLine,
                  labelOffset: Offset(4, -2),
                ),
                ByEdge(
                  sourceId: 'root',
                  targetId: 'c2',
                  label: 'Default Below',
                ),
              ],
              nodeBuilder: (context, node) => Center(child: Text(node.data)),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Root'), findsOneWidget);
      expect(find.text('Child 1'), findsOneWidget);
      expect(find.text('Child 2'), findsOneWidget);
    });
  });
}
