import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dynamic_border/by_dynamic_border.dart';
import '../dynamic_border/by_dynamic_border_layer.dart';
import '../tab_bar/by_tab_bar.dart';
import 'by_time_picker_defaults.dart';
import 'by_time_picker_enums.dart';
import 'by_time_picker_style.dart';

/// Interactive polar analog clock dial supporting 12-hour (`AM`/`PM`) and
/// dual-ring 24-hour selection, minute interval snapping, range arc highlights,
/// and `ByDynamicBorderLayer` pulse feedback.
class ByAnalogClockView extends StatefulWidget {
  /// Selection mode (`single` or `range`).
  final ByTimePickerMode mode;

  /// Clock format (`h12` or `h24`).
  final ByTimeFormat format;

  /// Currently active dial unit (`hour` or `minute`).
  final ByTimeUnit activeUnit;

  /// Current start (or single) time.
  final TimeOfDay startTime;

  /// Current end time (used in `range` mode).
  final TimeOfDay endTime;

  /// Active range tab (`0` = Start, `1` = End).
  final int activeRangeTab;

  /// Minute snap step (`1`, `5`, `10`, `15`, `30`).
  final int minuteInterval;

  /// Whether releasing the dial in hour mode automatically advances to minute mode.
  final bool autoSwitchToMinute;

  /// Whether overnight ranges (`end < start`) are permitted.
  final bool allowOvernightRange;

  /// Predicate returning whether a candidate [TimeOfDay] is selectable.
  final bool Function(TimeOfDay time) isTimeSelectable;

  /// Whether to emit a one-shot `ByDynamicBorderLayer` pulse around the dial on commit.
  final bool enableDialPulse;

  /// Optional gradient/solid colors for dial pulses.
  final List<Color>? dialPulseColors;

  /// Duration for dial pulses.
  final Duration? dialPulseDuration;

  /// Whether to emit light haptic feedback on value ticks.
  final bool enableHaptics;

  /// Resolved styling tokens.
  final ByTimePickerStyle style;

  /// Called when the user switches between `hour` and `minute` views.
  final ValueChanged<ByTimeUnit> onUnitChanged;

  /// Called when the active time changes via tap or drag.
  final ValueChanged<TimeOfDay> onTimeChanged;

  const ByAnalogClockView({
    super.key,
    required this.mode,
    required this.format,
    required this.activeUnit,
    required this.startTime,
    required this.endTime,
    required this.activeRangeTab,
    required this.minuteInterval,
    required this.autoSwitchToMinute,
    required this.allowOvernightRange,
    required this.isTimeSelectable,
    required this.enableDialPulse,
    required this.enableHaptics,
    required this.style,
    required this.onUnitChanged,
    required this.onTimeChanged,
    this.dialPulseColors,
    this.dialPulseDuration,
  });

  @override
  State<ByAnalogClockView> createState() => _ByAnalogClockViewState();
}

class _ByAnalogClockViewState extends State<ByAnalogClockView> {
  int _pulseVersion = 0;

  TimeOfDay get _activeTime =>
      widget.mode == ByTimePickerMode.range && widget.activeRangeTab == 1
          ? widget.endTime
          : widget.startTime;

  void _triggerPulse() {
    if (!widget.enableDialPulse) return;
    setState(() => _pulseVersion++);
  }

  void _handlePeriodToggle(int index) {
    final targetPeriod = index == 0 ? DayPeriod.am : DayPeriod.pm;
    final current = _activeTime;
    if (current.period == targetPeriod) return;
    final nextHour = targetPeriod == DayPeriod.am
        ? (current.hour >= 12 ? current.hour - 12 : current.hour)
        : (current.hour < 12 ? current.hour + 12 : current.hour);
    final candidate = TimeOfDay(hour: nextHour, minute: current.minute);
    if (!widget.isTimeSelectable(candidate)) {
      if (widget.enableHaptics) HapticFeedback.heavyImpact();
      return;
    }
    if (widget.enableHaptics) HapticFeedback.selectionClick();
    widget.onTimeChanged(candidate);
    _triggerPulse();
  }

