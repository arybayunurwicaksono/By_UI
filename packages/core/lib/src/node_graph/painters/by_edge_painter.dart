import 'dart:math' as math;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../models/by_edge.dart';
import '../models/by_graph_config.dart';

/// Paints hierarchy Bezier curves (with arrowheads and optional labels)
/// and dashed lateral connections between active nodes in [ByNodeGraph].
class ByEdgePainter extends CustomPainter {
  /// List of edges to render when both endpoints are visible.
  final List<ByEdge> edges;

  /// Current target positions keyed by node ID.
  final Map<String, Offset> nodePositions;

  /// Previous positions keyed by node ID for smooth transition interpolation.
  final Map<String, Offset> previousPositions;

  /// Interpolation progress from `0.0` to `1.0`.
  final double animationProgress;

  /// Graph layout geometry configuration.
  final ByGraphConfig config;

  /// Color for hierarchy edge strokes and arrowheads.
  final Color hierarchyColor;

  /// Color for dashed lateral edge strokes.
  final Color lateralColor;

  /// Background fill color for edge label pills.
  final Color labelBackgroundColor;

  /// Text color for edge labels.
  final Color labelTextColor;

  /// Border color for edge label pills.
  final Color labelBorderColor;

  /// Keys (`sourceId->targetId`) of edges along the currently focused path.
  final Set<String> focusedEdgeKeys;

  /// Highlight color for edges along the currently focused path.
  final Color? focusedEdgeColor;

  /// Stroke width for edges along the currently focused path. Defaults to `2.6`.
  final double focusedEdgeWidth;

  /// Visible partner/spouse node IDs keyed by primary node ID.
  final Map<String, List<String>> partnerLinks;

  /// Creates a [ByEdgePainter].
  const ByEdgePainter({
    required this.edges,
    required this.nodePositions,
    required this.previousPositions,
    required this.animationProgress,
    required this.config,
    required this.hierarchyColor,
    required this.lateralColor,
    required this.labelBackgroundColor,
    required this.labelTextColor,
    required this.labelBorderColor,
    this.focusedEdgeKeys = const {},
    this.focusedEdgeColor,
    this.focusedEdgeWidth = 2.6,
    this.partnerLinks = const {},
  });

  Offset? _interpolatedPosition(String id) {
    final target = nodePositions[id];
    if (target == null) return null;
    final prev = previousPositions[id];
    if (prev == null || animationProgress >= 1.0) return target;
    return Offset.lerp(prev, target, animationProgress) ?? target;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final hierarchyPaint = Paint()
      ..color = hierarchyColor
      ..strokeWidth = config.hierarchyEdgeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final arrowPaint = Paint()
      ..color = hierarchyColor
      ..style = PaintingStyle.fill;

    final lateralPaint = Paint()
      ..color = lateralColor
      ..strokeWidth = config.lateralEdgeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Color? activeFocusColor =
        focusedEdgeKeys.isNotEmpty ? focusedEdgeColor : null;
    final focusedStrokePaint = activeFocusColor != null
        ? (Paint()
          ..color = activeFocusColor
          ..strokeWidth = focusedEdgeWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round)
        : null;
    final focusedArrowPaint = activeFocusColor != null
        ? (Paint()
          ..color = activeFocusColor
          ..style = PaintingStyle.fill)
        : null;

    final focusedEdges = <ByEdge>[];

    _drawPartnerConnectors(canvas, hierarchyPaint);

    for (final edge in edges) {
      final sourcePos = _interpolatedPosition(edge.sourceId);
      final targetPos = _interpolatedPosition(edge.targetId);
      if (sourcePos == null || targetPos == null) continue;

      final edgeKey = '${edge.sourceId}->${edge.targetId}';
      if (activeFocusColor != null &&
          edge.type == ByEdgeType.hierarchy &&
          focusedEdgeKeys.contains(edgeKey)) {
        focusedEdges.add(edge);
        continue;
      }

      if (edge.type == ByEdgeType.hierarchy) {
        _drawHierarchyEdge(
          canvas: canvas,
          sourceId: edge.sourceId,
          sourcePos: sourcePos,
          targetPos: targetPos,
          label: edge.label,
          labelPosition: edge.labelPosition ?? config.edgeLabelPosition,
          labelOffset: edge.labelOffset,
          strokePaint: hierarchyPaint,
          arrowPaint: arrowPaint,
        );
      } else {
        _drawLateralEdge(
          canvas: canvas,
          sourcePos: sourcePos,
          targetPos: targetPos,
          label: edge.label,
          labelPosition: edge.labelPosition ?? config.edgeLabelPosition,
          labelOffset: edge.labelOffset,
          strokePaint: lateralPaint,
        );
      }
    }

    if (focusedStrokePaint != null && focusedArrowPaint != null) {
      for (final edge in focusedEdges) {
        final sourcePos = _interpolatedPosition(edge.sourceId);
        final targetPos = _interpolatedPosition(edge.targetId);
        if (sourcePos == null || targetPos == null) continue;
        _drawHierarchyEdge(
          canvas: canvas,
          sourceId: edge.sourceId,
          sourcePos: sourcePos,
          targetPos: targetPos,
          label: edge.label,
          labelPosition: edge.labelPosition ?? config.edgeLabelPosition,
          labelOffset: edge.labelOffset,
          strokePaint: focusedStrokePaint,
          arrowPaint: focusedArrowPaint,
          accentLabelColor: activeFocusColor,
        );
      }
    }
  }

