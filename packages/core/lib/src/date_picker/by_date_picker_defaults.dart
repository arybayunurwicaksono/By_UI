// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'by_date_picker_style.dart';

/// Sensible default geometries, depth-blur parameters, and theme tokens for [ByDatePicker].
abstract final class ByDatePickerDefaults {
  /// Default modal width cap in logical pixels.
  static const double defaultMaxWidth = 340.0;

  /// Default height of the radial dual-axis wheel viewport.
  static const double defaultWheelViewportHeight = 236.0;

  /// Default vertical spacing between consecutive radial wheel items.
  static const double defaultItemExtent = 42.0;

  /// Default radial curve radius in logical pixels.
  static const double defaultWheelCurveRadius = 150.0;

  /// Default maximum Gaussian blur sigma at edge items (`|d| >= 3`).
  static const double defaultMaxBlurSigma = 8.5;

  /// Default minimum opacity for edge items (`|d| >= 3`).
  static const double defaultMinEdgeOpacity = 0.25;

  /// Default horizontal/vertical axis-lock threshold in logical pixels.
  static const double defaultAxisLockThreshold = 10.0;

  /// Default modal corner radius.
  static final BorderRadius defaultBorderRadius = BorderRadius.circular(24.0);

  /// Default accent color (Cyan / Indigo).
  static const Color defaultAccentColor = Color(0xFF06B6D4);

  /// Resolves [ByDatePickerStyle] adapted to the active [Theme] brightness.
  static ByDatePickerStyle resolveStyle(
    BuildContext context, {
    ByDatePickerStyle? override,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ByDatePickerStyle(
      backgroundColor: override?.backgroundColor ??
          (isDark ? const Color(0xFF0F172A) : const Color(0xFFFFFFFF)),
      surfaceColor: override?.surfaceColor ??
          (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
      borderColor: override?.borderColor ??
          (isDark
              ? Colors.white.withValues(alpha: 0.14)
              : const Color(0xFFE2E8F0)),
      accentColor: override?.accentColor ?? defaultAccentColor,
      pointerColor:
          override?.pointerColor ?? override?.accentColor ?? defaultAccentColor,
      activeTextStyle: override?.activeTextStyle ??
          TextStyle(
            fontSize: 28.0,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A),
          ),
      inactiveTextStyle: override?.inactiveTextStyle ??
          TextStyle(
            fontSize: 24.0,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
          ),
      contextTextStyle: override?.contextTextStyle ??
          TextStyle(
            fontSize: 20.0,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A),
          ),
      ghostTextStyle: override?.ghostTextStyle ??
          TextStyle(
            fontSize: 13.0,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
            color: isDark
                ? Colors.white.withValues(alpha: 0.24)
                : Colors.black.withValues(alpha: 0.24),
          ),
      mutedTextColor: override?.mutedTextColor ??
          (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
      borderRadius: override?.borderRadius ?? defaultBorderRadius,
    );
  }
}
