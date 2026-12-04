// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Visual type of a [ByGraphLegendItem].
enum ByGraphLegendItemType {
  /// Solid horizontal line indicator.
  line,

  /// Dashed horizontal line indicator.
  dashedLine,

  /// Rounded pill/badge indicator with text or icon.
  badge,

  /// Fully custom child widget provided by the developer.
  custom,
}

/// Individual entry rendered inside the [ByNodeGraph] legend overlay.
class ByGraphLegendItem {
  /// Rendering variant for this legend item.
  final ByGraphLegendItemType type;

  /// Descriptive text label for preset variants.
  final String? label;

  /// Optional per-item label [TextStyle] overriding [ByGraphLegendConfig.textStyle].
  final TextStyle? labelStyle;

  /// Primary color for line stroke or badge foreground/tint.
  final Color? color;

  /// Stroke width for [ByGraphLegendItemType.line] and [ByGraphLegendItemType.dashedLine].
  final double strokeWidth;

  /// Horizontal width of the line indicator in logical pixels.
  final double lineWidth;

  /// Length of each dash segment for [ByGraphLegendItemType.dashedLine].
  final double dashWidth;

  /// Gap between dash segments for [ByGraphLegendItemType.dashedLine].
  final double dashGap;

  /// Optional short text inside [ByGraphLegendItemType.badge] (e.g. `'%'`).
  final String? text;

  /// Optional icon inside [ByGraphLegendItemType.badge].
  final IconData? icon;

  /// Optional fill color for [ByGraphLegendItemType.badge].
  ///
  /// When `null`, defaults to a soft tinted version of [color].
  final Color? backgroundColor;

  /// Custom widget for [ByGraphLegendItemType.custom].
  final Widget? child;

  const ByGraphLegendItem._({
    required this.type,
    this.label,
    this.labelStyle,
    this.color,
    this.strokeWidth = 2.5,
    this.lineWidth = 22.0,
    this.dashWidth = 5.0,
    this.dashGap = 3.0,
    this.text,
    this.icon,
    this.backgroundColor,
    this.child,
  });

  /// Creates a solid line legend item (e.g. for direct hierarchy connections).
  const ByGraphLegendItem.line({
    required String label,
    required Color color,
    double strokeWidth = 2.5,
    double lineWidth = 22.0,
    TextStyle? labelStyle,
  }) : this._(
          type: ByGraphLegendItemType.line,
          label: label,
          color: color,
          strokeWidth: strokeWidth,
          lineWidth: lineWidth,
          labelStyle: labelStyle,
        );

  /// Creates a dashed line legend item (e.g. for lateral correlation edges).
  const ByGraphLegendItem.dashedLine({
    required String label,
    required Color color,
    double strokeWidth = 2.5,
    double lineWidth = 22.0,
    double dashWidth = 5.0,
    double dashGap = 3.0,
    TextStyle? labelStyle,
  }) : this._(
          type: ByGraphLegendItemType.dashedLine,
          label: label,
          color: color,
          strokeWidth: strokeWidth,
          lineWidth: lineWidth,
          dashWidth: dashWidth,
          dashGap: dashGap,
          labelStyle: labelStyle,
        );

  /// Creates a tinted pill/badge legend item (e.g. `'%'` probability badges).
  const ByGraphLegendItem.badge({
    required String label,
    required Color color,
    String? text,
    IconData? icon,
    Color? backgroundColor,
    TextStyle? labelStyle,
  }) : this._(
          type: ByGraphLegendItemType.badge,
          label: label,
          color: color,
          text: text,
          icon: icon,
          backgroundColor: backgroundColor,
          labelStyle: labelStyle,
        );

  /// Creates a fully custom legend row widget.
  ///
  /// Inherits [ByGraphLegendConfig.textStyle] via [DefaultTextStyle].
  const ByGraphLegendItem.custom({
    required Widget child,
  }) : this._(
          type: ByGraphLegendItemType.custom,
          child: child,
        );
}

/// Configuration for the collapsible legend overlay on [ByNodeGraph].
class ByGraphLegendConfig {
  /// Whether the legend overlay is enabled. Defaults to `true`.
  final bool enabled;

  /// List of legend items rendered vertically inside the legend card.
  final List<ByGraphLegendItem> items;

  /// Alignment of the legend card within the graph viewport.
  ///
  /// Defaults to [Alignment.topLeft].
  final AlignmentGeometry alignment;

  /// Padding from the viewport edges. Defaults to `EdgeInsets.all(12)`.
  final EdgeInsets padding;

  /// Whether the legend starts expanded on mount. Defaults to `true`.
  final bool initiallyExpanded;

  /// Optional override background color for the legend card.
  final Color? backgroundColor;

  /// Optional override border color for the legend card.
  final Color? borderColor;

  /// Global [TextStyle] applied to all legend items.
  final TextStyle? textStyle;

  /// Corner radius of the legend card. Defaults to `14.0`.
  final double borderRadius;

  /// Maximum width of the legend card in logical pixels. Defaults to `280.0`.
  final double maxWidth;

  /// Vertical spacing between legend items in logical pixels. Defaults to `8.0`.
  final double itemSpacing;

  /// Optional builder for completely custom legend card content.
  final WidgetBuilder? customBuilder;

  /// Creates a [ByGraphLegendConfig].
  const ByGraphLegendConfig({
    this.enabled = true,
    this.items = const [],
    this.alignment = Alignment.topLeft,
    this.padding = const EdgeInsets.all(12),
    this.initiallyExpanded = true,
    this.backgroundColor,
    this.borderColor,
    this.textStyle,
    this.borderRadius = 14.0,
    this.maxWidth = 280.0,
    this.itemSpacing = 8.0,
    this.customBuilder,
  });
}
