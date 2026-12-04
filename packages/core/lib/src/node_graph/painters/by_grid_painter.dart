// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Paints an infinite, viewport-synced square grid behind [ByNodeGraph].
///
/// Listens directly to [transformationController] so pan and zoom stay
/// synchronized across arbitrary negative and positive coordinates in O(viewport).
class ByGridPainter extends CustomPainter {
  /// Viewport transformation controller from [InteractiveViewer].
  final TransformationController transformationController;

  /// Base spacing between grid lines in world coordinates.
  final double spacing;

  /// Color of the grid lines.
  final Color color;

  /// Stroke width of the grid lines.
  final double strokeWidth;

  /// Creates a [ByGridPainter].
  ByGridPainter({
    required this.transformationController,
    required this.spacing,
    required this.color,
    this.strokeWidth = 1.0,
  }) : super(repaint: transformationController);

  @override
  void paint(Canvas canvas, Size size) {
    if (spacing <= 0 || size.isEmpty) return;

    final matrix = transformationController.value;
    final double scale = matrix.getMaxScaleOnAxis().clamp(0.05, 10.0);
    final double scaledSpacing = spacing * scale;
    if (scaledSpacing < 4.0) return;

    final double offsetX = matrix.storage[12] % scaledSpacing;
    final double offsetY = matrix.storage[13] % scaledSpacing;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final double startX = offsetX > 0 ? offsetX - scaledSpacing : offsetX;
    for (double x = startX; x <= size.width; x += scaledSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    final double startY = offsetY > 0 ? offsetY - scaledSpacing : offsetY;
    for (double y = startY; y <= size.height; y += scaledSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant ByGridPainter oldDelegate) {
    return oldDelegate.transformationController != transformationController ||
        oldDelegate.spacing != spacing ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
