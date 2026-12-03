import 'package:by_ui/by_ui.dart';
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
      final fitScale =
          controller.transformationController.value.storage[0];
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

      final zoomInCenter =
          tester.getCenter(find.byIcon(Icons.zoom_in_rounded));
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
      final zoomInCenter =
          tester.getCenter(find.byIcon(Icons.zoom_in_rounded));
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
  });
}
