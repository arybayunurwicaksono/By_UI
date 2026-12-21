// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Visual styling tokens for [ByDatePicker].
class ByDatePickerStyle {
  /// Modal background color.
  final Color? backgroundColor;

  /// Secondary surface color used for segmented header and badges.
  final Color? surfaceColor;

  /// Modal outer border color.
  final Color? borderColor;

  /// Primary accent color for active tab indicator, confirm button, and highlights.
  final Color? accentColor;

  /// Color of the static center-left pointer (`→`).
  final Color? pointerColor;

  /// Typography for the focused item on the radial wheel.
  final TextStyle? activeTextStyle;

  /// Typography for non-focused items on the radial wheel.
  final TextStyle? inactiveTextStyle;

  /// Typography for the active context label on the right side (e.g. `DECEMBER`).
  final TextStyle? contextTextStyle;

  /// Typography for the ghost context labels above and below the active context.
  final TextStyle? ghostTextStyle;

  /// Muted secondary text color.
  final Color? mutedTextColor;

  /// Corner radius of the modal container.
  final BorderRadius? borderRadius;

  /// Optional gradient/solid colors for calendar cell & range selection pulses.
  final List<Color>? cellPulseColors;

  /// Duration of the one-shot calendar cell & range selection pulse.
  final Duration? cellPulseDuration;

  const ByDatePickerStyle({
    this.backgroundColor,
    this.surfaceColor,
    this.borderColor,
    this.accentColor,
    this.pointerColor,
    this.activeTextStyle,
    this.inactiveTextStyle,
    this.contextTextStyle,
    this.ghostTextStyle,
    this.mutedTextColor,
    this.borderRadius,
    this.cellPulseColors,
    this.cellPulseDuration,
  });

  /// Creates a copy of this style with overridden fields.
  ByDatePickerStyle copyWith({
    Color? backgroundColor,
    Color? surfaceColor,
    Color? borderColor,
    Color? accentColor,
    Color? pointerColor,
    TextStyle? activeTextStyle,
    TextStyle? inactiveTextStyle,
    TextStyle? contextTextStyle,
    TextStyle? ghostTextStyle,
    Color? mutedTextColor,
    BorderRadius? borderRadius,
    List<Color>? cellPulseColors,
    Duration? cellPulseDuration,
  }) {
    return ByDatePickerStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      borderColor: borderColor ?? this.borderColor,
      accentColor: accentColor ?? this.accentColor,
      pointerColor: pointerColor ?? this.pointerColor,
      activeTextStyle: activeTextStyle ?? this.activeTextStyle,
      inactiveTextStyle: inactiveTextStyle ?? this.inactiveTextStyle,
      contextTextStyle: contextTextStyle ?? this.contextTextStyle,
      ghostTextStyle: ghostTextStyle ?? this.ghostTextStyle,
      mutedTextColor: mutedTextColor ?? this.mutedTextColor,
      borderRadius: borderRadius ?? this.borderRadius,
      cellPulseColors: cellPulseColors ?? this.cellPulseColors,
      cellPulseDuration: cellPulseDuration ?? this.cellPulseDuration,
    );
  }
}
