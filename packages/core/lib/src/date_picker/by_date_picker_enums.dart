/// Enums for [ByDatePicker] selection modes, radial units, and range validation behavior.
library;

/// Selection mode for [ByDatePicker].
enum ByDatePickerMode {
  /// Selects a single [DateTime] without a segmented range header.
  single,

  /// Selects a [DateTimeRange] with a segmented START / END toggle header.
  range,
}

/// Active time unit controlled by the radial curved wheel.
enum ByDateUnit {
  /// Day of month (`1..daysInMonth`).
  day,

  /// Calendar month (`1..12`).
  month,

  /// Calendar year (`firstDate.year..lastDate.year`).
  year,
}

/// Validation strategy when adjusting Start or End dates in [ByDatePickerMode.range].
enum ByDateRangeBehavior {
  /// Automatically pushes the paired date forward/backward so Start <= End.
  autoPush,

  /// Prevents scrolling End before Start (or Start past End) with haptic feedback.
  hardClamp,
}

/// Horizontal curvature direction for [ByRadialWheel].
enum ByDateWheelCurveDirection {
  /// Curves like `)` — focused center protrudes right, edges curve left (default).
  right,

  /// Straight vertical column `|` — no horizontal arc or tilt.
  straight,

  /// Curves like `(` — focused center sits leftmost, edges curve right.
  left,
}

/// Column ordering format for [ByDatePicker].
enum ByDateFormatOrder {
  /// Day | Month | Year (e.g. `18 DEC 2026`).
  dmy,

  /// Month | Day | Year (e.g. `DEC 18 2026`).
  mdy,

  /// Year | Month | Day (e.g. `2026 DEC 18`).
  ymd,
}

/// Wheel presentation layout for [ByDatePicker].
enum ByDatePickerLayout {
  /// Displays Day, Month, and Year wheels side-by-side simultaneously.
  multiWheel,

  /// Guides the user through one unit at a time with Next / Back / Confirm steps.
  stepByStep,

  /// Displays a scrollable calendar grid with Month/Year quick switchers.
  calendar,
}

/// Placement of the value & weekday preview panel relative to the wheel(s).
enum ByDatePreviewPosition {
  /// Placed to the right of the wheel (default).
  right,

  /// Placed to the left of the wheel.
  left,

  /// Placed above the wheel.
  top,

  /// Placed below the wheel.
  bottom,
}
