import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../button/by_button.dart';
import '../button/by_button_enums.dart';
import '../dialog/by_dialog.dart';
import '../dynamic_border/by_dynamic_border.dart';
import '../tab_bar/by_tab_bar.dart';
import '../tooltip/by_popover_overlay.dart';
import 'by_calendar_view.dart';
import 'by_date_picker_defaults.dart';
import 'by_date_picker_enums.dart';
import 'by_date_picker_style.dart';
import 'by_radial_wheel.dart';

/// Quick shortcut preset item for [ByDatePicker].
class ByDateQuickPreset {
  /// Display label on the preset chip (e.g. `Today`, `Last 7 Days`).
  final String label;

  /// Resolves a single date relative to `today`.
  final DateTime Function(DateTime today)? resolveDate;

  /// Resolves a date range relative to `today`.
  final DateTimeRange Function(DateTime today)? resolveRange;

  const ByDateQuickPreset({
    required this.label,
    this.resolveDate,
    this.resolveRange,
  });
}

/// A futuristic, tactile Date Picker supporting 3-column radial (`multiWheel`),
/// guided 1-by-1 (`stepByStep`), and scrollable calendar (`calendar`) layouts,
/// Single & Range modes, relative date restrictions, quick presets, and
/// live inline callbacks.
class ByDatePicker extends StatefulWidget {
  /// Selection mode (`single` or `range`).
  final ByDatePickerMode mode;

  /// Initial presentation layout (`multiWheel`, `stepByStep`, or `calendar`).
  final ByDatePickerLayout layout;

  /// Whether the end-user can switch between wheel and calendar layouts inside the picker.
  ///
  /// Defaults to `true`.
  final bool allowLayoutSwitch;

  /// Initial selected date for [ByDatePickerMode.single].
  final DateTime? initialDate;

  /// Initial selected range for [ByDatePickerMode.range].
  final DateTimeRange? initialDateRange;

  /// Earliest selectable date. Defaults to `DateTime(1900, 1, 1)`.
  final DateTime? firstDate;

  /// Latest selectable date. Defaults to `DateTime(2100, 12, 31)`.
  final DateTime? lastDate;

  /// Disables all dates after today (`> today`). Defaults to `false`.
  final bool disableFutureDates;

  /// Disables all dates before today (`< today`). Defaults to `false`.
  final bool disablePastDates;

  /// Restricts selection to at most this duration in the past from today.
  final Duration? maxPastDuration;

  /// Restricts selection to at most this duration in the future from today.
  final Duration? maxFutureDuration;

  /// Optional custom predicate to disable specific dates (e.g. weekends/holidays).
  final bool Function(DateTime date)? selectableDayPredicate;

  /// Range validation behavior (`autoPush` or `hardClamp`).
  final ByDateRangeBehavior rangeBehavior;

  /// Whether to show the real-time duration badge in range mode.
  final bool showDurationBadge;

  /// Column ordering format (`dmy`, `mdy`, or `ymd`). Defaults to `ByDateFormatOrder.dmy`.
  final ByDateFormatOrder dateOrder;

  /// Horizontal arc curvature direction for wheel(s) (`right` `)`, `straight` `|`, or `left` `(`).
  final ByDateWheelCurveDirection curveDirection;

  /// Whether to display the value & weekday preview panel.
  ///
  /// When `null`, defaults to `true` in [ByDatePickerLayout.stepByStep] and
  /// `false` in [ByDatePickerLayout.multiWheel] / [ByDatePickerLayout.calendar].
  final bool? showPreview;

  /// Placement of the value & weekday preview panel (`right`, `left`, `top`, `bottom`).
  final ByDatePreviewPosition previewPosition;

  /// Scroll axis for [ByDatePickerLayout.calendar] (`Axis.horizontal` or `Axis.vertical`).
  final Axis calendarScrollDirection;

  /// First day of week in calendar mode (`DateTime.monday`..`DateTime.sunday`).
  final int firstDayOfWeek;

  /// Whether tapping a calendar day cell fires a one-shot `ByDynamicBorderLayer` pulse.
  final bool enableCellPulse;

  /// Optional gradient/solid colors for calendar cell & range pulses.
  final List<Color>? cellPulseColors;

  /// Duration for calendar cell & range pulses.
  final Duration? cellPulseDuration;

  /// Whether to display quick shortcut preset chips (e.g. `Today`, `Last 7 Days`).
  final bool showQuickPresets;

  /// Optional custom quick presets overriding the built-in defaults.
  final List<ByDateQuickPreset>? quickPresets;

  /// Whether progressive Gaussian depth blur is applied to off-center wheel items.
  final bool enableDepthBlur;

  /// Maximum blur sigma at edge items (`|d| >= 3`).
  final double maxBlurSigma;

  /// Minimum opacity for edge items (`|d| >= 3`).
  final double minEdgeOpacity;

  /// Radius of the radial arc in logical pixels.
  final double wheelCurveRadius;

  /// Whether to trigger light haptic feedback on focus ticks.
  final bool enableHaptics;

  /// Optional custom pointer widget replacing the default `→` icon.
  final Widget? pointerIcon;

  /// Styling overrides.
  final ByDatePickerStyle? style;

  /// Cancel button label.
  final String cancelText;

  /// Back button label (used in `stepByStep` mode after the first step).
  final String backText;

  /// Next button label (used in `stepByStep` mode before the final step).
  final String nextText;

  /// Confirm button label.
  final String confirmText;

  /// Live callback invoked immediately whenever the single date changes (useful inline).
  final ValueChanged<DateTime>? onDateChanged;

  /// Live callback invoked immediately whenever the date range changes (useful inline).
  final ValueChanged<DateTimeRange>? onRangeChanged;

  /// Whether this picker is embedded inside an external surface (e.g. `ByTooltip`).
  ///
  /// When `true`, omits the outer frame decoration to avoid double borders.
  final bool embedded;

  /// Callback invoked when the user confirms in single mode.
  final ValueChanged<DateTime>? onConfirmDate;

  /// Callback invoked when the user confirms in range mode.
  final ValueChanged<DateTimeRange>? onConfirmRange;

  /// Callback invoked when the user cancels.
  final VoidCallback? onCancel;

