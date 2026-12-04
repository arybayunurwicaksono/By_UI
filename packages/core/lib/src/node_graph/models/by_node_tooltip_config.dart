// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Configuration for the node-tap tooltip surface in [ByNodeGraph].
class ByNodeTooltipConfig {
  /// Optional background color override.
  ///
  /// When `null`, adapts automatically to light/dark [Theme.of(context)].
  final Color? backgroundColor;

  /// Corner radius of the tooltip container. Defaults to `12.0`.
  final BorderRadius borderRadius;

  /// Optional custom border around the tooltip container.
  final Border? border;

  /// Inner padding around custom tooltip content.
  final EdgeInsetsGeometry padding;

  /// Positional offset relative to the anchored node.
  final Offset offset;

  /// Maximum width constraint for the tooltip container. Defaults to `260.0`.
  final double maxWidth;

  /// Whether tapping outside the tooltip/node dismisses the active tooltip.
  final bool dismissOnTapOutside;

  /// Entrance/exit animation duration for the tooltip.
  final Duration animationDuration;

  /// Creates a [ByNodeTooltipConfig].
  const ByNodeTooltipConfig({
    this.backgroundColor,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.border,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.offset = const Offset(0, -10),
    this.maxWidth = 260.0,
    this.dismissOnTapOutside = true,
    this.animationDuration = const Duration(milliseconds: 180),
  });
}
