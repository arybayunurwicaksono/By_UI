// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../button/by_button.dart';
import '../button/by_button_enums.dart';
import '../date_picker/by_date_picker_enums.dart';
import '../date_picker/by_radial_wheel.dart';
import '../dialog/by_dialog.dart';
import '../dynamic_border/by_dynamic_border.dart';
import '../tab_bar/by_tab_bar.dart';
import '../tooltip/by_popover_overlay.dart';
import 'by_analog_clock_view.dart';
import 'by_time_picker_defaults.dart';
import 'by_time_picker_enums.dart';
import 'by_time_picker_style.dart';

/// A futuristic, tactile Time Picker supporting radial wheels (`multiWheel`),
/// guided 1-by-1 (`stepByStep`), and interactive analog dial (`analog`) layouts,
/// 12-hour (`AM`/`PM`) & 24-hour formats, Single & Range modes, relative time
/// restrictions, and quick presets.
class ByTimePicker extends StatefulWidget {
  /// Selection mode (`single` or `range`).
  final ByTimePickerMode mode;

  /// Initial presentation layout (`multiWheel`, `stepByStep`, or `analog`).
  final ByTimePickerLayout layout;

  /// Whether the end-user can switch between wheel and analog dial layouts.
  final bool allowLayoutSwitch;

  /// Clock format (`h12` with AM/PM or `h24`).
  final ByTimeFormat format;

  /// Minute step interval (`1`, `5`, `10`, `15`, `30`).
  final int minuteInterval;

  /// Initial selected time for [ByTimePickerMode.single].
  final TimeOfDay? initialTime;

  /// Initial selected range for [ByTimePickerMode.range].
  final ByTimeRange? initialTimeRange;

  /// Earliest selectable time of day.
  final TimeOfDay? minTime;

  /// Latest selectable time of day.
  final TimeOfDay? maxTime;

  /// Disables all times after `TimeOfDay.now()`.
  final bool disableFutureTimes;

  /// Disables all times before `TimeOfDay.now()`.
  final bool disablePastTimes;

  /// Optional custom predicate to disable specific times.
  final bool Function(TimeOfDay time)? selectableTimePredicate;

  /// Range validation behavior (`autoPush` or `hardClamp`).
  final ByTimeRangeBehavior rangeBehavior;

  /// Whether [ByTimeRange.end] is allowed to wrap past midnight (`end < start`).
  final bool allowOvernightRange;

  /// Whether to display the elapsed duration badge in range mode.
  final bool showDurationBadge;

  /// Horizontal arc curvature direction for radial wheel(s).
  final ByTimeWheelCurveDirection curveDirection;

  /// Whether to display the time preview panel alongside wheel(s).
  ///
  /// When `null`, defaults to `true` in `stepByStep` and `false` otherwise.
  final bool? showPreview;

  /// Placement of the time preview panel (`right`, `left`, `top`, `bottom`).
  final ByTimePreviewPosition previewPosition;

  /// Whether releasing the analog dial in Hour mode automatically advances to Minute mode.
  final bool autoSwitchToMinute;

  /// Whether interacting with the analog dial fires a one-shot `ByDynamicBorderLayer` pulse.
  final bool enableDialPulse;

  /// Optional gradient/solid colors for analog dial pulses.
  final List<Color>? dialPulseColors;

  /// Duration for analog dial pulses.
  final Duration? dialPulseDuration;

  /// Whether to display quick shortcut preset chips.
  final bool showQuickPresets;

  /// Optional custom quick presets overriding the built-in defaults.
  final List<ByTimeQuickPreset>? quickPresets;

  /// Whether progressive Gaussian depth blur is applied to off-center wheel items.
  final bool enableDepthBlur;

  /// Maximum blur sigma at edge items (`|d| >= 3`).
  final double maxBlurSigma;

  /// Minimum opacity for edge items (`|d| >= 3`).
  final double minEdgeOpacity;

  /// Radius of the radial arc in logical pixels.
  final double wheelCurveRadius;

  /// Whether to emit light haptic feedback on ticks.
  final bool enableHaptics;

  /// Optional custom pointer widget replacing the default `→` icon.
  final Widget? pointerIcon;

  /// Styling overrides.
  final ByTimePickerStyle? style;

  /// Cancel button label.
  final String cancelText;

  /// Back button label (used in `stepByStep` mode).
  final String backText;

  /// Next button label (used in `stepByStep` mode).
  final String nextText;

  /// Confirm button label.
  final String confirmText;

  /// Whether this picker is embedded inside an external surface (e.g. `ByTooltip`).
  ///
  /// When `true`, omits the outer frame decoration to avoid double borders.
  final bool embedded;

  /// Live callback invoked whenever the single time changes.
  final ValueChanged<TimeOfDay>? onTimeChanged;

  /// Live callback invoked whenever the time range changes.
  final ValueChanged<ByTimeRange>? onRangeChanged;

  /// Callback invoked when the user confirms in single mode.
  final ValueChanged<TimeOfDay>? onConfirmTime;

  /// Callback invoked when the user confirms in range mode.
  final ValueChanged<ByTimeRange>? onConfirmRange;

  /// Callback invoked when the user cancels.
  final VoidCallback? onCancel;