  const ByDatePicker({
    super.key,
    this.mode = ByDatePickerMode.single,
    this.layout = ByDatePickerLayout.multiWheel,
    this.allowLayoutSwitch = true,
    this.initialDate,
    this.initialDateRange,
    this.firstDate,
    this.lastDate,
    this.disableFutureDates = false,
    this.disablePastDates = false,
    this.maxPastDuration,
    this.maxFutureDuration,
    this.selectableDayPredicate,
    this.rangeBehavior = ByDateRangeBehavior.autoPush,
    this.showDurationBadge = true,
    this.dateOrder = ByDateFormatOrder.dmy,
    this.curveDirection = ByDateWheelCurveDirection.right,
    this.showPreview,
    this.previewPosition = ByDatePreviewPosition.right,
    this.calendarScrollDirection = Axis.horizontal,
    this.firstDayOfWeek = DateTime.monday,
    this.enableCellPulse = true,
    this.cellPulseColors,
    this.cellPulseDuration,
    this.showQuickPresets = false,
    this.quickPresets,
    this.enableDepthBlur = true,
    this.maxBlurSigma = ByDatePickerDefaults.defaultMaxBlurSigma,
    this.minEdgeOpacity = ByDatePickerDefaults.defaultMinEdgeOpacity,
    this.wheelCurveRadius = ByDatePickerDefaults.defaultWheelCurveRadius,
    this.enableHaptics = true,
    this.pointerIcon,
    this.style,
    this.cancelText = 'Cancel',
    this.backText = 'Back',
    this.nextText = 'Next',
    this.confirmText = 'Confirm',
    this.embedded = false,
    this.onDateChanged,
    this.onRangeChanged,
    this.onConfirmDate,
    this.onConfirmRange,
    this.onCancel,
  });

  /// Opens [ByDatePicker] in [ByDatePickerMode.single] inside a [ByDialog] modal.
  static Future<DateTime?> show(
    BuildContext context, {
    ByDatePickerLayout layout = ByDatePickerLayout.multiWheel,
    bool allowLayoutSwitch = true,
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    bool disableFutureDates = false,
    bool disablePastDates = false,
    Duration? maxPastDuration,
    Duration? maxFutureDuration,
    bool Function(DateTime date)? selectableDayPredicate,
    ByDateFormatOrder dateOrder = ByDateFormatOrder.dmy,
    ByDateWheelCurveDirection curveDirection = ByDateWheelCurveDirection.right,
    bool? showPreview,
    ByDatePreviewPosition previewPosition = ByDatePreviewPosition.right,
    Axis calendarScrollDirection = Axis.horizontal,
    int firstDayOfWeek = DateTime.monday,
    bool enableCellPulse = true,
    List<Color>? cellPulseColors,
    Duration? cellPulseDuration,
    bool showQuickPresets = false,
    List<ByDateQuickPreset>? quickPresets,
    bool enableDepthBlur = true,
    double maxBlurSigma = ByDatePickerDefaults.defaultMaxBlurSigma,
    double minEdgeOpacity = ByDatePickerDefaults.defaultMinEdgeOpacity,
    double wheelCurveRadius = ByDatePickerDefaults.defaultWheelCurveRadius,
    bool enableHaptics = true,
    bool enableDynamicBorder = true,
    ByDynamicBorder? dynamicBorder,
    Widget? pointerIcon,
    ByDatePickerStyle? style,
    String cancelText = 'Cancel',
    String backText = 'Back',
    String nextText = 'Next',
    String confirmText = 'Confirm',
    bool barrierDismissible = true,
  }) {
    final resolvedStyle = ByDatePickerDefaults.resolveStyle(
      context,
      override: style,
    );
    final borderConfig = enableDynamicBorder
        ? (dynamicBorder ??
            ByDynamicBorder(
              enabled: true,
              colors: [
                resolvedStyle.accentColor!,
                const Color(0xFF38BDF8),
              ],
              width: 2.0,
              repeatCount: 1,
              autoStart: true,
            ))
        : null;

    return ByDialog.show<DateTime>(
      context,
      barrierDismissible: barrierDismissible,
      borderRadius: resolvedStyle.borderRadius,
      dynamicBorder: borderConfig,
      builder: (ctx) => ByDatePicker(
        mode: ByDatePickerMode.single,
        layout: layout,
        allowLayoutSwitch: allowLayoutSwitch,
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        disableFutureDates: disableFutureDates,
        disablePastDates: disablePastDates,
        maxPastDuration: maxPastDuration,
        maxFutureDuration: maxFutureDuration,
        selectableDayPredicate: selectableDayPredicate,
        dateOrder: dateOrder,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        calendarScrollDirection: calendarScrollDirection,
        firstDayOfWeek: firstDayOfWeek,
        enableCellPulse: enableCellPulse,
        cellPulseColors: cellPulseColors,
        cellPulseDuration: cellPulseDuration,
        showQuickPresets: showQuickPresets,
        quickPresets: quickPresets,
        enableDepthBlur: enableDepthBlur,
        maxBlurSigma: maxBlurSigma,
        minEdgeOpacity: minEdgeOpacity,
        wheelCurveRadius: wheelCurveRadius,
        enableHaptics: enableHaptics,
        pointerIcon: pointerIcon,
        style: resolvedStyle,
        cancelText: cancelText,
        backText: backText,
        nextText: nextText,
        confirmText: confirmText,
        onConfirmDate: (date) => Navigator.of(ctx).pop(date),
        onCancel: () => Navigator.of(ctx).pop(null),
      ),
    );
  }

  /// Opens [ByDatePicker] in [ByDatePickerMode.range] inside a [ByDialog] modal.
  static Future<DateTimeRange?> showRange(
    BuildContext context, {
    ByDatePickerLayout layout = ByDatePickerLayout.multiWheel,
    bool allowLayoutSwitch = true,
    DateTimeRange? initialDateRange,
    DateTime? firstDate,
    DateTime? lastDate,
    bool disableFutureDates = false,
    bool disablePastDates = false,
    Duration? maxPastDuration,
    Duration? maxFutureDuration,
    bool Function(DateTime date)? selectableDayPredicate,
    ByDateRangeBehavior rangeBehavior = ByDateRangeBehavior.autoPush,
    bool showDurationBadge = true,
    ByDateFormatOrder dateOrder = ByDateFormatOrder.dmy,
    ByDateWheelCurveDirection curveDirection = ByDateWheelCurveDirection.right,
    bool? showPreview,
    ByDatePreviewPosition previewPosition = ByDatePreviewPosition.right,
    Axis calendarScrollDirection = Axis.horizontal,
    int firstDayOfWeek = DateTime.monday,
    bool enableCellPulse = true,
    List<Color>? cellPulseColors,
    Duration? cellPulseDuration,
    bool showQuickPresets = false,
    List<ByDateQuickPreset>? quickPresets,
    bool enableDepthBlur = true,
    double maxBlurSigma = ByDatePickerDefaults.defaultMaxBlurSigma,
    double minEdgeOpacity = ByDatePickerDefaults.defaultMinEdgeOpacity,
    double wheelCurveRadius = ByDatePickerDefaults.defaultWheelCurveRadius,
    bool enableHaptics = true,
    bool enableDynamicBorder = true,
    ByDynamicBorder? dynamicBorder,
    Widget? pointerIcon,
    ByDatePickerStyle? style,
    String cancelText = 'Cancel',
    String backText = 'Back',
    String nextText = 'Next',
    String confirmText = 'Confirm',
    bool barrierDismissible = true,
  }) {
    final resolvedStyle = ByDatePickerDefaults.resolveStyle(
      context,
      override: style,
    );
    final borderConfig = enableDynamicBorder
        ? (dynamicBorder ??
            ByDynamicBorder(
              enabled: true,
              colors: [
                resolvedStyle.accentColor!,
                const Color(0xFF38BDF8),
              ],
              width: 2.0,
              repeatCount: 1,
              autoStart: true,
            ))
        : null;

    return ByDialog.show<DateTimeRange>(
      context,
      barrierDismissible: barrierDismissible,
      borderRadius: resolvedStyle.borderRadius,
      dynamicBorder: borderConfig,
      builder: (ctx) => ByDatePicker(
        mode: ByDatePickerMode.range,
        layout: layout,
        allowLayoutSwitch: allowLayoutSwitch,
        initialDateRange: initialDateRange,
        firstDate: firstDate,
        lastDate: lastDate,
        disableFutureDates: disableFutureDates,
        disablePastDates: disablePastDates,
        maxPastDuration: maxPastDuration,
        maxFutureDuration: maxFutureDuration,
        selectableDayPredicate: selectableDayPredicate,
        rangeBehavior: rangeBehavior,
        showDurationBadge: showDurationBadge,
        dateOrder: dateOrder,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        calendarScrollDirection: calendarScrollDirection,
        firstDayOfWeek: firstDayOfWeek,
        enableCellPulse: enableCellPulse,
        cellPulseColors: cellPulseColors,
        cellPulseDuration: cellPulseDuration,
        showQuickPresets: showQuickPresets,
        quickPresets: quickPresets,
        enableDepthBlur: enableDepthBlur,
        maxBlurSigma: maxBlurSigma,
        minEdgeOpacity: minEdgeOpacity,
        wheelCurveRadius: wheelCurveRadius,
        enableHaptics: enableHaptics,
        pointerIcon: pointerIcon,
        style: resolvedStyle,
        cancelText: cancelText,
        backText: backText,
        nextText: nextText,
        confirmText: confirmText,
        onConfirmRange: (range) => Navigator.of(ctx).pop(range),
        onCancel: () => Navigator.of(ctx).pop(null),
      ),
    );
  }