  void _drawPartnerConnectors(Canvas canvas, Paint strokePaint) {
    if (partnerLinks.isEmpty) return;
    final bool isVertical = config.direction == ByGraphDirection.vertical;

    for (final entry in partnerLinks.entries) {
      final primaryPos = _interpolatedPosition(entry.key);
      if (primaryPos == null) continue;

      Offset prevPos = primaryPos;
      for (final partnerId in entry.value) {
        final partnerPos = _interpolatedPosition(partnerId);
        if (partnerPos == null) continue;
        if (isVertical) {
          final start = Offset(
            prevPos.dx + config.nodeWidth,
            prevPos.dy + (config.nodeHeight / 2),
          );
          final end = Offset(
            partnerPos.dx,
            partnerPos.dy + (config.nodeHeight / 2),
          );
          canvas.drawLine(start, end, strokePaint);
        } else {
          final start = Offset(
            prevPos.dx + (config.nodeWidth / 2),
            prevPos.dy + config.nodeHeight,
          );
          final end = Offset(
            partnerPos.dx + (config.nodeWidth / 2),
            partnerPos.dy,
          );
          canvas.drawLine(start, end, strokePaint);
        }
        prevPos = partnerPos;
      }
    }
  }

  Offset _hierarchyStartAnchor(String sourceId, Offset sourcePos) {
    final bool isVertical = config.direction == ByGraphDirection.vertical;
    final partners = partnerLinks[sourceId];
    if (config.centerChildrenOnPartnerPair &&
        partners != null &&
        partners.isNotEmpty) {
      final lastPartnerPos = _interpolatedPosition(partners.last);
      if (lastPartnerPos != null) {
        if (isVertical) {
          return Offset(
            (sourcePos.dx + lastPartnerPos.dx + config.nodeWidth) / 2,
            sourcePos.dy + (config.nodeHeight / 2),
          );
        }
        return Offset(
          sourcePos.dx + (config.nodeWidth / 2),
          (sourcePos.dy + lastPartnerPos.dy + config.nodeHeight) / 2,
        );
      }
    }

    if (isVertical) {
      return Offset(
        sourcePos.dx + (config.nodeWidth / 2),
        sourcePos.dy + config.nodeHeight,
      );
    }
    return Offset(
      sourcePos.dx + config.nodeWidth,
      sourcePos.dy + (config.nodeHeight / 2),
    );
  }

