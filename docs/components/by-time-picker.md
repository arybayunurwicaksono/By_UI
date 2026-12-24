# ByTimePicker

Tactile time & range picker supporting 3-column radial wheels (`multiWheel`), guided 1-by-1 selection (`stepByStep`), and an interactive analog clock dial (`analog`), with 12h/24h formats, overnight ranges, and anchored popovers.

| Radial Wheels | Analog Dial |
| :---: | :---: |
| ![Radial Wheels](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/0.2.7/ByTimePicker%20-%20wheels.png) | ![Analog Dial](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/0.2.7/ByTimePicker%20-%20analog.png) |

## Single Time Modal

```dart
final pickedTime = await ByTimePicker.show(
  context,
  layout: ByTimePickerLayout.analog,
  allowLayoutSwitch: true,
  format: ByTimeFormat.h12,
  minuteInterval: 5,
  enableDialPulse: true,
  showQuickPresets: true,
  onTimeChanged: (time) => debugPrint('Selected: $time'),
);
```

## Range Picker & Anchored Popover

```dart
// Range modal with overnight support and duration badge
final pickedRange = await ByTimePicker.showRange(
  context,
  layout: ByTimePickerLayout.multiWheel,
  allowOvernightRange: true,
  showDurationBadge: true,
  rangeBehavior: ByTimeRangeBehavior.autoPush,
);

// Target-anchored popover (auto-falls back to dialog on tight screens)
final popoverTime = await ByTimePicker.showPopover(
  context,
  layout: ByTimePickerLayout.analog,
);
```

## Key Features

- **Layouts (`ByTimePickerLayout`)**: `multiWheel`, `stepByStep`, `analog` (`ByAnalogClockView`).
- **Formats & Intervals**: `ByTimeFormat.h12` (`AM`/`PM`) and `ByTimeFormat.h24`, `minuteInterval` (`1`, `5`, `10`, `15`, `30`).
- **Time Restrictions**: `minTime`, `maxTime`, `disableFutureTimes`, `disablePastTimes`, and `selectableTimePredicate`.
- **Range & Popover**: `ByTimeRange` (`autoPush` / `hardClamp`), `allowOvernightRange`, `showDurationBadge`, `showPopover`, and `showRangePopover`.