  void _handleDialInteraction(
    Offset localPosition,
    double dialSize, {
    required bool isEnd,
  }) {
    final center = Offset(dialSize / 2, dialSize / 2);
    final delta = localPosition - center;
    final distance = delta.distance;
    final outerRadius = dialSize / 2;

    // Angle in radians clockwise from 12 o'clock (0..2*pi)
    var angle = math.atan2(delta.dx, -delta.dy);
    if (angle < 0) angle += 2 * math.pi;

    final current = _activeTime;
    final isHour = widget.activeUnit == ByTimeUnit.hour;

    if (isHour) {
      final stepAngle = (2 * math.pi) / 12;
      final sector = ((angle + stepAngle / 2) ~/ stepAngle) % 12;

      int nextHour;
      if (widget.format == ByTimeFormat.h24) {
        final isInnerRing = distance < outerRadius * 0.56;
        nextHour = isInnerRing ? (sector + 12) % 24 : sector;
        // 12 o'clock outer = 00, inner = 12
        if (sector == 0) {
          nextHour = isInnerRing ? 12 : 0;
        }
      } else {
        final isPm = current.period == DayPeriod.pm;
        nextHour = isPm ? (sector == 0 ? 12 : sector + 12) : sector;
      }

      final candidate = TimeOfDay(hour: nextHour, minute: current.minute);
      if (candidate != current) {
        if (widget.isTimeSelectable(candidate)) {
          if (widget.enableHaptics) HapticFeedback.selectionClick();
          widget.onTimeChanged(candidate);
        } else if (isEnd && widget.enableHaptics) {
          HapticFeedback.heavyImpact();
        }
      }
    } else {
      final rawMinute = ((angle / (2 * math.pi)) * 60).round() % 60;
      final step = widget.minuteInterval.clamp(1, 30);
      final snapped = (((rawMinute + step / 2) ~/ step) * step) % 60;
      final candidate = TimeOfDay(hour: current.hour, minute: snapped);

      if (candidate != current) {
        if (widget.isTimeSelectable(candidate)) {
          if (widget.enableHaptics) HapticFeedback.selectionClick();
          widget.onTimeChanged(candidate);
        } else if (isEnd && widget.enableHaptics) {
          HapticFeedback.heavyImpact();
        }
      }
    }

    if (isEnd) {
      _finishDialInteraction();
    }
  }

