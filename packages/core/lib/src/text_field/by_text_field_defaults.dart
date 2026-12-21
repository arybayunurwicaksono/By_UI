// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'by_text_field_enums.dart';
import 'by_text_field_style.dart';

/// Sensible default geometries, durations, curves, and theme tokens for [ByTextField].
abstract final class ByTextFieldDefaults {
  /// Default minimum height for a given [ByTextFieldSize].
  static double heightFor(ByTextFieldSize size) {
    return switch (size) {
      ByTextFieldSize.small => 38.0,
      ByTextFieldSize.medium => 48.0,
      ByTextFieldSize.large => 56.0,
    };
  }

  /// Default corner radius for a given [ByTextFieldSize].
  static BorderRadius borderRadiusFor(ByTextFieldSize size) {
    return switch (size) {
      ByTextFieldSize.small => BorderRadius.circular(10.0),
      ByTextFieldSize.medium => BorderRadius.circular(12.0),
      ByTextFieldSize.large => BorderRadius.circular(14.0),
    };
  }

  /// Default inner content padding for a given [ByTextFieldSize].
  static EdgeInsetsGeometry paddingFor(ByTextFieldSize size) {
    return switch (size) {
      ByTextFieldSize.small =>
        const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      ByTextFieldSize.medium =>
        const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      ByTextFieldSize.large =>
        const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
    };
  }

  /// Default icon size for prefix/suffix icons for a given [ByTextFieldSize].
  static double iconSizeFor(ByTextFieldSize size) {
    return switch (size) {
      ByTextFieldSize.small => 17.0,
      ByTextFieldSize.medium => 20.0,
      ByTextFieldSize.large => 22.0,
    };
  }

  /// Default input text style for a given [ByTextFieldSize].
  static TextStyle textStyleFor(ByTextFieldSize size) {
    return switch (size) {
      ByTextFieldSize.small => const TextStyle(fontSize: 13.0, height: 1.35),
      ByTextFieldSize.medium => const TextStyle(fontSize: 14.5, height: 1.4),
      ByTextFieldSize.large => const TextStyle(fontSize: 16.0, height: 1.4),
    };
  }