  const ByTimePicker({
    super.key,
    this.mode = ByTimePickerMode.single,
    this.layout = ByTimePickerLayout.multiWheel,
    this.allowLayoutSwitch = true,
    this.format = ByTimeFormat.h12,
    this.minuteInterval = 1,
    this.initialTime,
    this.initialTimeRange,
    this.minTime,
    this.maxTime,
    this.disableFutureTimes = false,
    this.disablePastTimes = false,
    this.selectableTimePredicate,
    this.rangeBehavior = ByTimeRangeBehavior.autoPush,
    this.allowOvernightRange = false,
    this.showDurationBadge = true,
    this.curveDirection = ByTimeWheelCurveDirection.right,
    this.showPreview,
    this.previewPosition = ByTimePreviewPosition.right,
    this.autoSwitchToMinute = true,
    this.enableDialPulse = true,
    this.dialPulseColors,
    this.dialPulseDuration,
    this.showQuickPresets = false,
    this.quickPresets,
    this.enableDepthBlur = true,
    this.maxBlurSigma = ByTimePickerDefaults.defaultMaxBlurSigma,
    this.minEdgeOpacity = ByTimePickerDefaults.defaultMinEdgeOpacity,
    this.wheelCurveRadius = ByTimePickerDefaults.defaultWheelCurveRadius,
    this.enableHaptics = true,
    this.pointerIcon,
    this.style,
    this.cancelText = 'Cancel',
    this.backText = 'Back',
    this.nextText = 'Next',
    this.confirmText = 'Confirm',
    this.embedded = false,
    this.onTimeChanged,
    this.onRangeChanged,
    this.onConfirmTime,
    this.onConfirmRange,
    this.onCancel,
  });