  /// Opens [ByDatePicker] in [ByDatePickerMode.single] anchored to [anchorContext]
  /// as a target-anchored tooltip/popover, falling back to [show] when vertical
  /// viewport space is too tight.
  static Future<DateTime?> showPopover(
    BuildContext anchorContext, {
    ByDatePickerLayout layout = ByDatePickerLayout.multiWheel,
    bool allowLayoutSwitch = true,
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    bool disableFutureDates = false,
    bool disablePastDates = false,
    Duration? maxPastDuration,
    Duration? maxFutureDuration,
    bool Function(DateTime date)? selectableDayPredicate,
    ByDateFormatOrder dateOrder = ByDateFormatOrder.dmy,
    ByDateWheelCurveDirection curveDirection = ByDateWheelCurveDirection.right,
    bool? showPreview,
    ByDatePreviewPosition previewPosition = ByDatePreviewPosition.right,
    Axis calendarScrollDirection = Axis.horizontal,
    int firstDayOfWeek = DateTime.monday,
    bool enableCellPulse = true,
    List<Color>? cellPulseColors,
    Duration? cellPulseDuration,
    bool showQuickPresets = false,
    List<ByDateQuickPreset>? quickPresets,
    bool enableDepthBlur = true,
    double maxBlurSigma = ByDatePickerDefaults.defaultMaxBlurSigma,
    double minEdgeOpacity = ByDatePickerDefaults.defaultMinEdgeOpacity,
    double wheelCurveRadius = ByDatePickerDefaults.defaultWheelCurveRadius,
    bool enableHaptics = true,
    bool enableDynamicBorder = true,
    ByDynamicBorder? dynamicBorder,
    Widget? pointerIcon,
    ByDatePickerStyle? style,
    String cancelText = 'Cancel',
    String backText = 'Back',
    String nextText = 'Next',
    String confirmText = 'Confirm',
    Offset offset = const Offset(0, 8),
    bool barrierDismissible = true,
    bool fallbackToDialogOnTightSpace = true,
  }) {
    final resolvedStyle = ByDatePickerDefaults.resolveStyle(
      anchorContext,
      override: style,
    );
    final borderConfig = enableDynamicBorder
        ? (dynamicBorder ??
            ByDynamicBorder(
              enabled: true,
              colors: [
                resolvedStyle.accentColor!,
                const Color(0xFF38BDF8),
              ],
              width: 2.0,
              repeatCount: 1,
              autoStart: true,
            ))
        : null;

    return ByPopoverOverlay.show<DateTime>(
      anchorContext,
      width: ByDatePickerDefaults.defaultMaxWidth,
      estimatedHeight: 420.0,
      offset: offset,
      backgroundColor: resolvedStyle.backgroundColor,
      borderColor: resolvedStyle.borderColor,
      borderRadius: resolvedStyle.borderRadius,
      dynamicBorder: borderConfig,
      barrierDismissible: barrierDismissible,
      fallbackToDialogOnTightSpace: fallbackToDialogOnTightSpace,
      onFallbackToDialog: () => show(
        anchorContext,
        layout: layout,
        allowLayoutSwitch: allowLayoutSwitch,
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        disableFutureDates: disableFutureDates,
        disablePastDates: disablePastDates,
        maxPastDuration: maxPastDuration,
        maxFutureDuration: maxFutureDuration,
        selectableDayPredicate: selectableDayPredicate,
        dateOrder: dateOrder,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        calendarScrollDirection: calendarScrollDirection,
        firstDayOfWeek: firstDayOfWeek,
        enableCellPulse: enableCellPulse,
        cellPulseColors: cellPulseColors,
        cellPulseDuration: cellPulseDuration,
        showQuickPresets: showQuickPresets,
        quickPresets: quickPresets,
        enableDepthBlur: enableDepthBlur,
        maxBlurSigma: maxBlurSigma,
        minEdgeOpacity: minEdgeOpacity,
        wheelCurveRadius: wheelCurveRadius,
        enableHaptics: enableHaptics,
        enableDynamicBorder: enableDynamicBorder,
        dynamicBorder: dynamicBorder,
        pointerIcon: pointerIcon,
        style: style,
        cancelText: cancelText,
        backText: backText,
        nextText: nextText,
        confirmText: confirmText,
        barrierDismissible: barrierDismissible,
      ),
      builder: (_, close) => ByDatePicker(
        mode: ByDatePickerMode.single,
        layout: layout,
        allowLayoutSwitch: allowLayoutSwitch,
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        disableFutureDates: disableFutureDates,
        disablePastDates: disablePastDates,
        maxPastDuration: maxPastDuration,
        maxFutureDuration: maxFutureDuration,
        selectableDayPredicate: selectableDayPredicate,
        dateOrder: dateOrder,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        calendarScrollDirection: calendarScrollDirection,
        firstDayOfWeek: firstDayOfWeek,
        enableCellPulse: enableCellPulse,
        cellPulseColors: cellPulseColors,
        cellPulseDuration: cellPulseDuration,
        showQuickPresets: showQuickPresets,
        quickPresets: quickPresets,
        enableDepthBlur: enableDepthBlur,
        maxBlurSigma: maxBlurSigma,
        minEdgeOpacity: minEdgeOpacity,
        wheelCurveRadius: wheelCurveRadius,
        enableHaptics: enableHaptics,
        pointerIcon: pointerIcon,
        style: resolvedStyle,
        cancelText: cancelText,
        backText: backText,
        nextText: nextText,
        confirmText: confirmText,
        embedded: true,
        onConfirmDate: close,
        onCancel: () => close(null),
      ),
    );
  }

