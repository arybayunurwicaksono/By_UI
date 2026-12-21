// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Encapsulates visual and motion styling tokens for [ByTextField].
class ByTextFieldStyle {
  /// Background surface color in resting state.
  final Color? backgroundColor;

  /// Background surface color when hovered on desktop/web.
  final Color? hoverBackgroundColor;

  /// Border stroke color in resting state.
  final Color? borderColor;

  /// Border stroke color when hovered.
  final Color? hoverBorderColor;

  /// Border stroke color when focused.
  final Color? focusedBorderColor;

  /// Border stroke color while typing or validating. Falls back to [focusedBorderColor].
  final Color? typingBorderColor;

  /// Border stroke color when validation succeeds.
  final Color? validBorderColor;

  /// Border stroke color when validation fails.
  final Color? errorBorderColor;

  /// Input text color.
  final Color? textColor;

  /// Placeholder hint text color.
  final Color? hintColor;

  /// Label text color.
  final Color? labelColor;

  /// Caret/cursor color.
  final Color? cursorColor;

  /// Resting border stroke width in logical pixels.
  final double? borderWidth;

  /// Focused/active state border stroke width in logical pixels.
  final double? focusedBorderWidth;

  /// Corner radius of the input container.
  final BorderRadius? borderRadius;

  /// Inner content padding around the text input and prefix/suffix.
  final EdgeInsetsGeometry? padding;

  /// Typography style for input text.
  final TextStyle? textStyle;

  /// Typography style for the label.
  final TextStyle? labelStyle;

  /// Gaussian blur sigma for glassmorphic variant.
  final double? blurSigma;

  /// Gradient colors for the one-shot pulse when the field gains focus.
  final List<Color>? focusPulseColors;

  /// Gradient colors for the slow continuous pulse while typing.
  final List<Color>? typingPulseColors;

  /// Gradient colors for the one-shot pulse when validation succeeds.
  final List<Color>? validPulseColors;

  /// Gradient colors for the one-shot pulse when validation fails.
  final List<Color>? errorPulseColors;

  /// Background color for the suffix error [ByTooltip].
  final Color? tooltipBackgroundColor;

  /// Text color for the suffix error [ByTooltip].
  final Color? tooltipTextColor;

  /// Border color for the suffix error [ByTooltip].
  final Color? tooltipBorderColor;

  const ByTextFieldStyle({
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.borderColor,
    this.hoverBorderColor,
    this.focusedBorderColor,
    this.typingBorderColor,
    this.validBorderColor,
    this.errorBorderColor,
    this.textColor,
    this.hintColor,
    this.labelColor,
    this.cursorColor,
    this.borderWidth,
    this.focusedBorderWidth,
    this.borderRadius,
    this.padding,
    this.textStyle,
    this.labelStyle,
    this.blurSigma,
    this.focusPulseColors,
    this.typingPulseColors,
    this.validPulseColors,
    this.errorPulseColors,
    this.tooltipBackgroundColor,
    this.tooltipTextColor,
    this.tooltipBorderColor,
  });

  /// Creates a copy of this style with overridden fields.
  ByTextFieldStyle copyWith({
    Color? backgroundColor,
    Color? hoverBackgroundColor,
    Color? borderColor,
    Color? hoverBorderColor,
    Color? focusedBorderColor,
    Color? typingBorderColor,
    Color? validBorderColor,
    Color? errorBorderColor,
    Color? textColor,
    Color? hintColor,
    Color? labelColor,
    Color? cursorColor,
    double? borderWidth,
    double? focusedBorderWidth,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? padding,
    TextStyle? textStyle,
    TextStyle? labelStyle,
    double? blurSigma,
    List<Color>? focusPulseColors,
    List<Color>? typingPulseColors,
    List<Color>? validPulseColors,
    List<Color>? errorPulseColors,
    Color? tooltipBackgroundColor,
    Color? tooltipTextColor,
    Color? tooltipBorderColor,
  }) {
    return ByTextFieldStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      hoverBackgroundColor: hoverBackgroundColor ?? this.hoverBackgroundColor,
      borderColor: borderColor ?? this.borderColor,
      hoverBorderColor: hoverBorderColor ?? this.hoverBorderColor,
      focusedBorderColor: focusedBorderColor ?? this.focusedBorderColor,
      typingBorderColor: typingBorderColor ?? this.typingBorderColor,
      validBorderColor: validBorderColor ?? this.validBorderColor,
      errorBorderColor: errorBorderColor ?? this.errorBorderColor,
      textColor: textColor ?? this.textColor,
      hintColor: hintColor ?? this.hintColor,
      labelColor: labelColor ?? this.labelColor,
      cursorColor: cursorColor ?? this.cursorColor,
      borderWidth: borderWidth ?? this.borderWidth,
      focusedBorderWidth: focusedBorderWidth ?? this.focusedBorderWidth,
      borderRadius: borderRadius ?? this.borderRadius,
      padding: padding ?? this.padding,
      textStyle: textStyle ?? this.textStyle,
      labelStyle: labelStyle ?? this.labelStyle,
      blurSigma: blurSigma ?? this.blurSigma,
      focusPulseColors: focusPulseColors ?? this.focusPulseColors,
      typingPulseColors: typingPulseColors ?? this.typingPulseColors,
      validPulseColors: validPulseColors ?? this.validPulseColors,
      errorPulseColors: errorPulseColors ?? this.errorPulseColors,
      tooltipBackgroundColor:
          tooltipBackgroundColor ?? this.tooltipBackgroundColor,
      tooltipTextColor: tooltipTextColor ?? this.tooltipTextColor,
      tooltipBorderColor: tooltipBorderColor ?? this.tooltipBorderColor,
    );
  }
}