  void _finishDialInteraction() {
    _triggerPulse();
    if (widget.activeUnit == ByTimeUnit.hour && widget.autoSwitchToMinute) {
      widget.onUnitChanged(ByTimeUnit.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _activeTime;
    final style = widget.style;
    final accent = style.accentColor ?? ByTimePickerDefaults.defaultAccentColor;
    final surface = style.surfaceColor ?? const Color(0xFF1E293B);
    final isHour = widget.activeUnit == ByTimeUnit.hour;
    final use24h = widget.format == ByTimeFormat.h24;

    final hourLabel = use24h
        ? active.hour.toString().padLeft(2, '0')
        : (active.hourOfPeriod == 0 ? 12 : active.hourOfPeriod)
            .toString()
            .padLeft(2, '0');
    final minuteLabel = active.minute.toString().padLeft(2, '0');

    final dialSize = ByTimePickerDefaults.defaultDialSize;
    final pulseColors = widget.dialPulseColors ??
        style.dialPulseColors ??
        [accent, const Color(0xFF38BDF8)];
    final pulseDuration = widget.dialPulseDuration ??
        style.dialPulseDuration ??
        const Duration(milliseconds: 1400);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Digital readout & AM/PM toggle header
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _DigitalUnitPill(
              text: hourLabel,
              isActive: isHour,
              accent: accent,
              surface: surface,
              textColor: style.activeTextStyle?.color ?? Colors.white,
              onTap: () => widget.onUnitChanged(ByTimeUnit.hour),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                ':',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: style.mutedTextColor,
                ),
              ),
            ),
            _DigitalUnitPill(
              text: minuteLabel,
              isActive: !isHour,
              accent: accent,
              surface: surface,
              textColor: style.activeTextStyle?.color ?? Colors.white,
              onTap: () => widget.onUnitChanged(ByTimeUnit.minute),
            ),
            if (!use24h) ...[
              const SizedBox(width: 12),
              SizedBox(
                width: 96,
                child: ByTabBar(
                  tabs: const [
                    ByTabItem(label: 'AM'),
                    ByTabItem(label: 'PM'),
                  ],
                  selectedIndex: active.period == DayPeriod.am ? 0 : 1,
                  onTabChanged: _handlePeriodToggle,
                  height: 36,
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
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),

        // Polar analog dial with non-interrupting ByDynamicBorderLayer overlay
        Center(
          child: SizedBox(
            width: dialSize,
            height: dialSize,
            child: Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanDown: (d) => _handleDialInteraction(
                    d.localPosition,
                    dialSize,
                    isEnd: false,
                  ),
                  onPanStart: (d) => _handleDialInteraction(
                    d.localPosition,
                    dialSize,
                    isEnd: false,
                  ),
                  onPanUpdate: (d) => _handleDialInteraction(
                    d.localPosition,
                    dialSize,
                    isEnd: false,
                  ),
                  onPanEnd: (_) => _finishDialInteraction(),
                  onTapUp: (_) => _finishDialInteraction(),
                  child: CustomPaint(
                    size: Size.square(dialSize),
                    painter: _AnalogDialPainter(
                      mode: widget.mode,
                      format: widget.format,
                      activeUnit: widget.activeUnit,
                      startTime: widget.startTime,
                      endTime: widget.endTime,
                      activeTime: active,
                      allowOvernightRange: widget.allowOvernightRange,
                      isTimeSelectable: widget.isTimeSelectable,
                      style: style,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: ByDynamicBorderLayer(
                      key: ValueKey('analog_dial_pulse_$_pulseVersion'),
                      config: ByDynamicBorder(
                        enabled: widget.enableDialPulse && _pulseVersion > 0,
                        colors: pulseColors,
                        width: 2.0,
                        duration: pulseDuration,
                        repeatCount: 1,
                        autoStart: true,
                      ),
                      borderRadius: BorderRadius.circular(dialSize / 2),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DigitalUnitPill extends StatelessWidget {
  final String text;
  final bool isActive;
  final Color accent;
  final Color surface;
  final Color textColor;
  final VoidCallback onTap;

  const _DigitalUnitPill({
    required this.text,
    required this.isActive,
    required this.accent,
    required this.surface,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? accent.withValues(alpha: 0.16) : surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? accent : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: isActive ? accent : textColor,
          ),
        ),
      ),
    );
  }
}

class _AnalogDialPainter extends CustomPainter {
  final ByTimePickerMode mode;
  final ByTimeFormat format;
  final ByTimeUnit activeUnit;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final TimeOfDay activeTime;
  final bool allowOvernightRange;
  final bool Function(TimeOfDay time) isTimeSelectable;
  final ByTimePickerStyle style;

  const _AnalogDialPainter({
    required this.mode,
    required this.format,
    required this.activeUnit,
    required this.startTime,
    required this.endTime,
    required this.activeTime,
    required this.allowOvernightRange,
    required this.isTimeSelectable,
    required this.style,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final accent = style.accentColor ?? ByTimePickerDefaults.defaultAccentColor;
    final bg = style.dialBackgroundColor ?? const Color(0xFF1E293B);
    final ringColor = style.dialRingColor ?? Colors.white24;
    final handColor = style.dialHandColor ?? accent;
    final textColor = style.activeTextStyle?.color ?? Colors.white;
    final muted = style.mutedTextColor ?? Colors.white54;
    final selectedText = style.dialSelectedTextColor ?? Colors.white;

    // 1. Dial face background + subtle border ring
    canvas.drawCircle(center, radius, Paint()..color = bg);
    canvas.drawCircle(
      center,
      radius - 0.5,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // 2. Range arc highlight when in range mode & hour unit
    final isHour = activeUnit == ByTimeUnit.hour;
    if (mode == ByTimePickerMode.range && isHour) {
      final startSweepIdx = startTime.hour % 12;
      final endSweepIdx = endTime.hour % 12;
      final startAngle = -math.pi / 2 + (startSweepIdx / 12) * 2 * math.pi;
      var sweep = ((endSweepIdx - startSweepIdx) / 12) * 2 * math.pi;
      if (sweep < 0) sweep += 2 * math.pi;
      if (sweep > 0) {
        final arcPaint = Paint()
          ..color = style.dialRangeArcColor ?? accent.withValues(alpha: 0.18)
          ..style = PaintingStyle.fill;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius - 8),
          startAngle,
          sweep,
          true,
          arcPaint,
        );
      }
    }

    // 3. 60 fine perimeter ticks
    final tickPaint = Paint()..strokeCap = StrokeCap.round;
    for (int i = 0; i < 60; i++) {
      final isMajor = i % 5 == 0;
      final angle = -math.pi / 2 + (i / 60) * 2 * math.pi;
      final outer = radius - 3;
      final inner = radius - (isMajor ? 9 : 6);
      tickPaint
        ..color = ringColor.withValues(alpha: isMajor ? 0.55 : 0.25)
        ..strokeWidth = isMajor ? 1.5 : 1.0;
      canvas.drawLine(
        center + Offset(math.cos(angle), math.sin(angle)) * inner,
        center + Offset(math.cos(angle), math.sin(angle)) * outer,
        tickPaint,
      );
    }

    // 4. Compute active hand angle & tip radius
    final outerLabelRadius = radius - 26;
    final innerLabelRadius = radius * 0.50;
    double handAngle;
    double handRadius;

    if (isHour) {
      if (format == ByTimeFormat.h24) {
        final isInner = activeTime.hour >= 12;
        final sector = activeTime.hour % 12;
        handAngle = -math.pi / 2 + (sector / 12) * 2 * math.pi;
        handRadius = isInner ? innerLabelRadius : outerLabelRadius;
      } else {
        final sector = activeTime.hourOfPeriod; // 0..11
        handAngle = -math.pi / 2 + (sector / 12) * 2 * math.pi;
        handRadius = outerLabelRadius;
      }
    } else {
      handAngle = -math.pi / 2 + (activeTime.minute / 60) * 2 * math.pi;
      handRadius = outerLabelRadius;
    }

    final tip =
        center + Offset(math.cos(handAngle), math.sin(handAngle)) * handRadius;

    // 5. Hand line, center pivot, and selected bubble
    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = handColor
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 4.5, Paint()..color = handColor);
    canvas.drawCircle(tip, 16, Paint()..color = handColor);

    if (!isHour && activeTime.minute % 5 != 0) {
      canvas.drawCircle(tip, 3.0, Paint()..color = selectedText);
    }

    // 6. Labels
    if (isHour) {
      for (int i = 0; i < 12; i++) {
        final angle = -math.pi / 2 + (i / 12) * 2 * math.pi;
        final outerHour = format == ByTimeFormat.h24
            ? i
            : (activeTime.period == DayPeriod.pm ? (i == 0 ? 12 : i + 12) : i);
        final outerLabel = format == ByTimeFormat.h24
            ? i.toString().padLeft(2, '0')
            : (i == 0 ? '12' : '$i');
        final isSelectedOuter = activeTime.hour == outerHour;
        final isEnabledOuter = isTimeSelectable(
          TimeOfDay(hour: outerHour, minute: activeTime.minute),
        );

        _drawDialText(
          canvas,
          outerLabel,
          center + Offset(math.cos(angle), math.sin(angle)) * outerLabelRadius,
          isSelectedOuter
              ? selectedText
              : (isEnabledOuter ? textColor : muted.withValues(alpha: 0.35)),
          fontSize: 13.5,
          bold: isSelectedOuter,
        );

        if (format == ByTimeFormat.h24) {
          final innerHour = i + 12;
          final innerLabel = innerHour.toString().padLeft(2, '0');
          final isSelectedInner = activeTime.hour == innerHour;
          final isEnabledInner = isTimeSelectable(
            TimeOfDay(hour: innerHour, minute: activeTime.minute),
          );
          _drawDialText(
            canvas,
            innerLabel,
            center +
                Offset(math.cos(angle), math.sin(angle)) * innerLabelRadius,
            isSelectedInner
                ? selectedText
                : (isEnabledInner ? muted : muted.withValues(alpha: 0.3)),
            fontSize: 11.5,
            bold: isSelectedInner,
          );
        }
      }
    } else {
      for (int i = 0; i < 12; i++) {
        final minute = i * 5;
        final angle = -math.pi / 2 + (i / 12) * 2 * math.pi;
        final isSelected = activeTime.minute == minute;
        final isEnabled = isTimeSelectable(
          TimeOfDay(hour: activeTime.hour, minute: minute),
        );
        _drawDialText(
          canvas,
          minute.toString().padLeft(2, '0'),
          center + Offset(math.cos(angle), math.sin(angle)) * outerLabelRadius,
          isSelected
              ? selectedText
              : (isEnabled ? textColor : muted.withValues(alpha: 0.35)),
          fontSize: 13.5,
          bold: isSelected,
        );
      }
    }
  }

  void _drawDialText(
    Canvas canvas,
    String text,
    Offset center,
    Color color, {
    required double fontSize,
    required bool bold,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _AnalogDialPainter oldDelegate) {
    return oldDelegate.mode != mode ||
        oldDelegate.format != format ||
        oldDelegate.activeUnit != activeUnit ||
        oldDelegate.startTime != startTime ||
        oldDelegate.endTime != endTime ||
        oldDelegate.activeTime != activeTime ||
        oldDelegate.allowOvernightRange != allowOvernightRange ||
        oldDelegate.style != style;
  }
}