  /// Opens [ByDatePicker] in [ByDatePickerMode.range] anchored to [anchorContext]
  /// as a target-anchored tooltip/popover, falling back to [showRange] when
  /// vertical viewport space is too tight.
  static Future<DateTimeRange?> showRangePopover(
    BuildContext anchorContext, {
    ByDatePickerLayout layout = ByDatePickerLayout.multiWheel,
    bool allowLayoutSwitch = true,
    DateTimeRange? initialDateRange,
    DateTime? firstDate,
    DateTime? lastDate,
    bool disableFutureDates = false,
    bool disablePastDates = false,
    Duration? maxPastDuration,
    Duration? maxFutureDuration,
    bool Function(DateTime date)? selectableDayPredicate,
    ByDateRangeBehavior rangeBehavior = ByDateRangeBehavior.autoPush,
    bool showDurationBadge = true,
    ByDateFormatOrder dateOrder = ByDateFormatOrder.dmy,
    ByDateWheelCurveDirection curveDirection = ByDateWheelCurveDirection.right,
    bool? showPreview,
    ByDatePreviewPosition previewPosition = ByDatePreviewPosition.right,
    Axis calendarScrollDirection = Axis.horizontal,
    int firstDayOfWeek = DateTime.monday,
    bool enableCellPulse = true,
    List<Color>? cellPulseColors,
    Duration? cellPulseDuration,
    bool showQuickPresets = false,
    List<ByDateQuickPreset>? quickPresets,
    bool enableDepthBlur = true,
    double maxBlurSigma = ByDatePickerDefaults.defaultMaxBlurSigma,
    double minEdgeOpacity = ByDatePickerDefaults.defaultMinEdgeOpacity,
    double wheelCurveRadius = ByDatePickerDefaults.defaultWheelCurveRadius,
    bool enableHaptics = true,
    bool enableDynamicBorder = true,
    ByDynamicBorder? dynamicBorder,
    Widget? pointerIcon,
    ByDatePickerStyle? style,
    String cancelText = 'Cancel',
    String backText = 'Back',
    String nextText = 'Next',
    String confirmText = 'Confirm',
    Offset offset = const Offset(0, 8),
    bool barrierDismissible = true,
    bool fallbackToDialogOnTightSpace = true,
  }) {
    final resolvedStyle = ByDatePickerDefaults.resolveStyle(
      anchorContext,
      override: style,
    );
    final borderConfig = enableDynamicBorder
        ? (dynamicBorder ??
            ByDynamicBorder(
              enabled: true,
              colors: [
                resolvedStyle.accentColor!,
                const Color(0xFF38BDF8),
              ],
              width: 2.0,
              repeatCount: 1,
              autoStart: true,
            ))
        : null;

    return ByPopoverOverlay.show<DateTimeRange>(
      anchorContext,
      width: ByDatePickerDefaults.defaultMaxWidth,
      estimatedHeight: 450.0,
      offset: offset,
      backgroundColor: resolvedStyle.backgroundColor,
      borderColor: resolvedStyle.borderColor,
      borderRadius: resolvedStyle.borderRadius,
      dynamicBorder: borderConfig,
      barrierDismissible: barrierDismissible,
      fallbackToDialogOnTightSpace: fallbackToDialogOnTightSpace,
      onFallbackToDialog: () => showRange(
        anchorContext,
        layout: layout,
        allowLayoutSwitch: allowLayoutSwitch,
        initialDateRange: initialDateRange,
        firstDate: firstDate,
        lastDate: lastDate,
        disableFutureDates: disableFutureDates,
        disablePastDates: disablePastDates,
        maxPastDuration: maxPastDuration,
        maxFutureDuration: maxFutureDuration,
        selectableDayPredicate: selectableDayPredicate,
        rangeBehavior: rangeBehavior,
        showDurationBadge: showDurationBadge,
        dateOrder: dateOrder,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        calendarScrollDirection: calendarScrollDirection,
        firstDayOfWeek: firstDayOfWeek,
        enableCellPulse: enableCellPulse,
        cellPulseColors: cellPulseColors,
        cellPulseDuration: cellPulseDuration,
        showQuickPresets: showQuickPresets,
        quickPresets: quickPresets,
        enableDepthBlur: enableDepthBlur,
        maxBlurSigma: maxBlurSigma,
        minEdgeOpacity: minEdgeOpacity,
        wheelCurveRadius: wheelCurveRadius,
        enableHaptics: enableHaptics,
        enableDynamicBorder: enableDynamicBorder,
        dynamicBorder: dynamicBorder,
        pointerIcon: pointerIcon,
        style: style,
        cancelText: cancelText,
        backText: backText,
        nextText: nextText,
        confirmText: confirmText,
        barrierDismissible: barrierDismissible,
      ),
      builder: (_, close) => ByDatePicker(
        mode: ByDatePickerMode.range,
        layout: layout,
        allowLayoutSwitch: allowLayoutSwitch,
        initialDateRange: initialDateRange,
        firstDate: firstDate,
        lastDate: lastDate,
        disableFutureDates: disableFutureDates,
        disablePastDates: disablePastDates,
        maxPastDuration: maxPastDuration,
        maxFutureDuration: maxFutureDuration,
        selectableDayPredicate: selectableDayPredicate,
        rangeBehavior: rangeBehavior,
        showDurationBadge: showDurationBadge,
        dateOrder: dateOrder,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        calendarScrollDirection: calendarScrollDirection,
        firstDayOfWeek: firstDayOfWeek,
        enableCellPulse: enableCellPulse,
        cellPulseColors: cellPulseColors,
        cellPulseDuration: cellPulseDuration,
        showQuickPresets: showQuickPresets,
        quickPresets: quickPresets,
        enableDepthBlur: enableDepthBlur,
        maxBlurSigma: maxBlurSigma,
        minEdgeOpacity: minEdgeOpacity,
        wheelCurveRadius: wheelCurveRadius,
        enableHaptics: enableHaptics,
        pointerIcon: pointerIcon,
        style: resolvedStyle,
        cancelText: cancelText,
        backText: backText,
        nextText: nextText,
        confirmText: confirmText,
        embedded: true,
        onConfirmRange: close,
        onCancel: () => close(null),
      ),
    );
  }

  @override
  State<ByDatePicker> createState() => _ByDatePickerState();
}

class _ByDatePickerState extends State<ByDatePicker> {
  static const List<String> _shortMonthNames = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  static const List<String> _weekdayNames = [
    'MONDAY',
    'TUESDAY',
    'WEDNESDAY',
    'THURSDAY',
    'FRIDAY',
    'SATURDAY',
    'SUNDAY',
  ];

