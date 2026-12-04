// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Configuration for the floating canvas zoom/fit action panel on [ByNodeGraph].
class ByGraphControlsConfig {
  /// Whether the floating canvas controls are visible. Defaults to `true`.
  final bool enabled;

  /// Alignment of the controls panel within the graph viewport.
  ///
  /// Defaults to [Alignment.bottomLeft].
  final AlignmentGeometry alignment;

  /// Padding from the viewport edges. Defaults to `EdgeInsets.all(12)`.
  final EdgeInsets padding;

  /// Layout direction of the control buttons (`Axis.vertical` or `Axis.horizontal`).
  final Axis axis;

  /// Optional override background color for the controls container.
  final Color? backgroundColor;

  /// Optional override border color for the controls container and dividers.
  final Color? borderColor;

  /// Optional override icon color for the control buttons.
  final Color? iconColor;

  /// Corner radius of the controls container. Defaults to `12.0`.
  final double borderRadius;

  /// Square width and height of each control button. Defaults to `36.0`.
  final double buttonSize;

  /// Whether to include an additional Reset Zoom (1:1) button. Defaults to `false`.
  final bool showResetZoomButton;

  /// Whether to include a toggle button to expand/collapse the legend overlay
  /// when a legend is configured. Defaults to `true`.
  final bool showLegendToggleButton;

  /// Creates a [ByGraphControlsConfig].
  const ByGraphControlsConfig({
    this.enabled = true,
    this.alignment = Alignment.bottomLeft,
    this.padding = const EdgeInsets.all(12),
    this.axis = Axis.vertical,
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.borderRadius = 12.0,
    this.buttonSize = 36.0,
    this.showResetZoomButton = false,
    this.showLegendToggleButton = true,
  });
}
