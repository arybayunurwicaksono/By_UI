// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../dynamic_border/by_dynamic_border.dart';

/// Placement strategy for the expand/collapse button in [ByNodeGraph].
enum ByExpandPlacement {
  /// Anchored to the primary node's corner (horizontal) or bottom-center edge (vertical).
  nodeCorner,

  /// Anchored at the midpoint of the connector line between the primary node
  /// and its visible partner(s). Falls back to [nodeCorner] when the node has
  /// no visible partners.
  partnerMidpoint,
}

/// Configuration for the expand/collapse corner button and one-shot radar pulse.
class ByExpandIconConfig {
  /// Global toggle to show or hide the expand/collapse button. Defaults to `true`.
  final bool enabled;

  /// Hides the button when a node has no children. Defaults to `true`.
  final bool hideWhenNoChildren;

  /// Diameter of the circular button. Defaults to `24.0`.
  final double size;

  /// Offset from the top-right corner of the node. Defaults to `Offset(8, -8)`.
  final Offset offset;

  /// Button fill color and default radar pulse color.
  final Color backgroundColor;

  /// Icon color for expand/collapse glyphs.
  final Color iconColor;

  /// Icon displayed when the node is collapsed. Defaults to [Icons.add].
  final IconData expandIcon;

  /// Icon displayed when the node is expanded. Defaults to [Icons.remove].
  final IconData collapseIcon;

  /// Enables the one-shot pop + radar shadow animation on tap. Defaults to `true`.
  final bool enablePulse;

  /// Optional custom color for the radar wave (defaults to [backgroundColor]).
  final Color? pulseColor;

  /// Duration of one radar pulse cycle. Defaults to `450ms`.
  final Duration pulseDuration;

  /// Peak scale of the button pop animation. Defaults to `1.25`.
  final double buttonPopScale;

  /// Peak scale of the expanding radar wave. Defaults to `2.4`.
  final double radarMaxScale;

  /// Custom traveling beam colors for the circular loading dynamic border.
  final List<Color>? loadingPulseColors;

  /// Custom gradient for the circular loading dynamic border beam.
  final Gradient? loadingPulseGradient;

  /// Stroke width of the rotating dynamic border during loading. Defaults to `2.5`.
  final double loadingBorderWidth;

  /// Duration of one perimeter circuit for the loading border. Defaults to `1400ms`.
  final Duration loadingPulseDuration;

  /// Whether outer glow/shadow is enabled on the loading border. Defaults to `true`.
  final bool enableLoadingPulseGlow;

  /// Optional custom [ByDynamicBorder] configuration for the loading state.
  final ByDynamicBorder? loadingPulseConfig;

  /// Placement strategy for the expand/collapse button. Defaults to [ByExpandPlacement.nodeCorner].
  final ByExpandPlacement placement;

  /// Creates a [ByExpandIconConfig].
  const ByExpandIconConfig({
    this.enabled = true,
    this.hideWhenNoChildren = true,
    this.size = 24.0,
    this.offset = const Offset(8, -8),
    this.backgroundColor = const Color(0xFFF5B800),
    this.iconColor = Colors.black87,
    this.expandIcon = Icons.add,
    this.collapseIcon = Icons.remove,
    this.enablePulse = true,
    this.pulseColor,
    this.pulseDuration = const Duration(milliseconds: 450),
    this.buttonPopScale = 1.25,
    this.radarMaxScale = 2.4,
    this.loadingPulseColors,
    this.loadingPulseGradient,
    this.loadingBorderWidth = 2.5,
    this.loadingPulseDuration = const Duration(milliseconds: 1400),
    this.enableLoadingPulseGlow = true,
    this.loadingPulseConfig,
    this.placement = ByExpandPlacement.nodeCorner,
  });
}