  late DateTime _firstDate;
  late DateTime _lastDate;
  late DateTime _startDate;
  late DateTime _endDate;
  late ByDatePickerLayout _activeLayout;
  late ByDatePickerLayout _preferredWheelLayout;

  /// `0` = Start (or Single), `1` = End.
  int _activeRangeTab = 0;

  /// Current step index (`0..2`) in [ByDatePickerLayout.stepByStep].
  int _currentStep = 0;
  int _stepSlideDirection = 1;

  /// Tracks which wheel column is currently held/scrolled in `multiWheel`.
  ByDateUnit? _heldUnit;

  /// Incremented when a quick preset is tapped so calendar always jumps to target month.
  int _calendarNavEpoch = 0;

  @override
  void initState() {
    super.initState();
    _activeLayout = widget.layout;
    _preferredWheelLayout = widget.layout == ByDatePickerLayout.stepByStep
        ? ByDatePickerLayout.stepByStep
        : ByDatePickerLayout.multiWheel;

    _recomputeBounds();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (widget.mode == ByDatePickerMode.range) {
      final initialRange = widget.initialDateRange ??
          DateTimeRange(
            start: _clampToBounds(today),
            end: _clampToBounds(today.add(const Duration(days: 5))),
          );
      _startDate = _clampToBounds(initialRange.start);
      _endDate = _clampToBounds(initialRange.end);
      if (_endDate.isBefore(_startDate)) {
        _endDate = _startDate;
      }
    } else {
      _startDate = _clampToBounds(widget.initialDate ?? today);
      _endDate = _startDate;
    }
  }

  void _recomputeBounds() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime minD = _dateOnly(widget.firstDate ?? DateTime(1900, 1, 1));
    DateTime maxD = _dateOnly(widget.lastDate ?? DateTime(2100, 12, 31));

    if (widget.disablePastDates && today.isAfter(minD)) {
      minD = today;
    }
    if (widget.maxPastDuration != null) {
      final limit = _dateOnly(today.subtract(widget.maxPastDuration!));
      if (limit.isAfter(minD)) minD = limit;
    }

    if (widget.disableFutureDates && today.isBefore(maxD)) {
      maxD = today;
    }
    if (widget.maxFutureDuration != null) {
      final limit = _dateOnly(today.add(widget.maxFutureDuration!));
      if (limit.isBefore(maxD)) maxD = limit;
    }

