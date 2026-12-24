// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../date_picker/by_date_picker_style.dart';

/// Visual styling tokens for [ByTimePicker].
class ByTimePickerStyle {
  /// Modal background color.
  final Color? backgroundColor;

  /// Secondary surface color used for segmented header, dial backdrop, and badges.
  final Color? surfaceColor;

  /// Modal outer border color.
  final Color? borderColor;

  /// Primary accent color for active tab indicator, dial hand, confirm button, and highlights.
  final Color? accentColor;

  /// Color of the static center-left pointer (`→`) on radial wheels.
  final Color? pointerColor;

  /// Typography for the focused item on the radial wheel.
  final TextStyle? activeTextStyle;

  /// Typography for non-focused items on the radial wheel.
  final TextStyle? inactiveTextStyle;

  /// Typography for the preview/context label.
  final TextStyle? contextTextStyle;

  /// Muted secondary text color.
  final Color? mutedTextColor;

  /// Corner radius of the modal container.
  final BorderRadius? borderRadius;

  /// Background color of the analog clock dial face.
  final Color? dialBackgroundColor;

  /// Subtle outer ring & tick color of the analog clock dial.
  final Color? dialRingColor;

  /// Color of the analog clock hand and center pivot.
  final Color? dialHandColor;

  /// Text color of the currently selected number on the analog clock dial.
  final Color? dialSelectedTextColor;

  /// Fill color of the range arc highlight on the analog clock dial.
  final Color? dialRangeArcColor;

  /// Optional gradient/solid colors for analog dial & range selection pulses.
  final List<Color>? dialPulseColors;

  /// Duration of the one-shot analog dial & range selection pulse.
  final Duration? dialPulseDuration;

  const ByTimePickerStyle({
    this.backgroundColor,
    this.surfaceColor,
    this.borderColor,
    this.accentColor,
    this.pointerColor,
    this.activeTextStyle,
    this.inactiveTextStyle,
    this.contextTextStyle,
    this.mutedTextColor,
    this.borderRadius,
    this.dialBackgroundColor,
    this.dialRingColor,
    this.dialHandColor,
    this.dialSelectedTextColor,
    this.dialRangeArcColor,
    this.dialPulseColors,
    this.dialPulseDuration,
  });

  /// Converts shared wheel tokens into a [ByDatePickerStyle] for [ByRadialWheel].
  ByDatePickerStyle toDatePickerStyle() {
    return ByDatePickerStyle(
      backgroundColor: backgroundColor,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      accentColor: accentColor,
      pointerColor: pointerColor,
      activeTextStyle: activeTextStyle,
      inactiveTextStyle: inactiveTextStyle,
      contextTextStyle: contextTextStyle,
      mutedTextColor: mutedTextColor,
      borderRadius: borderRadius,
    );
  }

  /// Creates a copy of this style with overridden fields.
  ByTimePickerStyle copyWith({
    Color? backgroundColor,
    Color? surfaceColor,
    Color? borderColor,
    Color? accentColor,
    Color? pointerColor,
    TextStyle? activeTextStyle,
    TextStyle? inactiveTextStyle,
    TextStyle? contextTextStyle,
    Color? mutedTextColor,
    BorderRadius? borderRadius,
    Color? dialBackgroundColor,
    Color? dialRingColor,
    Color? dialHandColor,
    Color? dialSelectedTextColor,
    Color? dialRangeArcColor,
    List<Color>? dialPulseColors,
    Duration? dialPulseDuration,
  }) {
    return ByTimePickerStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      borderColor: borderColor ?? this.borderColor,
      accentColor: accentColor ?? this.accentColor,
      pointerColor: pointerColor ?? this.pointerColor,
      activeTextStyle: activeTextStyle ?? this.activeTextStyle,
      inactiveTextStyle: inactiveTextStyle ?? this.inactiveTextStyle,
      contextTextStyle: contextTextStyle ?? this.contextTextStyle,
      mutedTextColor: mutedTextColor ?? this.mutedTextColor,
      borderRadius: borderRadius ?? this.borderRadius,
      dialBackgroundColor: dialBackgroundColor ?? this.dialBackgroundColor,
      dialRingColor: dialRingColor ?? this.dialRingColor,
      dialHandColor: dialHandColor ?? this.dialHandColor,
      dialSelectedTextColor:
          dialSelectedTextColor ?? this.dialSelectedTextColor,
      dialRangeArcColor: dialRangeArcColor ?? this.dialRangeArcColor,
      dialPulseColors: dialPulseColors ?? this.dialPulseColors,
      dialPulseDuration: dialPulseDuration ?? this.dialPulseDuration,
    );
  }
}