  /// Opens [ByTimePicker] in [ByTimePickerMode.single] inside a [ByDialog] modal.
  static Future<TimeOfDay?> show(
    BuildContext context, {
    ByTimePickerLayout layout = ByTimePickerLayout.multiWheel,
    bool allowLayoutSwitch = true,
    ByTimeFormat format = ByTimeFormat.h12,
    int minuteInterval = 1,
    TimeOfDay? initialTime,
    TimeOfDay? minTime,
    TimeOfDay? maxTime,
    bool disableFutureTimes = false,
    bool disablePastTimes = false,
    bool Function(TimeOfDay time)? selectableTimePredicate,
    ByTimeWheelCurveDirection curveDirection = ByTimeWheelCurveDirection.right,
    bool? showPreview,
    ByTimePreviewPosition previewPosition = ByTimePreviewPosition.right,
    bool autoSwitchToMinute = true,
    bool enableDialPulse = true,
    List<Color>? dialPulseColors,
    Duration? dialPulseDuration,
    bool showQuickPresets = false,
    List<ByTimeQuickPreset>? quickPresets,
    bool enableDepthBlur = true,
    double maxBlurSigma = ByTimePickerDefaults.defaultMaxBlurSigma,
    double minEdgeOpacity = ByTimePickerDefaults.defaultMinEdgeOpacity,
    double wheelCurveRadius = ByTimePickerDefaults.defaultWheelCurveRadius,
    bool enableHaptics = true,
    bool enableDynamicBorder = true,
    ByDynamicBorder? dynamicBorder,
    Widget? pointerIcon,
    ByTimePickerStyle? style,
    String cancelText = 'Cancel',
    String backText = 'Back',
    String nextText = 'Next',
    String confirmText = 'Confirm',
    bool barrierDismissible = true,
  }) {
    final resolvedStyle = ByTimePickerDefaults.resolveStyle(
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

    return ByDialog.show<TimeOfDay>(
      context,
      barrierDismissible: barrierDismissible,
      borderRadius: resolvedStyle.borderRadius,
      dynamicBorder: borderConfig,
      builder: (ctx) => ByTimePicker(
        mode: ByTimePickerMode.single,
        layout: layout,
        allowLayoutSwitch: allowLayoutSwitch,
        format: format,
        minuteInterval: minuteInterval,
        initialTime: initialTime,
        minTime: minTime,
        maxTime: maxTime,
        disableFutureTimes: disableFutureTimes,
        disablePastTimes: disablePastTimes,
        selectableTimePredicate: selectableTimePredicate,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        autoSwitchToMinute: autoSwitchToMinute,
        enableDialPulse: enableDialPulse,
        dialPulseColors: dialPulseColors,
        dialPulseDuration: dialPulseDuration,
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
        onConfirmTime: (time) => Navigator.of(ctx).pop(time),
        onCancel: () => Navigator.of(ctx).pop(null),
      ),
    );
  }

  /// Opens [ByTimePicker] in [ByTimePickerMode.range] inside a [ByDialog] modal.
  static Future<ByTimeRange?> showRange(
    BuildContext context, {
    ByTimePickerLayout layout = ByTimePickerLayout.multiWheel,
    bool allowLayoutSwitch = true,
    ByTimeFormat format = ByTimeFormat.h12,
    int minuteInterval = 1,
    ByTimeRange? initialTimeRange,
    TimeOfDay? minTime,
    TimeOfDay? maxTime,
    bool disableFutureTimes = false,
    bool disablePastTimes = false,
    bool Function(TimeOfDay time)? selectableTimePredicate,
    ByTimeRangeBehavior rangeBehavior = ByTimeRangeBehavior.autoPush,
    bool allowOvernightRange = false,
    bool showDurationBadge = true,
    ByTimeWheelCurveDirection curveDirection = ByTimeWheelCurveDirection.right,
    bool? showPreview,
    ByTimePreviewPosition previewPosition = ByTimePreviewPosition.right,
    bool autoSwitchToMinute = true,
    bool enableDialPulse = true,
    List<Color>? dialPulseColors,
    Duration? dialPulseDuration,
    bool showQuickPresets = false,
    List<ByTimeQuickPreset>? quickPresets,
    bool enableDepthBlur = true,
    double maxBlurSigma = ByTimePickerDefaults.defaultMaxBlurSigma,
    double minEdgeOpacity = ByTimePickerDefaults.defaultMinEdgeOpacity,
    double wheelCurveRadius = ByTimePickerDefaults.defaultWheelCurveRadius,
    bool enableHaptics = true,
    bool enableDynamicBorder = true,
    ByDynamicBorder? dynamicBorder,
    Widget? pointerIcon,
    ByTimePickerStyle? style,
    String cancelText = 'Cancel',
    String backText = 'Back',
    String nextText = 'Next',
    String confirmText = 'Confirm',
    bool barrierDismissible = true,
  }) {
    final resolvedStyle = ByTimePickerDefaults.resolveStyle(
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

    return ByDialog.show<ByTimeRange>(
      context,
      barrierDismissible: barrierDismissible,
      borderRadius: resolvedStyle.borderRadius,
      dynamicBorder: borderConfig,
      builder: (ctx) => ByTimePicker(
        mode: ByTimePickerMode.range,
        layout: layout,
        allowLayoutSwitch: allowLayoutSwitch,
        format: format,
        minuteInterval: minuteInterval,
        initialTimeRange: initialTimeRange,
        minTime: minTime,
        maxTime: maxTime,
        disableFutureTimes: disableFutureTimes,
        disablePastTimes: disablePastTimes,
        selectableTimePredicate: selectableTimePredicate,
        rangeBehavior: rangeBehavior,
        allowOvernightRange: allowOvernightRange,
        showDurationBadge: showDurationBadge,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        autoSwitchToMinute: autoSwitchToMinute,
        enableDialPulse: enableDialPulse,
        dialPulseColors: dialPulseColors,
        dialPulseDuration: dialPulseDuration,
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

  /// Opens [ByTimePicker] in [ByTimePickerMode.single] anchored to [anchorContext]
  /// as a target-anchored tooltip/popover, falling back to [show] when vertical
  /// viewport space is too tight.
  static Future<TimeOfDay?> showPopover(
    BuildContext anchorContext, {
    ByTimePickerLayout layout = ByTimePickerLayout.multiWheel,
    bool allowLayoutSwitch = true,
    ByTimeFormat format = ByTimeFormat.h12,
    int minuteInterval = 1,
    TimeOfDay? initialTime,
    TimeOfDay? minTime,
    TimeOfDay? maxTime,
    bool disableFutureTimes = false,
    bool disablePastTimes = false,
    bool Function(TimeOfDay time)? selectableTimePredicate,
    ByTimeWheelCurveDirection curveDirection = ByTimeWheelCurveDirection.right,
    bool? showPreview,
    ByTimePreviewPosition previewPosition = ByTimePreviewPosition.right,
    bool autoSwitchToMinute = true,
    bool enableDialPulse = true,
    List<Color>? dialPulseColors,
    Duration? dialPulseDuration,
    bool showQuickPresets = false,
    List<ByTimeQuickPreset>? quickPresets,
    bool enableDepthBlur = true,
    double maxBlurSigma = ByTimePickerDefaults.defaultMaxBlurSigma,
    double minEdgeOpacity = ByTimePickerDefaults.defaultMinEdgeOpacity,
    double wheelCurveRadius = ByTimePickerDefaults.defaultWheelCurveRadius,
    bool enableHaptics = true,
    bool enableDynamicBorder = true,
    ByDynamicBorder? dynamicBorder,
    Widget? pointerIcon,
    ByTimePickerStyle? style,
    String cancelText = 'Cancel',
    String backText = 'Back',
    String nextText = 'Next',
    String confirmText = 'Confirm',
    Offset offset = const Offset(0, 8),
    bool barrierDismissible = true,
    bool fallbackToDialogOnTightSpace = true,
  }) {
    final resolvedStyle = ByTimePickerDefaults.resolveStyle(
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

    return ByPopoverOverlay.show<TimeOfDay>(
      anchorContext,
      width: ByTimePickerDefaults.defaultMaxWidth,
      estimatedHeight: 400.0,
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
        format: format,
        minuteInterval: minuteInterval,
        initialTime: initialTime,
        minTime: minTime,
        maxTime: maxTime,
        disableFutureTimes: disableFutureTimes,
        disablePastTimes: disablePastTimes,
        selectableTimePredicate: selectableTimePredicate,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        autoSwitchToMinute: autoSwitchToMinute,
        enableDialPulse: enableDialPulse,
        dialPulseColors: dialPulseColors,
        dialPulseDuration: dialPulseDuration,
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
      builder: (_, close) => ByTimePicker(
        mode: ByTimePickerMode.single,
        layout: layout,
        allowLayoutSwitch: allowLayoutSwitch,
        format: format,
        minuteInterval: minuteInterval,
        initialTime: initialTime,
        minTime: minTime,
        maxTime: maxTime,
        disableFutureTimes: disableFutureTimes,
        disablePastTimes: disablePastTimes,
        selectableTimePredicate: selectableTimePredicate,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        autoSwitchToMinute: autoSwitchToMinute,
        enableDialPulse: enableDialPulse,
        dialPulseColors: dialPulseColors,
        dialPulseDuration: dialPulseDuration,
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
        onConfirmTime: close,
        onCancel: () => close(null),
      ),
    );
  }

  /// Opens [ByTimePicker] in [ByTimePickerMode.range] anchored to [anchorContext]
  /// as a target-anchored tooltip/popover, falling back to [showRange] when
  /// vertical viewport space is too tight.
  static Future<ByTimeRange?> showRangePopover(
    BuildContext anchorContext, {
    ByTimePickerLayout layout = ByTimePickerLayout.multiWheel,
    bool allowLayoutSwitch = true,
    ByTimeFormat format = ByTimeFormat.h12,
    int minuteInterval = 1,
    ByTimeRange? initialTimeRange,
    TimeOfDay? minTime,
    TimeOfDay? maxTime,
    bool disableFutureTimes = false,
    bool disablePastTimes = false,
    bool Function(TimeOfDay time)? selectableTimePredicate,
    ByTimeRangeBehavior rangeBehavior = ByTimeRangeBehavior.autoPush,
    bool allowOvernightRange = false,
    bool showDurationBadge = true,
    ByTimeWheelCurveDirection curveDirection = ByTimeWheelCurveDirection.right,
    bool? showPreview,
    ByTimePreviewPosition previewPosition = ByTimePreviewPosition.right,
    bool autoSwitchToMinute = true,
    bool enableDialPulse = true,
    List<Color>? dialPulseColors,
    Duration? dialPulseDuration,
    bool showQuickPresets = false,
    List<ByTimeQuickPreset>? quickPresets,
    bool enableDepthBlur = true,
    double maxBlurSigma = ByTimePickerDefaults.defaultMaxBlurSigma,
    double minEdgeOpacity = ByTimePickerDefaults.defaultMinEdgeOpacity,
    double wheelCurveRadius = ByTimePickerDefaults.defaultWheelCurveRadius,
    bool enableHaptics = true,
    bool enableDynamicBorder = true,
    ByDynamicBorder? dynamicBorder,
    Widget? pointerIcon,
    ByTimePickerStyle? style,
    String cancelText = 'Cancel',
    String backText = 'Back',
    String nextText = 'Next',
    String confirmText = 'Confirm',
    Offset offset = const Offset(0, 8),
    bool barrierDismissible = true,
    bool fallbackToDialogOnTightSpace = true,
  }) {
    final resolvedStyle = ByTimePickerDefaults.resolveStyle(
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

    return ByPopoverOverlay.show<ByTimeRange>(
      anchorContext,
      width: ByTimePickerDefaults.defaultMaxWidth,
      estimatedHeight: 430.0,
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
        format: format,
        minuteInterval: minuteInterval,
        initialTimeRange: initialTimeRange,
        minTime: minTime,
        maxTime: maxTime,
        disableFutureTimes: disableFutureTimes,
        disablePastTimes: disablePastTimes,
        selectableTimePredicate: selectableTimePredicate,
        rangeBehavior: rangeBehavior,
        allowOvernightRange: allowOvernightRange,
        showDurationBadge: showDurationBadge,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        autoSwitchToMinute: autoSwitchToMinute,
        enableDialPulse: enableDialPulse,
        dialPulseColors: dialPulseColors,
        dialPulseDuration: dialPulseDuration,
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
      builder: (_, close) => ByTimePicker(
        mode: ByTimePickerMode.range,
        layout: layout,
        allowLayoutSwitch: allowLayoutSwitch,
        format: format,
        minuteInterval: minuteInterval,
        initialTimeRange: initialTimeRange,
        minTime: minTime,
        maxTime: maxTime,
        disableFutureTimes: disableFutureTimes,
        disablePastTimes: disablePastTimes,
        selectableTimePredicate: selectableTimePredicate,
        rangeBehavior: rangeBehavior,
        allowOvernightRange: allowOvernightRange,
        showDurationBadge: showDurationBadge,
        curveDirection: curveDirection,
        showPreview: showPreview,
        previewPosition: previewPosition,
        autoSwitchToMinute: autoSwitchToMinute,
        enableDialPulse: enableDialPulse,
        dialPulseColors: dialPulseColors,
        dialPulseDuration: dialPulseDuration,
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
  State<ByTimePicker> createState() => _ByTimePickerState();
}

class _ByTimePickerState extends State<ByTimePicker> {
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late ByTimePickerLayout _activeLayout;
  late ByTimePickerLayout _lastWheelLayout;
  int _activeRangeTab = 0; // 0 = START, 1 = END
  ByTimeUnit _activeAnalogUnit = ByTimeUnit.hour;
  int _stepIndex = 0;
  ByTimeUnit? _heldColumn;

  @override
  void initState() {
    super.initState();
    _activeLayout = widget.layout;
    _lastWheelLayout = widget.layout == ByTimePickerLayout.analog
        ? ByTimePickerLayout.multiWheel
        : widget.layout;

    final now = TimeOfDay.now();
    if (widget.mode == ByTimePickerMode.range) {
      final range = widget.initialTimeRange;
      _startTime = _snapAndClampTime(range?.start ?? now);
      _endTime = _snapAndClampTime(
        range?.end ?? _addMinutes(_startTime, 60),
      );
      if (!widget.allowOvernightRange &&
          _toMinutes(_endTime) < _toMinutes(_startTime)) {
        _endTime = _startTime;
      }
    } else {
      _startTime = _snapAndClampTime(widget.initialTime ?? now);
      _endTime = _startTime;
    }
  }

  @override
  void didUpdateWidget(covariant ByTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.layout != oldWidget.layout) {
      _activeLayout = widget.layout;
      if (widget.layout != ByTimePickerLayout.analog) {
        _lastWheelLayout = widget.layout;
      }
    }
    if (widget.format != oldWidget.format &&
        widget.format == ByTimeFormat.h24 &&
        _stepIndex >= 2) {
      _stepIndex = 1;
    }
  }

  int get _effectiveInterval => widget.minuteInterval.clamp(1, 30);

  List<int> get _minuteValues {
    final step = _effectiveInterval;
    return [for (int m = 0; m < 60; m += step) m];
  }

  List<ByTimeUnit> get _stepUnits => widget.format == ByTimeFormat.h12
      ? const [ByTimeUnit.hour, ByTimeUnit.minute, ByTimeUnit.period]
      : const [ByTimeUnit.hour, ByTimeUnit.minute];

  TimeOfDay get _activeTime =>
      widget.mode == ByTimePickerMode.range && _activeRangeTab == 1
          ? _endTime
          : _startTime;

  static int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

  static TimeOfDay _addMinutes(TimeOfDay t, int delta) {
    final total = (_toMinutes(t) + delta) % (24 * 60);
    final normalized = total < 0 ? total + 24 * 60 : total;
    return TimeOfDay(hour: normalized ~/ 60, minute: normalized % 60);
  }

  int get _resolvedMinMinutes {
    int minM = widget.minTime != null ? _toMinutes(widget.minTime!) : 0;
    if (widget.disablePastTimes) {
      final nowM = _toMinutes(TimeOfDay.now());
      if (nowM > minM) minM = nowM;
    }
    return minM;
  }

  int get _resolvedMaxMinutes {
    int maxM =
        widget.maxTime != null ? _toMinutes(widget.maxTime!) : (24 * 60 - 1);
    if (widget.disableFutureTimes) {
      final nowM = _toMinutes(TimeOfDay.now());
      if (nowM < maxM) maxM = nowM;
    }
    return maxM < _resolvedMinMinutes ? _resolvedMinMinutes : maxM;
  }

  bool _isTimeSelectable(TimeOfDay t) {
    final mins = _toMinutes(t);
    if (mins < _resolvedMinMinutes || mins > _resolvedMaxMinutes) return false;
    if (widget.selectableTimePredicate != null &&
        !widget.selectableTimePredicate!(t)) {
      return false;
    }
    return true;
  }

  TimeOfDay _snapAndClampTime(TimeOfDay t) {
    final step = _effectiveInterval;
    final snappedMinute = ((t.minute ~/ step) * step) % 60;
    var mins = (t.hour * 60 + snappedMinute)
        .clamp(_resolvedMinMinutes, _resolvedMaxMinutes);
    return TimeOfDay(hour: mins ~/ 60, minute: mins % 60);
  }

  void _commitTime(TimeOfDay next) {
    final clamped = _snapAndClampTime(next);
    setState(() {
      if (widget.mode == ByTimePickerMode.single) {
        _startTime = clamped;
      } else {
        if (_activeRangeTab == 0) {
          _startTime = clamped;
          if (!widget.allowOvernightRange &&
              _toMinutes(_endTime) < _toMinutes(_startTime)) {
            _endTime = _startTime;
          }
        } else {
          if (!widget.allowOvernightRange &&
              _toMinutes(clamped) < _toMinutes(_startTime)) {
            if (widget.rangeBehavior == ByTimeRangeBehavior.autoPush) {
              _startTime = clamped;
              _endTime = clamped;
            } else {
              _endTime = _startTime;
            }
          } else {
            _endTime = clamped;
          }
        }
      }
    });
    if (widget.mode == ByTimePickerMode.single) {
      widget.onTimeChanged?.call(_startTime);
    } else {
      widget.onRangeChanged
          ?.call(ByTimeRange(start: _startTime, end: _endTime));
    }
  }

  bool _canCommitCandidate(TimeOfDay candidate) {
    if (!_isTimeSelectable(candidate)) return false;
    if (widget.mode == ByTimePickerMode.range &&
        !widget.allowOvernightRange &&
        widget.rangeBehavior == ByTimeRangeBehavior.hardClamp) {
      if (_activeRangeTab == 0 &&
          _toMinutes(candidate) > _toMinutes(_endTime)) {
        return false;
      }
      if (_activeRangeTab == 1 &&
          _toMinutes(candidate) < _toMinutes(_startTime)) {
        return false;
      }
    }
    return true;
  }

  ByDateWheelCurveDirection _mapCurveDirection(ByTimeWheelCurveDirection dir) {
    switch (dir) {
      case ByTimeWheelCurveDirection.right:
        return ByDateWheelCurveDirection.right;
      case ByTimeWheelCurveDirection.straight:
        return ByDateWheelCurveDirection.straight;
      case ByTimeWheelCurveDirection.left:
        return ByDateWheelCurveDirection.left;
    }
  }

  String _formatTime(TimeOfDay t) {
    final m = t.minute.toString().padLeft(2, '0');
    if (widget.format == ByTimeFormat.h24) {
      return '${t.hour.toString().padLeft(2, '0')}:$m';
    }
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    final h12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    return '${h12.toString().padLeft(2, '0')}:$m $period';
  }

  List<ByTimeQuickPreset> _resolvedPresets() {
    if (widget.quickPresets != null) return widget.quickPresets!;
    if (widget.mode == ByTimePickerMode.range) {
      return [
        ByTimeQuickPreset(
          label: 'Next 1h',
          resolveRange: (now) =>
              ByTimeRange(start: now, end: _addMinutes(now, 60)),
        ),
        ByTimeQuickPreset(
          label: 'Next 2h',
          resolveRange: (now) =>
              ByTimeRange(start: now, end: _addMinutes(now, 120)),
        ),
        ByTimeQuickPreset(
          label: 'Workday',
          resolveRange: (_) => const ByTimeRange(
            start: TimeOfDay(hour: 9, minute: 0),
            end: TimeOfDay(hour: 17, minute: 0),
          ),
        ),
      ];
    }
    return [
      ByTimeQuickPreset(label: 'Now', resolveTime: (now) => now),
      ByTimeQuickPreset(
        label: '+30m',
        resolveTime: (now) => _addMinutes(now, 30),
      ),
      ByTimeQuickPreset(
        label: '09:00',
        resolveTime: (_) => const TimeOfDay(hour: 9, minute: 0),
      ),
      ByTimeQuickPreset(
        label: '18:00',
        resolveTime: (_) => const TimeOfDay(hour: 18, minute: 0),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final style = ByTimePickerDefaults.resolveStyle(
      context,
      override: widget.style,
    );
    final accent = style.accentColor ?? ByTimePickerDefaults.defaultAccentColor;
    final surface = style.surfaceColor ?? const Color(0xFF1E293B);
    final bg = style.backgroundColor ?? const Color(0xFF0F172A);
    final border = style.borderColor ?? Colors.white12;

    final showPreview =
        widget.showPreview ?? (_activeLayout == ByTimePickerLayout.stepByStep);

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top bar: Layout switch & Step tabs
        if (widget.allowLayoutSwitch ||
            _activeLayout == ByTimePickerLayout.stepByStep) ...[
          _buildTopControls(style, accent, surface),
          const SizedBox(height: 10),
        ],

        // Range Start/End segmented header
        if (widget.mode == ByTimePickerMode.range) ...[
          _buildRangeHeader(style, accent, surface),
          const SizedBox(height: 10),
        ],

        // Quick presets strip
        if (widget.showQuickPresets) ...[
          _buildQuickPresetsRow(style, accent, surface),
          const SizedBox(height: 10),
        ],

        // Main body (multiWheel / stepByStep / analog)
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: _buildBody(style, accent, surface, showPreview),
        ),

        const SizedBox(height: 12),

        // Footer buttons
        _buildFooter(style, accent),
      ],
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ByTimePickerDefaults.defaultMaxWidth,
      ),
      child: Material(
        color: Colors.transparent,
        child: widget.embedded
            ? Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: column,
              )
            : Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: style.borderRadius ??
                      ByTimePickerDefaults.defaultBorderRadius,
                  border: Border.all(color: border, width: 1.0),
                ),
                child: column,
              ),
      ),
    );
  }

  Widget _buildTopControls(
    ByTimePickerStyle style,
    Color accent,
    Color surface,
  ) {
    final isAnalog = _activeLayout == ByTimePickerLayout.analog;
    final stepUnits = _stepUnits;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (widget.allowLayoutSwitch)
          SizedBox(
            width: 132,
            child: ByTabBar(
              tabs: const [
                ByTabItem(label: 'Wheel'),
                ByTabItem(label: 'Analog'),
              ],
              selectedIndex: isAnalog ? 1 : 0,
              onTabChanged: (index) {
                setState(() {
                  if (index == 1) {
                    _activeLayout = ByTimePickerLayout.analog;
                  } else {
                    _activeLayout = _lastWheelLayout;
                  }
                });
              },
              height: 32,
              padding: const EdgeInsets.all(3),
              backgroundColor: surface,
              indicatorColor: accent,
              selectedTextColor: Colors.white,
              unselectedTextColor: style.mutedTextColor,
              fontSize: 11,
              borderRadius: BorderRadius.circular(10),
              indicatorBorderRadius: BorderRadius.circular(8),
              enableLiquidMorphing: true,
              enableSelectionPulse: false,
            ),
          )
        else
          const SizedBox.shrink(),
        if (_activeLayout == ByTimePickerLayout.stepByStep)
          Flexible(
            child: SizedBox(
              width: widget.format == ByTimeFormat.h12 ? 156 : 112,
              child: ByTabBar(
                tabs: stepUnits
                    .map(
                      (u) => ByTabItem(
                        label: switch (u) {
                          ByTimeUnit.hour => 'HR',
                          ByTimeUnit.minute => 'MIN',
                          ByTimeUnit.period => 'AM/PM',
                          ByTimeUnit.second => 'SEC',
                        },
                      ),
                    )
                    .toList(),
                selectedIndex: _stepIndex.clamp(0, stepUnits.length - 1),
                onTabChanged: (i) => setState(() => _stepIndex = i),
                height: 32,
                padding: const EdgeInsets.all(3),
                backgroundColor: surface,
                indicatorColor: accent,
                selectedTextColor: Colors.white,
                unselectedTextColor: style.mutedTextColor,
                fontSize: 10.5,
                borderRadius: BorderRadius.circular(10),
                indicatorBorderRadius: BorderRadius.circular(8),
                enableLiquidMorphing: true,
                enableSelectionPulse: false,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRangeHeader(
    ByTimePickerStyle style,
    Color accent,
    Color surface,
  ) {
    final range = ByTimeRange(start: _startTime, end: _endTime);
    final dur = range.duration(allowOvernight: widget.allowOvernightRange);
    final hours = dur.inHours;
    final mins = dur.inMinutes % 60;
    final durLabel =
        '${hours}h ${mins.toString().padLeft(2, '0')}m${range.isOvernight && widget.allowOvernightRange ? ' (Overnight)' : ''}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ByTabBar(
          tabs: [
            ByTabItem(label: 'START  ${_formatTime(_startTime)}'),
            ByTabItem(label: 'END  ${_formatTime(_endTime)}'),
          ],
          selectedIndex: _activeRangeTab,
          onTabChanged: (i) => setState(() => _activeRangeTab = i),
          height: 38,
          padding: const EdgeInsets.all(3),
          backgroundColor: surface,
          indicatorColor: accent,
          selectedTextColor: Colors.white,
          unselectedTextColor: style.mutedTextColor,
          fontSize: 11.5,
          borderRadius: BorderRadius.circular(12),
          indicatorBorderRadius: BorderRadius.circular(9),
          enableLiquidMorphing: true,
          enableSelectionPulse: false,
        ),
        if (widget.showDurationBadge) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              durLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuickPresetsRow(
    ByTimePickerStyle style,
    Color accent,
    Color surface,
  ) {
    final presets = _resolvedPresets();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < presets.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            ByButton(
              variant: ByButtonVariant.filled,
              size: ByButtonSize.small,
              height: 30,
              borderRadius: BorderRadius.circular(999),
              backgroundColor: surface,
              foregroundColor: style.activeTextStyle?.color,
              onPressed: () {
                final now = TimeOfDay.now();
                final p = presets[i];
                if (widget.mode == ByTimePickerMode.range &&
                    p.resolveRange != null) {
                  final r = p.resolveRange!(now);
                  setState(() {
                    _startTime = _snapAndClampTime(r.start);
                    _endTime = _snapAndClampTime(r.end);
                  });
                  widget.onRangeChanged?.call(
                    ByTimeRange(start: _startTime, end: _endTime),
                  );
                } else if (p.resolveTime != null) {
                  _commitTime(p.resolveTime!(now));
                }
              },
              child: Text(
                presets[i].label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBody(
    ByTimePickerStyle style,
    Color accent,
    Color surface,
    bool showPreview,
  ) {
    if (_activeLayout == ByTimePickerLayout.analog) {
      return ByAnalogClockView(
        mode: widget.mode,
        format: widget.format,
        activeUnit: _activeAnalogUnit,
        startTime: _startTime,
        endTime: _endTime,
        activeRangeTab: _activeRangeTab,
        minuteInterval: _effectiveInterval,
        autoSwitchToMinute: widget.autoSwitchToMinute,
        allowOvernightRange: widget.allowOvernightRange,
        isTimeSelectable: _isTimeSelectable,
        enableDialPulse: widget.enableDialPulse,
        dialPulseColors: widget.dialPulseColors,
        dialPulseDuration: widget.dialPulseDuration,
        enableHaptics: widget.enableHaptics,
        style: style,
        onUnitChanged: (unit) => setState(() => _activeAnalogUnit = unit),
        onTimeChanged: _commitTime,
      );
    }

    final wheelArea = _activeLayout == ByTimePickerLayout.stepByStep
        ? _buildStepWheel(style)
        : _buildMultiWheel(style);

    if (!showPreview) return wheelArea;

    final preview = _buildPreviewPanel(style, accent, surface);
    switch (widget.previewPosition) {
      case ByTimePreviewPosition.top:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [preview, const SizedBox(height: 10), wheelArea],
        );
      case ByTimePreviewPosition.bottom:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [wheelArea, const SizedBox(height: 10), preview],
        );
      case ByTimePreviewPosition.left:
        return Row(
          children: [
            preview,
            const SizedBox(width: 10),
            Expanded(child: wheelArea),
          ],
        );
      case ByTimePreviewPosition.right:
        return Row(
          children: [
            Expanded(child: wheelArea),
            const SizedBox(width: 10),
            preview,
          ],
        );
    }
  }

  Widget _buildPreviewPanel(
    ByTimePickerStyle style,
    Color accent,
    Color surface,
  ) {
    final active = _activeTime;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.mode == ByTimePickerMode.range
                ? (_activeRangeTab == 0 ? 'START TIME' : 'END TIME')
                : 'SELECTED',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: style.mutedTextColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatTime(active),
            style: style.contextTextStyle?.copyWith(color: accent) ??
                TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildMultiWheel(ByTimePickerStyle style) {
    final use24h = widget.format == ByTimeFormat.h24;
    return SizedBox(
      height: ByTimePickerDefaults.defaultWheelViewportHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(child: _buildHourWheel(style, showPointer: true)),
          Expanded(child: _buildMinuteWheel(style, showPointer: false)),
          if (!use24h)
            Expanded(child: _buildPeriodWheel(style, showPointer: false)),
        ],
      ),
    );
  }

  Widget _buildStepWheel(ByTimePickerStyle style) {
    final unit = _stepUnits[_stepIndex.clamp(0, _stepUnits.length - 1)];
    return SizedBox(
      height: ByTimePickerDefaults.defaultWheelViewportHeight,
      child: switch (unit) {
        ByTimeUnit.hour => _buildHourWheel(style, showPointer: true),
        ByTimeUnit.minute => _buildMinuteWheel(style, showPointer: true),
        ByTimeUnit.period => _buildPeriodWheel(style, showPointer: true),
        ByTimeUnit.second => _buildMinuteWheel(style, showPointer: true),
      },
    );
  }

  Widget _buildHourWheel(ByTimePickerStyle style, {required bool showPointer}) {
    final active = _activeTime;
    final use24h = widget.format == ByTimeFormat.h24;
    final items = use24h
        ? [for (int h = 0; h < 24; h++) h.toString().padLeft(2, '0')]
        : [for (int h = 1; h <= 12; h++) h.toString().padLeft(2, '0')];

    final selectedIdx = use24h
        ? active.hour
        : ((active.hourOfPeriod == 0 ? 12 : active.hourOfPeriod) - 1);

    TimeOfDay candidateForIndex(int idx) {
      if (use24h) {
        return TimeOfDay(hour: idx, minute: active.minute);
      }
      final h12 = idx + 1;
      final isPm = active.period == DayPeriod.pm;
      final h24 = isPm ? (h12 == 12 ? 12 : h12 + 12) : (h12 == 12 ? 0 : h12);
      return TimeOfDay(hour: h24, minute: active.minute);
    }

    return ByRadialWheel(
      items: items,
      selectedIndex: selectedIdx,
      looping: true,
      curveDirection: _mapCurveDirection(widget.curveDirection),
      isFocusedColumn: _heldColumn == ByTimeUnit.hour,
      isDimmed: _heldColumn != null && _heldColumn != ByTimeUnit.hour,
      enableDepthBlur: widget.enableDepthBlur,
      maxBlurSigma: widget.maxBlurSigma,
      minEdgeOpacity: widget.minEdgeOpacity,
      wheelCurveRadius: widget.wheelCurveRadius,
      enableHaptics: widget.enableHaptics,
      pointerIcon: widget.pointerIcon,
      showPointer: showPointer,
      style: style.toDatePickerStyle(),
      onHoldChanged: (held) => setState(
        () => _heldColumn = held ? ByTimeUnit.hour : null,
      ),
      onWillChangeIndex: (idx) => _canCommitCandidate(candidateForIndex(idx)),
      onIndexChanged: (idx) => _commitTime(candidateForIndex(idx)),
    );
  }

  Widget _buildMinuteWheel(
    ByTimePickerStyle style, {
    required bool showPointer,
  }) {
    final active = _activeTime;
    final mins = _minuteValues;
    final items = [for (final m in mins) m.toString().padLeft(2, '0')];
    final currentIdx = mins.indexOf(active.minute).clamp(0, mins.length - 1);

    return ByRadialWheel(
      items: items,
      selectedIndex: currentIdx,
      looping: true,
      curveDirection: _mapCurveDirection(widget.curveDirection),
      isFocusedColumn: _heldColumn == ByTimeUnit.minute,
      isDimmed: _heldColumn != null && _heldColumn != ByTimeUnit.minute,
      enableDepthBlur: widget.enableDepthBlur,
      maxBlurSigma: widget.maxBlurSigma,
      minEdgeOpacity: widget.minEdgeOpacity,
      wheelCurveRadius: widget.wheelCurveRadius,
      enableHaptics: widget.enableHaptics,
      pointerIcon: widget.pointerIcon,
      showPointer: showPointer,
      style: style.toDatePickerStyle(),
      onHoldChanged: (held) => setState(
        () => _heldColumn = held ? ByTimeUnit.minute : null,
      ),
      onWillChangeIndex: (idx) => _canCommitCandidate(
        TimeOfDay(hour: active.hour, minute: mins[idx]),
      ),
      onIndexChanged: (idx) => _commitTime(
        TimeOfDay(hour: active.hour, minute: mins[idx]),
      ),
    );
  }

  Widget _buildPeriodWheel(
    ByTimePickerStyle style, {
    required bool showPointer,
  }) {
    final active = _activeTime;
    final selectedIdx = active.period == DayPeriod.am ? 0 : 1;

    TimeOfDay candidateForIndex(int idx) {
      final targetAm = idx == 0;
      if (targetAm && active.hour >= 12) {
        return TimeOfDay(hour: active.hour - 12, minute: active.minute);
      }
      if (!targetAm && active.hour < 12) {
        return TimeOfDay(hour: active.hour + 12, minute: active.minute);
      }
      return active;
    }

    return ByRadialWheel(
      items: const ['AM', 'PM'],
      selectedIndex: selectedIdx,
      looping: false,
      curveDirection: _mapCurveDirection(widget.curveDirection),
      isFocusedColumn: _heldColumn == ByTimeUnit.period,
      isDimmed: _heldColumn != null && _heldColumn != ByTimeUnit.period,
      enableDepthBlur: widget.enableDepthBlur,
      maxBlurSigma: widget.maxBlurSigma,
      minEdgeOpacity: widget.minEdgeOpacity,
      wheelCurveRadius: widget.wheelCurveRadius,
      enableHaptics: widget.enableHaptics,
      pointerIcon: widget.pointerIcon,
      showPointer: showPointer,
      style: style.toDatePickerStyle(),
      onHoldChanged: (held) => setState(
        () => _heldColumn = held ? ByTimeUnit.period : null,
      ),
      onWillChangeIndex: (idx) => _canCommitCandidate(candidateForIndex(idx)),
      onIndexChanged: (idx) => _commitTime(candidateForIndex(idx)),
    );
  }

  Widget _buildFooter(ByTimePickerStyle style, Color accent) {
    final isStep = _activeLayout == ByTimePickerLayout.stepByStep;
    final isFirstStep = _stepIndex == 0;
    final isLastStep = _stepIndex >= _stepUnits.length - 1;

    return Row(
      children: [
        Expanded(
          child: ByButton(
            variant: ByButtonVariant.ghost,
            height: 42,
            borderRadius: BorderRadius.circular(12),
            foregroundColor: style.mutedTextColor,
            onPressed: () {
              if (isStep && !isFirstStep) {
                setState(() => _stepIndex--);
              } else {
                widget.onCancel?.call();
              }
            },
            child: Text(
                isStep && !isFirstStep ? widget.backText : widget.cancelText),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ByButton(
            variant: ByButtonVariant.filled,
            height: 42,
            borderRadius: BorderRadius.circular(12),
            backgroundColor: accent,
            foregroundColor: Colors.white,
            onPressed: () {
              if (widget.enableHaptics) HapticFeedback.lightImpact();
              if (isStep && !isLastStep) {
                setState(() => _stepIndex++);
              } else if (widget.mode == ByTimePickerMode.range) {
                widget.onConfirmRange?.call(
                  ByTimeRange(start: _startTime, end: _endTime),
                );
              } else {
                widget.onConfirmTime?.call(_startTime);
              }
            },
            child: Text(
              isStep && !isLastStep ? widget.nextText : widget.confirmText,
            ),
          ),
        ),
      ],
    );
  }
}