  /// Default label text style for a given [ByTextFieldSize].
  static TextStyle labelStyleFor(ByTextFieldSize size) {
    return switch (size) {
      ByTextFieldSize.small =>
        const TextStyle(fontSize: 12.0, fontWeight: FontWeight.w500),
      ByTextFieldSize.medium =>
        const TextStyle(fontSize: 13.0, fontWeight: FontWeight.w500),
      ByTextFieldSize.large =>
        const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500),
    };
  }

  /// Default border stroke width in logical pixels.
  static const double defaultBorderWidth = 1.5;

  /// Default focused/state border stroke width in logical pixels.
  static const double defaultFocusedBorderWidth = 1.8;

  /// Default pulse border stroke width in logical pixels.
  static const double defaultPulseWidth = 2.0;

  /// Default debounce duration after the user stops typing.
  static const Duration defaultDebounceDuration = Duration(milliseconds: 1200);

  /// Default slow continuous pulse duration while typing.
  static const Duration defaultTypingPulseDuration =
      Duration(milliseconds: 3200);

  /// Default one-shot pulse duration when validation passes or fails.
  static const Duration defaultResultPulseDuration =
      Duration(milliseconds: 900);

  /// Default kinetic motion duration (shake/tilt or scalePop).
  static const Duration defaultMotionDuration = Duration(milliseconds: 420);

  /// Default accent / focus color.
  static const Color defaultFocusColor = Color(0xFF06B6D4); // Cyan 500

  /// Default valid / success color.
  static const Color defaultValidColor = Color(0xFF22C55E); // Green 500

  /// Default error / invalid color.
  static const Color defaultErrorColor = Color(0xFFEF4444); // Red 500

  /// Default slow continuous pulse gradient colors (Cyan).
  static const List<Color> defaultTypingPulseColors = [
    Color(0xFF06B6D4), // Cyan 500
    Color(0xFF38BDF8), // Sky Cyan 400
  ];

  /// Default green pulse colors on valid state.
  static const List<Color> defaultValidPulseColors = [
    Color(0xFF4ADE80), // Green 400
    Color(0xFF10B981), // Emerald 500
  ];

  /// Default red pulse colors on error state.
  static const List<Color> defaultErrorPulseColors = [
    Color(0xFFF87171), // Red 400
    Color(0xFFEF4444), // Red 500
  ];

  /// Resolves default [ByTextFieldStyle] adapted to current theme brightness.
  static ByTextFieldStyle resolveStyle(
    BuildContext context, {
    required ByTextFieldVariant variant,
    required ByTextFieldSize size,
    ByTextFieldStyle? override,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color baseFill = switch (variant) {
      ByTextFieldVariant.filled =>
        isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
      ByTextFieldVariant.outline => Colors.transparent,
      ByTextFieldVariant.glass => isDark
          ? Colors.white.withValues(alpha: 0.07)
          : Colors.white.withValues(alpha: 0.65),
      ByTextFieldVariant.ghost => Colors.transparent,
    };

    final Color baseBorder = switch (variant) {
      ByTextFieldVariant.ghost => Colors.transparent,
      ByTextFieldVariant.glass => isDark
          ? Colors.white.withValues(alpha: 0.16)
          : Colors.black.withValues(alpha: 0.12),
      _ =>
        isDark ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFCBD5E1),
    };

    final Color hoverBorder =
        isDark ? Colors.white.withValues(alpha: 0.34) : const Color(0xFF94A3B8);

    final Color textColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
    final Color hintColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color labelColor =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);

    return ByTextFieldStyle(
      backgroundColor: override?.backgroundColor ?? baseFill,
      hoverBackgroundColor: override?.hoverBackgroundColor ??
          (variant == ByTextFieldVariant.ghost
              ? (isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.04))
              : baseFill),
      borderColor: override?.borderColor ?? baseBorder,
      hoverBorderColor: override?.hoverBorderColor ?? hoverBorder,
      focusedBorderColor: override?.focusedBorderColor ?? defaultFocusColor,
      typingBorderColor: override?.typingBorderColor ??
          override?.focusedBorderColor ??
          defaultFocusColor,
      validBorderColor: override?.validBorderColor ?? defaultValidColor,
      errorBorderColor: override?.errorBorderColor ?? defaultErrorColor,
      textColor: override?.textColor ?? textColor,
      hintColor: override?.hintColor ?? hintColor,
      labelColor: override?.labelColor ?? labelColor,
      cursorColor: override?.cursorColor ?? defaultFocusColor,
      borderWidth: override?.borderWidth ?? defaultBorderWidth,
      focusedBorderWidth:
          override?.focusedBorderWidth ?? defaultFocusedBorderWidth,
      borderRadius: override?.borderRadius ?? borderRadiusFor(size),
      padding: override?.padding ?? paddingFor(size),
      textStyle: override?.textStyle ?? textStyleFor(size),
      labelStyle: override?.labelStyle ?? labelStyleFor(size),
      blurSigma: override?.blurSigma ??
          (variant == ByTextFieldVariant.glass ? 14.0 : 0.0),
      focusPulseColors: override?.focusPulseColors ??
          const [defaultFocusColor, Color(0xFF38BDF8)],
      typingPulseColors:
          override?.typingPulseColors ?? defaultTypingPulseColors,
      validPulseColors: override?.validPulseColors ?? defaultValidPulseColors,
      errorPulseColors: override?.errorPulseColors ?? defaultErrorPulseColors,
      tooltipBackgroundColor: override?.tooltipBackgroundColor ??
          (isDark ? const Color(0xFF1E1B24) : const Color(0xFFFEF2F2)),
      tooltipTextColor: override?.tooltipTextColor ??
          (isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C)),
      tooltipBorderColor: override?.tooltipBorderColor ??
          defaultErrorColor.withValues(alpha: 0.45),
    );
  }
}