  void _drawHierarchyEdge({
    required Canvas canvas,
    required String sourceId,
    required Offset sourcePos,
    required Offset targetPos,
    required String? label,
    ByEdgeLabelPosition labelPosition = ByEdgeLabelPosition.onLine,
    Offset labelOffset = Offset.zero,
    required Paint strokePaint,
    required Paint arrowPaint,
    Color? accentLabelColor,
  }) {
    final bool isVertical = config.direction == ByGraphDirection.vertical;
    final Offset start = _hierarchyStartAnchor(sourceId, sourcePos);
    final Offset end = isVertical
        ? Offset(targetPos.dx + (config.nodeWidth / 2), targetPos.dy)
        : Offset(targetPos.dx, targetPos.dy + (config.nodeHeight / 2));

    if (config.edgeStyle == ByEdgeStyle.orthogonal) {
      final Path path;
      final Offset arrowFrom;
      final Offset labelPos;

      if (isVertical) {
        final double busY =
            (sourcePos.dy + config.nodeHeight + targetPos.dy) / 2;
        path = Path()
          ..moveTo(start.dx, start.dy)
          ..lineTo(start.dx, busY)
          ..lineTo(end.dx, busY)
          ..lineTo(end.dx, end.dy);
        arrowFrom = Offset(end.dx, busY);
        labelPos = Offset(end.dx, (busY + end.dy) / 2);
      } else {
        final double busX =
            (sourcePos.dx + config.nodeWidth + targetPos.dx) / 2;
        path = Path()
          ..moveTo(start.dx, start.dy)
          ..lineTo(busX, start.dy)
          ..lineTo(busX, end.dy)
          ..lineTo(end.dx, end.dy);
        arrowFrom = Offset(busX, end.dy);
        labelPos = Offset((busX + end.dx) / 2, end.dy);
      }

      canvas.drawPath(path, strokePaint);
      if (config.showEdgeArrows) {
        _drawArrowHead(canvas, arrowFrom, end, arrowPaint);
      }
      if (label != null && label.isNotEmpty) {
        _drawLabelPill(
          canvas,
          labelPos,
          label,
          labelPosition: labelPosition,
          labelOffset: labelOffset,
          accentColor: accentLabelColor,
        );
      }
      return;
    }

    final Offset ctrl1;
    final Offset ctrl2;

    if (isVertical) {
      final dy = (end.dy - start.dy).abs() * 0.5;
      ctrl1 = Offset(start.dx, start.dy + dy);
      ctrl2 = Offset(end.dx, end.dy - dy);
    } else {
      final dx = (end.dx - start.dx).abs() * 0.5;
      ctrl1 = Offset(start.dx + dx, start.dy);
      ctrl2 = Offset(end.dx - dx, end.dy);
    }

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(ctrl1.dx, ctrl1.dy, ctrl2.dx, ctrl2.dy, end.dx, end.dy);

    canvas.drawPath(path, strokePaint);
    if (config.showEdgeArrows) {
      _drawArrowHead(canvas, ctrl2, end, arrowPaint);
    }

    if (label != null && label.isNotEmpty) {
      final mid = _cubicBezierPoint(0.5, start, ctrl1, ctrl2, end);
      _drawLabelPill(
        canvas,
        mid,
        label,
        labelPosition: labelPosition,
        labelOffset: labelOffset,
        accentColor: accentLabelColor,
      );
    }
  }

  void _drawLateralEdge({
    required Canvas canvas,
    required Offset sourcePos,
    required Offset targetPos,
    required String? label,
    ByEdgeLabelPosition labelPosition = ByEdgeLabelPosition.onLine,
    Offset labelOffset = Offset.zero,
    required Paint strokePaint,
  }) {
    final bool isVertical = config.direction == ByGraphDirection.vertical;
    final Offset start;
    final Offset end;

    if (isVertical) {
      final bool sourceLeft = sourcePos.dx <= targetPos.dx;
      start = Offset(
        sourceLeft ? sourcePos.dx + config.nodeWidth : sourcePos.dx,
        sourcePos.dy + (config.nodeHeight / 2),
      );
      end = Offset(
        sourceLeft ? targetPos.dx : targetPos.dx + config.nodeWidth,
        targetPos.dy + (config.nodeHeight / 2),
      );
    } else {
      final bool sourceAbove = sourcePos.dy <= targetPos.dy;
      start = Offset(
        sourcePos.dx + (config.nodeWidth / 2),
        sourceAbove ? sourcePos.dy + config.nodeHeight : sourcePos.dy,
      );
      end = Offset(
        targetPos.dx + (config.nodeWidth / 2),
        sourceAbove ? targetPos.dy : targetPos.dy + config.nodeHeight,
      );
    }

    const double dashLength = 5.0;
    const double gapLength = 4.0;
    final totalVector = end - start;
    final distance = totalVector.distance;
    if (distance <= 0) return;

    final direction = totalVector / distance;
    double covered = 0;
    while (covered < distance) {
      final segEnd = math.min(covered + dashLength, distance);
      canvas.drawLine(
        start + (direction * covered),
        start + (direction * segEnd),
        strokePaint,
      );
      covered += dashLength + gapLength;
    }

    if (label != null && label.isNotEmpty) {
      final mid = Offset.lerp(start, end, 0.5)!;
      _drawLabelPill(
        canvas,
        mid,
        label,
        labelPosition: labelPosition,
        labelOffset: labelOffset,
      );
    }
  }

