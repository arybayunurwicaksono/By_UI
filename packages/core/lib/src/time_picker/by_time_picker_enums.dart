// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Selection mode for [ByTimePicker].
enum ByTimePickerMode {
  /// Selects a single [TimeOfDay] without a segmented range header.
  single,

  /// Selects a [ByTimeRange] with a segmented START / END toggle header.
  range,
}

/// Presentation layout for [ByTimePicker].
enum ByTimePickerLayout {
  /// Displays Hour, Minute, (optional Second), and AM/PM radial wheels side-by-side.
  multiWheel,

  /// Guides the user through one unit at a time with Next / Back / Confirm steps.
  stepByStep,

  /// Displays an interactive analog clock dial with tap/drag hand & AM/PM toggle.
  analog,
}

/// Hour clock format for [ByTimePicker].
enum ByTimeFormat {
  /// 12-hour clock (`1..12`) with `AM` / `PM` period selector.
  h12,

  /// 24-hour clock (`00..23`) without `AM` / `PM`.
  h24,
}

/// Meridiem period for 12-hour clock mode.
enum ByTimePeriod {
  /// Ante meridiem (`00:00..11:59`).
  am,

  /// Post meridiem (`12:00..23:59`).
  pm,
}

/// Active time unit controlled by wheel, step-by-step, or analog dial.
enum ByTimeUnit {
  /// Hour unit.
  hour,

  /// Minute unit.
  minute,

  /// Second unit (used when `showSeconds` is enabled in wheel layouts).
  second,

  /// Meridiem period (`AM` / `PM`) in 12-hour mode.
  period,
}

/// Validation strategy when adjusting Start or End times in [ByTimePickerMode.range].
enum ByTimeRangeBehavior {
  /// Automatically pushes the paired time forward/backward so Start <= End.
  autoPush,

  /// Prevents moving End before Start (or Start past End) with haptic feedback.
  hardClamp,
}

/// Horizontal curvature direction for radial time wheels.
enum ByTimeWheelCurveDirection {
  /// Curves like `)` — focused center protrudes right, edges curve left (default).
  right,

  /// Straight vertical column `|` — no horizontal arc or tilt.
  straight,

  /// Curves like `(` — focused center sits leftmost, edges curve right.
  left,
}

/// Placement of the value & period preview panel relative to the wheel(s).
enum ByTimePreviewPosition {
  /// Placed to the right of the wheel (default).
  right,

  /// Placed to the left of the wheel.
  left,

  /// Placed above the wheel.
  top,

  /// Placed below the wheel.
  bottom,
}

/// Represents a start-to-end time range selected by [ByTimePicker].
@immutable
class ByTimeRange {
  /// Start time of the range.
  final TimeOfDay start;

  /// End time of the range.
  final TimeOfDay end;

  const ByTimeRange({
    required this.start,
    required this.end,
  });

  /// Start time in total minutes since `00:00`.
  int get startMinutes => start.hour * 60 + start.minute;

  /// End time in total minutes since `00:00`.
  int get endMinutes => end.hour * 60 + end.minute;

  /// Whether [end] falls on the next day (`endMinutes < startMinutes`).
  bool get isOvernight => endMinutes < startMinutes;

  /// Computes the elapsed [Duration] between [start] and [end].
  ///
  /// When [allowOvernight] is `true` and [end] is earlier than [start], wraps
  /// across midnight (`+24h`).
  Duration duration({bool allowOvernight = false}) {
    var diff = endMinutes - startMinutes;
    if (diff < 0 && allowOvernight) {
      diff += 24 * 60;
    }
    return Duration(minutes: diff < 0 ? 0 : diff);
  }

  /// Formats this range as `HH:mm – HH:mm` or `h:mm AM – h:mm PM`.
  String format({bool use24h = false}) {
    return '${_formatSingle(start, use24h: use24h)} – ${_formatSingle(end, use24h: use24h)}';
  }

  static String _formatSingle(TimeOfDay t, {required bool use24h}) {
    final m = t.minute.toString().padLeft(2, '0');
    if (use24h) {
      return '${t.hour.toString().padLeft(2, '0')}:$m';
    }
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    final h12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    return '$h12:$m $period';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ByTimeRange && other.start == start && other.end == end;
  }

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'ByTimeRange(start: $start, end: $end)';
}

/// Quick shortcut preset item for [ByTimePicker].
class ByTimeQuickPreset {
  /// Display label on the preset chip (e.g. `Now`, `+30m`, `09:00`).
  final String label;

  /// Resolves a single time relative to `now`.
  final TimeOfDay Function(TimeOfDay now)? resolveTime;

  /// Resolves a time range relative to `now`.
  final ByTimeRange Function(TimeOfDay now)? resolveRange;

  const ByTimeQuickPreset({
    required this.label,
    this.resolveTime,
    this.resolveRange,
  });
}
