# ByDatePicker

Tactile date & range picker supporting 3-column radial wheels (`multiWheel`), guided 1-by-1 selection (`stepByStep`), and scrollable calendars (`calendar`).

| Wheel & Calendar | Step-by-Step |
| :---: | :---: |
| ![Wheel & Calendar](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_date_picker_wheel_calendar.gif) | ![Step-by-Step](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_date_picker_step_by_step.gif) |

## Single Date Modal

```dart
final pickedDate = await ByDatePicker.show(
  context,
  layout: ByDatePickerLayout.multiWheel,
  allowLayoutSwitch: true,
  disableFutureDates: true,
  maxPastDuration: const Duration(days: 90),
  showQuickPresets: true,
  onDateChanged: (date) => debugPrint('Selected: $date'),
);
```

## Range Picker in Calendar Mode

```dart
final pickedRange = await ByDatePicker.showRange(
  context,
  layout: ByDatePickerLayout.calendar,
  calendarScrollDirection: Axis.horizontal,
  enableCellPulse: true,
  rangeBehavior: ByDateRangeBehavior.autoPush,
);
```

## Anchored Popover

```dart
final popoverDate = await ByDatePicker.showPopover(
  context,
  layout: ByDatePickerLayout.calendar,
  disableFutureDates: true,
);
```

## Key Features

- **Layouts (`ByDatePickerLayout`)**: `multiWheel`, `stepByStep`, `calendar`.
- **Curvature & Order**: `ByDateWheelCurveDirection` (`right`, `straight`, `left`) and `ByDateFormatOrder` (`dmy`, `mdy`, `ymd`).
- **Date Restrictions**: `disableFutureDates`, `disablePastDates`, `maxPastDuration`, `maxFutureDuration`, and `selectableDayPredicate`.
- **Quick Presets & Navigation**: Built-in `Today` / `Yesterday` / `Tomorrow` / `Last 7 Days` presets and `Jump to Today` action.