  void _drawArrowHead(
    Canvas canvas,
    Offset from,
    Offset tip,
    Paint paint,
  ) {
    final angle = math.atan2(tip.dy - from.dy, tip.dx - from.dx);
    final double arrowSize = config.edgeArrowSize;
    const double arrowAngle = math.pi / 6;

    final p1 = Offset(
      tip.dx - arrowSize * math.cos(angle - arrowAngle),
      tip.dy - arrowSize * math.sin(angle - arrowAngle),
    );
    final p2 = Offset(
      tip.dx - arrowSize * math.cos(angle + arrowAngle),
      tip.dy - arrowSize * math.sin(angle + arrowAngle),
    );

    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..close();

    canvas.drawPath(path, paint);
  }

  Offset _cubicBezierPoint(
    double t,
    Offset p0,
    Offset p1,
    Offset p2,
    Offset p3,
  ) {
    final u = 1.0 - t;
    final tt = t * t;
    final uu = u * u;
    final uuu = uu * u;
    final ttt = tt * t;

    return (p0 * uuu) + (p1 * (3 * uu * t)) + (p2 * (3 * u * tt)) + (p3 * ttt);
  }

  void _drawLabelPill(
    Canvas canvas,
    Offset center,
    String text, {
    ByEdgeLabelPosition labelPosition = ByEdgeLabelPosition.onLine,
    Offset labelOffset = Offset.zero,
    Color? accentColor,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: accentColor ?? labelTextColor,
          fontSize: 10,
          fontWeight: accentColor != null ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final double pillHeight = textPainter.height + 6;
    final double verticalShift = switch (labelPosition) {
      ByEdgeLabelPosition.onLine => 0.0,
      ByEdgeLabelPosition.aboveLine =>
        -((pillHeight / 2) + config.edgeLabelLineGap),
      ByEdgeLabelPosition.belowLine =>
        (pillHeight / 2) + config.edgeLabelLineGap,
    };
    final Offset effectiveCenter =
        center + Offset(0, verticalShift) + labelOffset;

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: effectiveCenter,
        width: textPainter.width + 12,
        height: pillHeight,
      ),
      const Radius.circular(8),
    );

    canvas.drawRRect(
      rect,
      Paint()..color = labelBackgroundColor,
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = accentColor ?? labelBorderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = accentColor != null ? 1.4 : 1.0,
    );

    textPainter.paint(
      canvas,
      Offset(
        effectiveCenter.dx - (textPainter.width / 2),
        effectiveCenter.dy - (textPainter.height / 2),
      ),
    );
  }

  @override
  bool shouldRepaint(covariant ByEdgePainter oldDelegate) {
    return oldDelegate.edges != edges ||
        oldDelegate.nodePositions != nodePositions ||
        oldDelegate.previousPositions != previousPositions ||
        oldDelegate.animationProgress != animationProgress ||
        oldDelegate.config != config ||
        oldDelegate.hierarchyColor != hierarchyColor ||
        oldDelegate.lateralColor != lateralColor ||
        oldDelegate.labelBackgroundColor != labelBackgroundColor ||
        oldDelegate.labelTextColor != labelTextColor ||
        oldDelegate.labelBorderColor != labelBorderColor ||
        oldDelegate.focusedEdgeKeys != focusedEdgeKeys ||
        oldDelegate.focusedEdgeColor != focusedEdgeColor ||
        oldDelegate.focusedEdgeWidth != focusedEdgeWidth ||
        oldDelegate.partnerLinks != partnerLinks;
  }
}