    if (maxD.isBefore(minD)) {
      maxD = minD;
    }
    _firstDate = minD;
    _lastDate = maxD;
  }

  bool get _effectiveShowPreview =>
      widget.showPreview ?? (_activeLayout == ByDatePickerLayout.stepByStep);

  DateTime get _activeDate =>
      (widget.mode == ByDatePickerMode.range && _activeRangeTab == 1)
          ? _endDate
          : _startDate;

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime _clampToBounds(DateTime d) {
    final clean = _dateOnly(d);
    if (clean.isBefore(_firstDate)) return _firstDate;
    if (clean.isAfter(_lastDate)) return _lastDate;
    return clean;
  }

  bool _isDateValid(DateTime d) {
    final clean = _dateOnly(d);
    if (clean.isBefore(_firstDate) || clean.isAfter(_lastDate)) return false;
    if (widget.selectableDayPredicate != null &&
        !widget.selectableDayPredicate!(clean)) {
      return false;
    }
    return true;
  }

  int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  DateTime _buildCandidateDate(int year, int month, int day) {
    final clampedYear = year.clamp(_firstDate.year, _lastDate.year);
    final clampedMonth = month.clamp(1, 12);
    final maxDay = _daysInMonth(clampedYear, clampedMonth);
    final clampedDay = day.clamp(1, maxDay);
    return _clampToBounds(DateTime(clampedYear, clampedMonth, clampedDay));
  }

  DateTime _candidateForUnitIndex(ByDateUnit unit, int index) {
    final current = _activeDate;
    return switch (unit) {
      ByDateUnit.day => _buildCandidateDate(
          current.year,
          current.month,
          index + 1,
        ),
      ByDateUnit.month => _buildCandidateDate(
          current.year,
          index + 1,
          current.day,
        ),
      ByDateUnit.year => _buildCandidateDate(
          _firstDate.year + index,
          current.month,
          current.day,
        ),
    };
  }

  void _emitLiveChange() {
    if (widget.mode == ByDatePickerMode.range) {
      widget.onRangeChanged?.call(
        DateTimeRange(start: _startDate, end: _endDate),
      );
    } else {
      widget.onDateChanged?.call(_startDate);
    }
  }

  bool _onWillChangeUnitIndex(ByDateUnit unit, int nextIndex) {
    if (widget.mode != ByDatePickerMode.range ||
        widget.rangeBehavior != ByDateRangeBehavior.hardClamp) {
      return true;
    }

    final candidate = _candidateForUnitIndex(unit, nextIndex);
    if (_activeRangeTab == 0 && candidate.isAfter(_endDate)) {
      return false;
    }
    if (_activeRangeTab == 1 && candidate.isBefore(_startDate)) {
      return false;
    }
    return true;
  }

  void _applySelectedDate(DateTime candidate) {
    final clean = _clampToBounds(candidate);
    if (widget.mode == ByDatePickerMode.range &&
        widget.rangeBehavior == ByDateRangeBehavior.hardClamp) {
      if (_activeRangeTab == 0 && clean.isAfter(_endDate)) return;
      if (_activeRangeTab == 1 && clean.isBefore(_startDate)) return;
    }

    setState(() {
      if (widget.mode == ByDatePickerMode.single) {
        _startDate = clean;
        _endDate = clean;
      } else if (_activeRangeTab == 0) {
        _startDate = clean;
        if (widget.rangeBehavior == ByDateRangeBehavior.autoPush &&
            _startDate.isAfter(_endDate)) {
          _endDate = _startDate;
        }
        // In calendar mode, after picking Start, advance focus smoothly to End tab.
        if (_activeLayout == ByDatePickerLayout.calendar) {
          _activeRangeTab = 1;
        }
      } else {
        _endDate = clean;
        if (widget.rangeBehavior == ByDateRangeBehavior.autoPush &&
            _endDate.isBefore(_startDate)) {
          _startDate = _endDate;
        }
      }
    });
    _emitLiveChange();
  }

  void _onUnitIndexChanged(ByDateUnit unit, int nextIndex) {
    final candidate = _candidateForUnitIndex(unit, nextIndex);
    setState(() {
      if (widget.mode == ByDatePickerMode.single) {
        _startDate = candidate;
        _endDate = candidate;
      } else if (_activeRangeTab == 0) {
        _startDate = candidate;
        if (widget.rangeBehavior == ByDateRangeBehavior.autoPush &&
            _startDate.isAfter(_endDate)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = candidate;
        if (widget.rangeBehavior == ByDateRangeBehavior.autoPush &&
            _endDate.isBefore(_startDate)) {
          _startDate = _endDate;
        }
      }
    });
    _emitLiveChange();
  }

  void _handleHoldChanged(ByDateUnit unit, bool isHeld) {
    if (isHeld) {
      if (_heldUnit != unit) {
        if (widget.enableHaptics) {
          HapticFeedback.selectionClick();
        }
        setState(() => _heldUnit = unit);
      }
    } else if (_heldUnit == unit) {
      setState(() => _heldUnit = null);
    }
  }

  List<ByDateUnit> _orderedUnits() {
    return switch (widget.dateOrder) {
      ByDateFormatOrder.dmy => const [
          ByDateUnit.day,
          ByDateUnit.month,
          ByDateUnit.year,
        ],
      ByDateFormatOrder.mdy => const [
          ByDateUnit.month,
          ByDateUnit.day,
          ByDateUnit.year,
        ],
      ByDateFormatOrder.ymd => const [
          ByDateUnit.year,
          ByDateUnit.month,
          ByDateUnit.day,
        ],
    };
  }

  double _fractionForUnit(ByDateUnit unit) {
    final base = switch (unit) {
      ByDateUnit.day => 0.27,
      ByDateUnit.month => 0.35,
      ByDateUnit.year => 0.38,
    };
    if (_heldUnit == null) return base;
    if (_heldUnit == unit) {
      return unit == ByDateUnit.day ? 0.40 : 0.48;
    }
    final heldBase = _heldUnit == ByDateUnit.day ? 0.40 : 0.48;
    final remaining = 1.0 - heldBase;
    final otherSum = 1.0 -
        switch (_heldUnit!) {
          ByDateUnit.day => 0.27,
          ByDateUnit.month => 0.35,
          ByDateUnit.year => 0.38,
        };
    return remaining * (base / otherSum);
  }

  String _formatSummary(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final mon = _shortMonthNames[date.month - 1];
    final yr = '${date.year}';
    return switch (widget.dateOrder) {
      ByDateFormatOrder.dmy => '$day $mon $yr',
      ByDateFormatOrder.mdy => '$mon $day $yr',
      ByDateFormatOrder.ymd => '$yr $mon $day',
    };
  }

  ({List<String> items, int selectedIdx, bool looping}) _wheelDataForUnit(
    ByDateUnit unit,
    DateTime active,
  ) {
    return switch (unit) {
      ByDateUnit.day => (
          items: List.generate(
            _daysInMonth(active.year, active.month),
            (i) => (i + 1).toString().padLeft(2, '0'),
          ),
          selectedIdx: active.day - 1,
          looping: true,
        ),
      ByDateUnit.month => (
          items: _shortMonthNames,
          selectedIdx: active.month - 1,
          looping: true,
        ),
      ByDateUnit.year => (
          items: List.generate(
            (_lastDate.year - _firstDate.year) + 1,
            (i) => (_firstDate.year + i).toString(),
          ),
          selectedIdx: (active.year - _firstDate.year)
              .clamp(0, _lastDate.year - _firstDate.year),
          looping: false,
        ),
    };
  }

  bool get _isAtFirstStepOverall =>
      _currentStep == 0 &&
      (widget.mode == ByDatePickerMode.single || _activeRangeTab == 0);

  bool get _isAtFinalStepOverall =>
      _currentStep == 2 &&
      (widget.mode == ByDatePickerMode.single || _activeRangeTab == 1);

  void _goBack() {
    if (widget.enableHaptics) {
      HapticFeedback.lightImpact();
    }
    setState(() {
      _stepSlideDirection = -1;
      if (_currentStep > 0) {
        _currentStep--;
      } else if (widget.mode == ByDatePickerMode.range &&
          _activeRangeTab == 1) {
        _activeRangeTab = 0;
        _currentStep = 2;
      }
    });
  }

  void _goNextOrConfirm() {
    if (_activeLayout == ByDatePickerLayout.stepByStep &&
        !_isAtFinalStepOverall) {
      if (widget.enableHaptics) {
        HapticFeedback.lightImpact();
      }
      setState(() {
        _stepSlideDirection = 1;
        if (_currentStep < 2) {
          _currentStep++;
        } else if (widget.mode == ByDatePickerMode.range &&
            _activeRangeTab == 0) {
          _activeRangeTab = 1;
          _currentStep = 0;
        }
      });
      return;
    }

    if (widget.mode == ByDatePickerMode.range) {
      widget.onConfirmRange?.call(
        DateTimeRange(start: _startDate, end: _endDate),
      );
    } else {
      widget.onConfirmDate?.call(_startDate);
    }
  }

  List<ByDateQuickPreset> _effectiveQuickPresets() {
    if (widget.quickPresets != null) return widget.quickPresets!;
    if (widget.mode == ByDatePickerMode.single) {
      return [
        ByDateQuickPreset(
          label: 'Today',
          resolveDate: (t) => t,
        ),
        ByDateQuickPreset(
          label: 'Yesterday',
          resolveDate: (t) => t.subtract(const Duration(days: 1)),
        ),
        ByDateQuickPreset(
          label: 'Tomorrow',
          resolveDate: (t) => t.add(const Duration(days: 1)),
        ),
      ];
    }
    return [
      ByDateQuickPreset(
        label: 'Today',
        resolveRange: (t) => DateTimeRange(start: t, end: t),
      ),
      ByDateQuickPreset(
        label: 'Last 7 Days',
        resolveRange: (t) => DateTimeRange(
          start: t.subtract(const Duration(days: 6)),
          end: t,
        ),
      ),
      ByDateQuickPreset(
        label: 'Last 30 Days',
        resolveRange: (t) => DateTimeRange(
          start: t.subtract(const Duration(days: 29)),
          end: t,
        ),
      ),
      ByDateQuickPreset(
        label: 'This Month',
        resolveRange: (t) => DateTimeRange(
          start: DateTime(t.year, t.month, 1),
          end: DateTime(t.year, t.month + 1, 0),
        ),
      ),
    ];
  }

  Widget _buildQuickPresetsBar(ByDatePickerStyle style) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final presets = _effectiveQuickPresets();
    final accent = style.accentColor!;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: presets.map((preset) {
          bool enabled = true;
          DateTime? targetDate;
          DateTimeRange? targetRange;

          if (widget.mode == ByDatePickerMode.single &&
              preset.resolveDate != null) {
            targetDate = _dateOnly(preset.resolveDate!(today));
            enabled = _isDateValid(targetDate);
          } else if (widget.mode == ByDatePickerMode.range &&
              preset.resolveRange != null) {
            targetRange = preset.resolveRange!(today);
            final s = _dateOnly(targetRange.start);
            final e = _dateOnly(targetRange.end);
            enabled = _isDateValid(s) && _isDateValid(e);
            targetRange = DateTimeRange(start: s, end: e);
          }

          return Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: GestureDetector(
              onTap: enabled
                  ? () {
                      if (widget.enableHaptics) {
                        HapticFeedback.selectionClick();
                      }
                      setState(() {
                        if (targetRange != null) {
                          _startDate = targetRange.start;
                          _endDate = targetRange.end;
                        } else if (targetDate != null) {
                          _startDate = targetDate;
                          _endDate = targetDate;
                        }
                        _calendarNavEpoch++;
                      });
                      _emitLiveChange();
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 5.0,
                ),
                decoration: BoxDecoration(
                  color: enabled
                      ? style.surfaceColor
                      : style.surfaceColor?.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99.0),
                  border: Border.all(
                    color: enabled
                        ? accent.withValues(alpha: 0.35)
                        : style.borderColor!,
                    width: 1.0,
                  ),
                ),
                child: Text(
                  preset.label,
                  style: TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w600,
                    color: enabled
                        ? style.activeTextStyle?.color
                        : style.mutedTextColor?.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLayoutSwitcher(ByDatePickerStyle style) {
    final isCalendar = _activeLayout == ByDatePickerLayout.calendar;
    final accent = style.accentColor!;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (widget.enableHaptics) {
          HapticFeedback.lightImpact();
        }
        setState(() {
          _activeLayout =
              isCalendar ? _preferredWheelLayout : ByDatePickerLayout.calendar;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
        decoration: BoxDecoration(
          color: style.surfaceColor,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: style.borderColor!, width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCalendar
                  ? Icons.view_week_rounded
                  : Icons.calendar_month_rounded,
              size: 14.0,
              color: accent,
            ),
            const SizedBox(width: 5.0),
            Text(
              isCalendar ? 'Wheel' : 'Calendar',
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.w700,
                color: style.activeTextStyle?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeHeader(ByDatePickerStyle resolvedStyle) {
    return Container(
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: resolvedStyle.surfaceColor,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: resolvedStyle.borderColor!, width: 1.0),
      ),
      child: Row(
        children: [
          _buildRangeTab(
            index: 0,
            label: 'START',
            dateText: _formatSummary(_startDate),
            style: resolvedStyle,
          ),
          const SizedBox(width: 4.0),
          _buildRangeTab(
            index: 1,
            label: 'END',
            dateText: _formatSummary(_endDate),
            style: resolvedStyle,
          ),
        ],
      ),
    );
  }

  Widget _buildRangeTab({
    required int index,
    required String label,
    required String dateText,
    required ByDatePickerStyle style,
  }) {
    final isSelected = _activeRangeTab == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_activeRangeTab != index) {
            setState(() {
              _activeRangeTab = index;
              _currentStep = 0;
            });
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
          decoration: BoxDecoration(
            color: isSelected
                ? style.accentColor!.withValues(alpha: 0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10.0),
            border: isSelected
                ? Border.all(
                    color: style.accentColor!.withValues(alpha: 0.55),
                    width: 1.0,
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.0,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: isSelected ? style.accentColor : style.mutedTextColor,
                ),
              ),
              const SizedBox(height: 2.0),
              Text(
                dateText,
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? style.activeTextStyle!.color
                      : style.mutedTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicatorBar(
    List<ByDateUnit> orderedUnits,
    ByDatePickerStyle resolvedStyle,
  ) {
    final accent = resolvedStyle.accentColor!;
    final selectedFg = accent.computeLuminance() > 0.6
        ? const Color(0xFF0F172A)
        : Colors.white;

    return SizedBox(
      width: 184.0,
      child: ByTabBar(
        tabs: orderedUnits
            .map((u) => ByTabItem(label: u.name.toUpperCase()))
            .toList(),
        selectedIndex: _currentStep,
        height: 32.0,
        fontSize: 10.5,
        padding: const EdgeInsets.all(3.0),
        borderRadius: BorderRadius.circular(10.0),
        backgroundColor: resolvedStyle.surfaceColor,
        borderColor: resolvedStyle.borderColor,
        indicatorColor: accent,
        indicatorShadowBlur: 6.0,
        selectedTextColor: selectedFg,
        unselectedTextColor: resolvedStyle.mutedTextColor,
        enableDynamicBorder: false,
        onTabChanged: (idx) {
          if (_currentStep != idx) {
            setState(() {
              _stepSlideDirection = idx > _currentStep ? 1 : -1;
              _currentStep = idx;
            });
          }
        },
      ),
    );
  }

  Widget _buildPreviewPanel(
    ByDatePickerStyle resolvedStyle, {
    required bool isHorizontalSlot,
  }) {
    final active = _activeDate;
    final weekday = _weekdayNames[active.weekday - 1];
    final summary = _formatSummary(active);

    if (!isHorizontalSlot) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: resolvedStyle.surfaceColor,
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: resolvedStyle.borderColor!, width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              weekday,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: resolvedStyle.accentColor,
              ),
            ),
            const SizedBox(height: 3.0),
            Text(
              summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: resolvedStyle.contextTextStyle,
            ),
          ],
        ),
      );
    }

    final align = widget.previewPosition == ByDatePreviewPosition.left
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.end;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        Text(
          weekday,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: resolvedStyle.accentColor,
          ),
        ),
        const SizedBox(height: 6.0),
        Text(
          summary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: resolvedStyle.contextTextStyle,
        ),
      ],
    );
  }

  Widget _buildMultiWheelBody(
    ByDatePickerStyle resolvedStyle,
    List<ByDateUnit> orderedUnits,
    DateTime active,
  ) {
    const double viewportHeight =
        ByDatePickerDefaults.defaultWheelViewportHeight;
    const double itemExtent = ByDatePickerDefaults.defaultItemExtent;
    const double pointerGutterWidth = 24.0;

    return SizedBox(
      height: viewportHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wheelsWidth =
              math.min(256.0, constraints.maxWidth - pointerGutterWidth);
          return Stack(
            alignment: Alignment.center,
            children: [
              IgnorePointer(
                child: Container(
                  height: itemExtent + 4.0,
                  decoration: BoxDecoration(
                    color: resolvedStyle.accentColor!.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(
                      color: resolvedStyle.accentColor!.withValues(alpha: 0.28),
                      width: 1.0,
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: pointerGutterWidth,
                    child: Center(
                      child: widget.pointerIcon ??
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18.0,
                            color: resolvedStyle.pointerColor,
                          ),
                    ),
                  ),
                  ...orderedUnits.map((unit) {
                    final data = _wheelDataForUnit(unit, active);
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: wheelsWidth * _fractionForUnit(unit),
                      child: ByRadialWheel(
                        key: ValueKey('wheel_${unit.name}_$_activeRangeTab'),
                        items: data.items,
                        selectedIndex: data.selectedIdx,
                        looping: data.looping,
                        curveDirection: widget.curveDirection,
                        showPointer: false,
                        isFocusedColumn: _heldUnit == unit,
                        isDimmed: _heldUnit != null && _heldUnit != unit,
                        onHoldChanged: (held) => _handleHoldChanged(unit, held),
                        onWillChangeIndex: (idx) =>
                            _onWillChangeUnitIndex(unit, idx),
                        onIndexChanged: (idx) => _onUnitIndexChanged(unit, idx),
                        enableDepthBlur: widget.enableDepthBlur,
                        maxBlurSigma: widget.maxBlurSigma,
                        minEdgeOpacity: widget.minEdgeOpacity,
                        wheelCurveRadius: widget.wheelCurveRadius,
                        enableHaptics: widget.enableHaptics,
                        style: resolvedStyle,
                      ),
                    );
                  }),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSingleWheelBody(
    ByDatePickerStyle resolvedStyle,
    List<ByDateUnit> orderedUnits,
    DateTime active,
  ) {
    final unit = orderedUnits[_currentStep];
    final data = _wheelDataForUnit(unit, active);
    const double viewportHeight =
        ByDatePickerDefaults.defaultWheelViewportHeight;

    return SizedBox(
      height: viewportHeight,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(_stepSlideDirection * 0.16, 0.0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        ),
        child: ByRadialWheel(
          key: ValueKey('step_${unit.name}_$_activeRangeTab'),
          items: data.items,
          selectedIndex: data.selectedIdx,
          looping: data.looping,
          curveDirection: widget.curveDirection,
          showPointer: true,
          pointerIcon: widget.pointerIcon,
          onWillChangeIndex: (idx) => _onWillChangeUnitIndex(unit, idx),
          onIndexChanged: (idx) => _onUnitIndexChanged(unit, idx),
          enableDepthBlur: widget.enableDepthBlur,
          maxBlurSigma: widget.maxBlurSigma,
          minEdgeOpacity: widget.minEdgeOpacity,
          wheelCurveRadius: widget.wheelCurveRadius,
          enableHaptics: widget.enableHaptics,
          style: resolvedStyle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedStyle = ByDatePickerDefaults.resolveStyle(
      context,
      override: widget.style,
    );
    final screenWidth = MediaQuery.of(context).size.width;
    final showSidePreview = _effectiveShowPreview &&
        _activeLayout != ByDatePickerLayout.calendar &&
        (widget.previewPosition == ByDatePreviewPosition.left ||
            widget.previewPosition == ByDatePreviewPosition.right);
    final double targetMaxWidth =
        showSidePreview ? 380.0 : ByDatePickerDefaults.defaultMaxWidth;
    final modalWidth = math.min(screenWidth - 36.0, targetMaxWidth);

    final active = _activeDate;
    final orderedUnits = _orderedUnits();

    final Widget bodyContent;
    if (_activeLayout == ByDatePickerLayout.calendar) {
      bodyContent = ByCalendarView(
        mode: widget.mode,
        startDate: _startDate,
        endDate: _endDate,
        firstDate: _firstDate,
        lastDate: _lastDate,
        activeRangeTab: _activeRangeTab,
        selectableDayPredicate: widget.selectableDayPredicate,
        scrollDirection: widget.calendarScrollDirection,
        firstDayOfWeek: widget.firstDayOfWeek,
        enableCellPulse: widget.enableCellPulse,
        cellPulseColors: widget.cellPulseColors,
        cellPulseDuration: widget.cellPulseDuration,
        enableHaptics: widget.enableHaptics,
        navigationEpoch: _calendarNavEpoch,
        style: resolvedStyle,
        onDateSelected: _applySelectedDate,
      );
    } else {
      final Widget wheelArea = _activeLayout == ByDatePickerLayout.stepByStep
          ? _buildSingleWheelBody(resolvedStyle, orderedUnits, active)
          : _buildMultiWheelBody(resolvedStyle, orderedUnits, active);

      if (!_effectiveShowPreview) {
        bodyContent = wheelArea;
      } else {
        bodyContent = switch (widget.previewPosition) {
          ByDatePreviewPosition.right => Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: wheelArea),
                const SizedBox(width: 8.0),
                Expanded(
                  flex: 4,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _buildPreviewPanel(
                      resolvedStyle,
                      isHorizontalSlot: true,
                    ),
                  ),
                ),
              ],
            ),
          ByDatePreviewPosition.left => Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 4,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _buildPreviewPanel(
                      resolvedStyle,
                      isHorizontalSlot: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                Expanded(flex: 5, child: wheelArea),
              ],
            ),
          ByDatePreviewPosition.top => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPreviewPanel(resolvedStyle, isHorizontalSlot: false),
                const SizedBox(height: 10.0),
                wheelArea,
              ],
            ),
          ByDatePreviewPosition.bottom => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                wheelArea,
                const SizedBox(height: 10.0),
                _buildPreviewPanel(resolvedStyle, isHorizontalSlot: false),
              ],
            ),
        };
      }
    }

    final bool showBack = _activeLayout == ByDatePickerLayout.stepByStep &&
        !_isAtFirstStepOverall;
    final bool showNext = _activeLayout == ByDatePickerLayout.stepByStep &&
        !_isAtFinalStepOverall;
    final bool showTopBar = widget.allowLayoutSwitch ||
        _activeLayout == ByDatePickerLayout.stepByStep;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTopBar) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (widget.allowLayoutSwitch)
                _buildLayoutSwitcher(resolvedStyle)
              else
                const SizedBox.shrink(),
              if (_activeLayout == ByDatePickerLayout.stepByStep) ...[
                const SizedBox(width: 8.0),
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _buildStepIndicatorBar(orderedUnits, resolvedStyle),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10.0),
        ],

        if (widget.mode == ByDatePickerMode.range) ...[
          _buildRangeHeader(resolvedStyle),
          const SizedBox(height: 10.0),
        ],

        if (widget.showQuickPresets) ...[
          _buildQuickPresetsBar(resolvedStyle),
          const SizedBox(height: 10.0),
        ],

        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: bodyContent,
        ),
        SizedBox(
          height: _activeLayout == ByDatePickerLayout.calendar ? 10.0 : 14.0,
        ),

        // Action Footer using ByButton
        Row(
          children: [
            Expanded(
              child: ByButton(
                variant: ByButtonVariant.ghost,
                size: ByButtonSize.medium,
                foregroundColor: resolvedStyle.activeTextStyle?.color,
                onPressed: showBack ? _goBack : widget.onCancel,
                child: Text(showBack ? widget.backText : widget.cancelText),
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: ByButton(
                variant: ByButtonVariant.filled,
                size: ByButtonSize.medium,
                backgroundColor: resolvedStyle.accentColor,
                foregroundColor:
                    resolvedStyle.accentColor!.computeLuminance() > 0.6
                        ? const Color(0xFF0F172A)
                        : Colors.white,
                onPressed: _goNextOrConfirm,
                child: Text(showNext ? widget.nextText : widget.confirmText),
              ),
            ),
          ],
        ),
      ],
    );

    if (widget.embedded) {
      return SizedBox(
        width: modalWidth,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 18.0, 16.0, 18.0),
          child: content,
        ),
      );
    }

    return Container(
      width: modalWidth,
      padding: const EdgeInsets.fromLTRB(16.0, 18.0, 16.0, 18.0),
      decoration: BoxDecoration(
        color: resolvedStyle.backgroundColor,
        borderRadius: resolvedStyle.borderRadius,
        border: Border.all(color: resolvedStyle.borderColor!, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 28.0,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: content,
    );
  }
}
