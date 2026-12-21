import 'dart:ui' show PointerDeviceKind;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dynamic_border/by_dynamic_border.dart';
import '../dynamic_border/by_dynamic_border_layer.dart';
import '../tab_bar/by_tab_bar.dart';
import 'by_date_picker_enums.dart';
import 'by_date_picker_style.dart';

enum _CalendarSubView { day, month, year }

/// Scrollable calendar grid view with `ByTabBar` quick Month/Year switcher,
/// `Jump to Today` action, connected range highlights (including Start & End),
/// and customizable `ByDynamicBorderLayer` selection & range pulses.
class ByCalendarView extends StatefulWidget {
  /// Current picker mode (`single` or `range`).
  final ByDatePickerMode mode;

  /// Active selected start (or single) date.
  final DateTime startDate;

  /// Active selected end date (for range mode).
  final DateTime endDate;

  /// Earliest selectable date.
  final DateTime firstDate;

  /// Latest selectable date.
  final DateTime lastDate;

  /// Active range tab (`0` = Start, `1` = End).
  final int activeRangeTab;

  /// Optional custom day predicate.
  final bool Function(DateTime date)? selectableDayPredicate;

  /// Scroll axis for month navigation (`Axis.horizontal` or `Axis.vertical`).
  final Axis scrollDirection;

  /// First day of week (`DateTime.monday`..`DateTime.sunday`).
  final int firstDayOfWeek;

  /// Whether tapping a date or updating a range fires a one-shot `ByDynamicBorderLayer` pulse.
  final bool enableCellPulse;

  /// Optional gradient/solid colors for cell & range pulses.
  final List<Color>? cellPulseColors;

  /// Duration for cell & range pulses.
  final Duration? cellPulseDuration;

  /// Whether to emit light haptic feedback on selection.
  final bool enableHaptics;

  /// Resolved styling tokens.
  final ByDatePickerStyle style;

  /// Incremented when an external action (e.g. quick preset) requests jumping to the active date's month.
  final int navigationEpoch;

  /// Called when the user taps an enabled day cell.
  final ValueChanged<DateTime> onDateSelected;

  const ByCalendarView({
    super.key,
    required this.mode,
    required this.startDate,
    required this.endDate,
    required this.firstDate,
    required this.lastDate,
    required this.activeRangeTab,
    required this.scrollDirection,
    required this.firstDayOfWeek,
    required this.enableCellPulse,
    required this.enableHaptics,
    required this.style,
    required this.onDateSelected,
    this.navigationEpoch = 0,
    this.cellPulseColors,
    this.cellPulseDuration,
    this.selectableDayPredicate,
  });

  @override
  State<ByCalendarView> createState() => _ByCalendarViewState();
}

class _ByCalendarViewState extends State<ByCalendarView> {
  static const List<String> _monthNames = [
    'JANUARY',
    'FEBRUARY',
    'MARCH',
    'APRIL',
    'MAY',
    'JUNE',
    'JULY',
    'AUGUST',
    'SEPTEMBER',
    'OCTOBER',
    'NOVEMBER',
    'DECEMBER',
  ];

  static const List<String> _shortMonths = [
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

  static const List<String> _weekdayLabels = [
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];

  PageController? _pageController;
  ScrollController? _verticalController;

  late DateTime _displayedMonth;
  _CalendarSubView _subView = _CalendarSubView.day;
  DateTime? _hoveredDate;
  int _pulseGeneration = 0;
  int _rangePulseGeneration = 0;
  DateTime? _lastPulsedDate;
  int? _lastPulsedMonth;
  int? _lastPulsedYear;

  int get _totalMonths {
    return ((widget.lastDate.year - widget.firstDate.year) * 12) +
        (widget.lastDate.month - widget.firstDate.month) +
        1;
  }

  int _monthIndex(DateTime month) {
    final idx = ((month.year - widget.firstDate.year) * 12) +
        (month.month - widget.firstDate.month);
    return idx.clamp(0, _totalMonths - 1);
  }

  DateTime _monthFromIndex(int index) {
    final totalMonths =
        (widget.firstDate.year * 12 + (widget.firstDate.month - 1)) + index;
    final year = totalMonths ~/ 12;
    final month = (totalMonths % 12) + 1;
    return DateTime(year, month, 1);
  }

  @override
  void initState() {
    super.initState();
    final focusDate =
        widget.activeRangeTab == 1 && widget.mode == ByDatePickerMode.range
            ? widget.endDate
            : widget.startDate;
    _displayedMonth = DateTime(focusDate.year, focusDate.month, 1);
    _initControllers();
  }

  void _initControllers() {
    final initialIdx = _monthIndex(_displayedMonth);
    if (widget.scrollDirection == Axis.horizontal) {
      _pageController = PageController(initialPage: initialIdx);
    } else {
      _verticalController = ScrollController(
        initialScrollOffset: initialIdx * 268.0,
      );
    }
  }

  @override
  void didUpdateWidget(covariant ByCalendarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scrollDirection != oldWidget.scrollDirection) {
      _pageController?.dispose();
      _pageController = null;
      _verticalController?.dispose();
      _verticalController = null;
      _initControllers();
    }
    if (widget.mode == ByDatePickerMode.range &&
        (!_isSameDay(widget.startDate, oldWidget.startDate) ||
            !_isSameDay(widget.endDate, oldWidget.endDate))) {
      _rangePulseGeneration++;
    }

    final oldFocus = (oldWidget.activeRangeTab == 1 &&
            oldWidget.mode == ByDatePickerMode.range)
        ? oldWidget.endDate
        : oldWidget.startDate;
    final newFocus =
        (widget.activeRangeTab == 1 && widget.mode == ByDatePickerMode.range)
            ? widget.endDate
            : widget.startDate;

    if (widget.navigationEpoch != oldWidget.navigationEpoch ||
        !_isSameDay(oldFocus, newFocus) ||
        oldWidget.activeRangeTab != widget.activeRangeTab) {
      if (newFocus.year != _displayedMonth.year ||
          newFocus.month != _displayedMonth.month) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _jumpToMonth(DateTime(newFocus.year, newFocus.month, 1));
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    _verticalController?.dispose();
    super.dispose();
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isDateEnabled(DateTime date) {
    final clean = _dateOnly(date);
    final minD = _dateOnly(widget.firstDate);
    final maxD = _dateOnly(widget.lastDate);
    if (clean.isBefore(minD) || clean.isAfter(maxD)) return false;
    if (widget.selectableDayPredicate != null &&
        !widget.selectableDayPredicate!(clean)) {
      return false;
    }
    return true;
  }

  List<Color> _effectivePulseColors(ByDatePickerStyle style) {
    return widget.cellPulseColors ??
        style.cellPulseColors ??
        [style.accentColor!, const Color(0xFF6366F1)];
  }

  Duration _effectivePulseDuration(ByDatePickerStyle style,
      {bool isRange = false}) {
    if (widget.cellPulseDuration != null) return widget.cellPulseDuration!;
    if (style.cellPulseDuration != null) return style.cellPulseDuration!;
    return isRange
        ? const Duration(milliseconds: 1600)
        : const Duration(milliseconds: 1000);
  }

  void _jumpToMonth(DateTime targetMonth) {
    final idx = _monthIndex(targetMonth);
    final normalized = _monthFromIndex(idx);
    setState(() {
      _displayedMonth = normalized;
      _subView = _CalendarSubView.day;
    });
    if (widget.scrollDirection == Axis.horizontal &&
        _pageController != null &&
        _pageController!.hasClients) {
      _pageController!.animateToPage(
        idx,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    } else if (widget.scrollDirection == Axis.vertical &&
        _verticalController != null &&
        _verticalController!.hasClients) {
      _verticalController!.animateTo(
        idx * 268.0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _jumpToToday() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (widget.enableHaptics) {
      HapticFeedback.lightImpact();
    }
    _jumpToMonth(DateTime(today.year, today.month, 1));
    if (_isDateEnabled(today)) {
      setState(() {
        _lastPulsedDate = today;
        _pulseGeneration++;
        if (widget.mode == ByDatePickerMode.range) {
          _rangePulseGeneration++;
        }
      });
      widget.onDateSelected(today);
    }
  }

  Widget _buildHeader(ByDatePickerStyle style) {
    final accent = style.accentColor!;
    final selectedFg = accent.computeLuminance() > 0.6
        ? const Color(0xFF0F172A)
        : Colors.white;

    final currentIdx = _monthIndex(_displayedMonth);
    final canPrev = currentIdx > 0;
    final canNext = currentIdx < _totalMonths - 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _subView = _subView == _CalendarSubView.day
                              ? _CalendarSubView.month
                              : _CalendarSubView.day;
                        });
                      },
                      child: Text(
                        '${_monthNames[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style.contextTextStyle?.copyWith(
                          fontSize: 14.5,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  GestureDetector(
                    onTap: _jumpToToday,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 3.0,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(99.0),
                      ),
                      child: Text(
                        'Today',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_subView == _CalendarSubView.day &&
                widget.scrollDirection == Axis.horizontal) ...[
              _navArrow(
                icon: Icons.chevron_left_rounded,
                enabled: canPrev,
                style: style,
                onTap: () => _jumpToMonth(_monthFromIndex(currentIdx - 1)),
              ),
              const SizedBox(width: 4.0),
              _navArrow(
                icon: Icons.chevron_right_rounded,
                enabled: canNext,
                style: style,
                onTap: () => _jumpToMonth(_monthFromIndex(currentIdx + 1)),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8.0),
        ByTabBar(
          tabs: const [
            ByTabItem(label: 'DAY'),
            ByTabItem(label: 'MONTH'),
            ByTabItem(label: 'YEAR'),
          ],
          selectedIndex: _subView.index,
          height: 32.0,
          fontSize: 10.5,
          padding: const EdgeInsets.all(3.0),
          borderRadius: BorderRadius.circular(10.0),
          backgroundColor: style.surfaceColor,
          borderColor: style.borderColor,
          indicatorColor: accent,
          indicatorShadowBlur: 6.0,
          selectedTextColor: selectedFg,
          unselectedTextColor: style.mutedTextColor,
          enableDynamicBorder: false,
          onTabChanged: (idx) {
            setState(() => _subView = _CalendarSubView.values[idx]);
          },
        ),
      ],
    );
  }

  Widget _navArrow({
    required IconData icon,
    required bool enabled,
    required ByDatePickerStyle style,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        width: 28.0,
        height: 28.0,
        decoration: BoxDecoration(
          color: style.surfaceColor,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: style.borderColor!, width: 1.0),
        ),
        child: Icon(
          icon,
          size: 18.0,
          color: enabled
              ? style.activeTextStyle?.color
              : style.mutedTextColor?.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  Widget _buildWeekdayHeader(ByDatePickerStyle style) {
    final labels = List.generate(7, (i) {
      final idx = (widget.firstDayOfWeek - 1 + i) % 7;
      return _weekdayLabels[idx];
    });
    return Row(
      children: labels.map((label) {
        return Expanded(
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10.0,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: style.mutedTextColor,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMonthGrid(
    DateTime month,
    ByDatePickerStyle style, {
    bool showMonthTitle = false,
  }) {
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingOffset =
        (firstOfMonth.weekday - widget.firstDayOfWeek + 7) % 7;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final accent = style.accentColor!;
    final selectedFg = accent.computeLuminance() > 0.6
        ? const Color(0xFF0F172A)
        : Colors.white;
    final pulseColors = _effectivePulseColors(style);
    final cellPulseDuration = _effectivePulseDuration(style);
    final rangePulseDuration = _effectivePulseDuration(style, isRange: true);
    final isMultiDayRange = widget.mode == ByDatePickerMode.range &&
        !_isSameDay(widget.startDate, widget.endDate);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showMonthTitle) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6.0, left: 4.0),
            child: Text(
              '${_monthNames[month.month - 1]} ${month.year}',
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: accent,
              ),
            ),
          ),
        ],
        ...List.generate(6, (row) {
          int? firstRangeCol;
          int? lastRangeCol;
          if (isMultiDayRange) {
            for (int col = 0; col < 7; col++) {
              final dayNum = row * 7 + col - leadingOffset + 1;
              if (dayNum < 1 || dayNum > daysInMonth) continue;
              final d = DateTime(month.year, month.month, dayNum);
              if (!d.isBefore(widget.startDate) && !d.isAfter(widget.endDate)) {
                firstRangeCol ??= col;
                lastRangeCol = col;
              }
            }
          }

          return SizedBox(
            height: 38.0,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final colWidth = constraints.maxWidth / 7.0;
                final hasRowRange =
                    firstRangeCol != null && lastRangeCol != null;
                final double bandLeft =
                    hasRowRange ? firstRangeCol * colWidth : 0.0;
                final double bandWidth = hasRowRange
                    ? (lastRangeCol - firstRangeCol + 1) * colWidth
                    : 0.0;

                return Stack(
                  children: [
                    // Connected range background band (taller than 30x30 Start/End chips)
                    if (hasRowRange)
                      Positioned(
                        left: bandLeft,
                        width: bandWidth,
                        top: 1.0,
                        bottom: 1.0,
                        child: IgnorePointer(
                          child: Container(
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(11.0),
                            ),
                            child: widget.enableCellPulse &&
                                    _rangePulseGeneration > 0
                                ? ByDynamicBorderLayer(
                                    key: ValueKey(
                                      'range_pulse_${month.year}_${month.month}_${row}_$_rangePulseGeneration',
                                    ),
                                    config: ByDynamicBorder(
                                      enabled: true,
                                      colors: pulseColors,
                                      width: 1.6,
                                      duration: rangePulseDuration,
                                      repeatCount: 1,
                                      autoStart: true,
                                    ),
                                    borderRadius: BorderRadius.circular(11.0),
                                  )
                                : null,
                          ),
                        ),
                      ),

                    Row(
                      children: List.generate(7, (col) {
                        final cellIdx = row * 7 + col;
                        final dayNum = cellIdx - leadingOffset + 1;
                        if (dayNum < 1 || dayNum > daysInMonth) {
                          return const Expanded(child: SizedBox(height: 38.0));
                        }

                        final date = DateTime(month.year, month.month, dayNum);
                        final enabled = _isDateEnabled(date);
                        final isToday = _isSameDay(date, today);

                        final bool isStart = _isSameDay(date, widget.startDate);
                        final bool isEnd =
                            widget.mode == ByDatePickerMode.range &&
                                _isSameDay(date, widget.endDate);
                        final bool isEndpoint = isStart || isEnd;

                        final bool isInRange =
                            widget.mode == ByDatePickerMode.range &&
                                date.isAfter(widget.startDate) &&
                                date.isBefore(widget.endDate);

                        final bool isHoverPreview =
                            widget.mode == ByDatePickerMode.range &&
                                _hoveredDate != null &&
                                enabled &&
                                !isEndpoint &&
                                !isInRange &&
                                ((widget.activeRangeTab == 1 &&
                                        date.isAfter(widget.startDate) &&
                                        !date.isAfter(_hoveredDate!)) ||
                                    (widget.activeRangeTab == 0 &&
                                        date.isBefore(widget.endDate) &&
                                        !date.isBefore(_hoveredDate!)));

                        final bool showCellPulse = widget.enableCellPulse &&
                            _lastPulsedDate != null &&
                            _isSameDay(date, _lastPulsedDate!);

                        Widget squareChip = Container(
                          width: 30.0,
                          height: 30.0,
                          decoration: BoxDecoration(
                            color: isEndpoint
                                ? accent
                                : (isHoverPreview
                                    ? accent.withValues(alpha: 0.12)
                                    : Colors.transparent),
                            borderRadius: BorderRadius.circular(9.0),
                            border: !isEndpoint && isToday
                                ? Border.all(
                                    color: accent.withValues(alpha: 0.65),
                                    width: 1.2,
                                  )
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '$dayNum',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isEndpoint || isToday
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: !enabled
                                    ? style.mutedTextColor
                                        ?.withValues(alpha: 0.30)
                                    : (isEndpoint
                                        ? selectedFg
                                        : style.activeTextStyle?.color),
                              ),
                            ),
                          ),
                        );

                        if (showCellPulse) {
                          squareChip = SizedBox(
                            width: 30.0,
                            height: 30.0,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                squareChip,
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: ByDynamicBorderLayer(
                                      key: ValueKey(
                                        'cal_pulse_${dayNum}_$_pulseGeneration',
                                      ),
                                      config: ByDynamicBorder(
                                        enabled: true,
                                        colors: pulseColors,
                                        width: 1.8,
                                        duration: cellPulseDuration,
                                        repeatCount: 1,
                                        autoStart: true,
                                      ),
                                      borderRadius: BorderRadius.circular(9.0),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Expanded(
                          child: MouseRegion(
                            cursor: enabled
                                ? SystemMouseCursors.click
                                : SystemMouseCursors.basic,
                            onEnter: enabled
                                ? (_) => setState(() => _hoveredDate = date)
                                : null,
                            onExit: (_) {
                              if (_hoveredDate != null) {
                                setState(() => _hoveredDate = null);
                              }
                            },
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: enabled
                                  ? () {
                                      if (widget.enableHaptics) {
                                        HapticFeedback.selectionClick();
                                      }
                                      setState(() {
                                        _lastPulsedDate = date;
                                        _pulseGeneration++;
                                        if (widget.mode ==
                                            ByDatePickerMode.range) {
                                          _rangePulseGeneration++;
                                        }
                                      });
                                      widget.onDateSelected(date);
                                    }
                                  : null,
                              child: Center(child: squareChip),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMonthSelectorGrid(ByDatePickerStyle style) {
    final accent = style.accentColor!;
    final selectedFg = accent.computeLuminance() > 0.6
        ? const Color(0xFF0F172A)
        : Colors.white;
    final pulseColors = _effectivePulseColors(style);
    final pulseDuration = _effectivePulseDuration(style);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8.0,
        crossAxisSpacing: 8.0,
        childAspectRatio: 2.2,
      ),
      itemCount: 12,
      itemBuilder: (context, idx) {
        final month = idx + 1;
        final candidate = DateTime(_displayedMonth.year, month, 1);
        final inBounds = !DateTime(candidate.year, month + 1, 0)
                .isBefore(widget.firstDate) &&
            !candidate.isAfter(widget.lastDate);
        final isSelected = _displayedMonth.month == month;
        final showPulse =
            widget.enableCellPulse && _lastPulsedMonth == month && isSelected;

        Widget tile = Container(
          decoration: BoxDecoration(
            color: isSelected ? accent : style.surfaceColor,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(
              color: isSelected ? accent : style.borderColor!,
              width: 1.0,
            ),
          ),
          child: Center(
            child: Text(
              _shortMonths[idx],
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: !inBounds
                    ? style.mutedTextColor?.withValues(alpha: 0.35)
                    : (isSelected ? selectedFg : style.activeTextStyle?.color),
              ),
            ),
          ),
        );

        if (showPulse) {
          tile = Stack(
            children: [
              tile,
              Positioned.fill(
                child: IgnorePointer(
                  child: ByDynamicBorderLayer(
                    key: ValueKey('month_pulse_${month}_$_pulseGeneration'),
                    config: ByDynamicBorder(
                      enabled: true,
                      colors: pulseColors,
                      width: 1.8,
                      duration: pulseDuration,
                      repeatCount: 1,
                      autoStart: true,
                    ),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
            ],
          );
        }

        return GestureDetector(
          onTap: inBounds
              ? () {
                  setState(() {
                    _lastPulsedMonth = month;
                    _pulseGeneration++;
                  });
                  _jumpToMonth(candidate);
                }
              : null,
          child: tile,
        );
      },
    );
  }

  Widget _buildYearSelectorGrid(ByDatePickerStyle style) {
    final accent = style.accentColor!;
    final selectedFg = accent.computeLuminance() > 0.6
        ? const Color(0xFF0F172A)
        : Colors.white;
    final totalYears = (widget.lastDate.year - widget.firstDate.year) + 1;
    final pulseColors = _effectivePulseColors(style);
    final pulseDuration = _effectivePulseDuration(style);

    return SizedBox(
      height: 224.0,
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8.0,
          crossAxisSpacing: 8.0,
          childAspectRatio: 2.3,
        ),
        itemCount: totalYears,
        itemBuilder: (context, idx) {
          final year = widget.firstDate.year + idx;
          final isSelected = _displayedMonth.year == year;
          final showPulse =
              widget.enableCellPulse && _lastPulsedYear == year && isSelected;

          Widget tile = Container(
            decoration: BoxDecoration(
              color: isSelected ? accent : style.surfaceColor,
              borderRadius: BorderRadius.circular(10.0),
              border: Border.all(
                color: isSelected ? accent : style.borderColor!,
                width: 1.0,
              ),
            ),
            child: Center(
              child: Text(
                '$year',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? selectedFg : style.activeTextStyle?.color,
                ),
              ),
            ),
          );

          if (showPulse) {
            tile = Stack(
              children: [
                tile,
                Positioned.fill(
                  child: IgnorePointer(
                    child: ByDynamicBorderLayer(
                      key: ValueKey('year_pulse_${year}_$_pulseGeneration'),
                      config: ByDynamicBorder(
                        enabled: true,
                        colors: pulseColors,
                        width: 1.8,
                        duration: pulseDuration,
                        repeatCount: 1,
                        autoStart: true,
                      ),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
              ],
            );
          }

          return GestureDetector(
            onTap: () {
              setState(() {
                _lastPulsedYear = year;
                _pulseGeneration++;
                _displayedMonth = DateTime(year, _displayedMonth.month, 1);
                _subView = _CalendarSubView.month;
              });
            },
            child: tile,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(style),
        const SizedBox(height: 10.0),
        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: switch (_subView) {
              _CalendarSubView.day => Column(
                  key: const ValueKey('cal_sub_day'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildWeekdayHeader(style),
                    const SizedBox(height: 6.0),
                    SizedBox(
                      height: 240.0,
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          dragDevices: const {
                            PointerDeviceKind.touch,
                            PointerDeviceKind.mouse,
                            PointerDeviceKind.trackpad,
                          },
                        ),
                        child: widget.scrollDirection == Axis.horizontal
                            ? LayoutBuilder(
                                builder: (context, constraints) {
                                  // Floor width to an exact integer so PageView's
                                  // itemExtent * itemCount has 0.0 float drift on Web.
                                  final exactWidth =
                                      constraints.maxWidth.floorToDouble();
                                  return Center(
                                    child: SizedBox(
                                      width: exactWidth,
                                      height: 240.0,
                                      child: PageView.builder(
                                        controller: _pageController,
                                        itemCount: _totalMonths,
                                        onPageChanged: (idx) {
                                          setState(
                                            () => _displayedMonth =
                                                _monthFromIndex(idx),
                                          );
                                        },
                                        itemBuilder: (context, idx) {
                                          return _buildMonthGrid(
                                            _monthFromIndex(idx),
                                            style,
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                              )
                            : ListView.builder(
                                controller: _verticalController,
                                itemCount: _totalMonths,
                                itemExtent: 268.0,
                                itemBuilder: (context, idx) {
                                  return _buildMonthGrid(
                                    _monthFromIndex(idx),
                                    style,
                                    showMonthTitle: true,
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                ),
              _CalendarSubView.month => Padding(
                  key: const ValueKey('cal_sub_month'),
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: _buildMonthSelectorGrid(style),
                ),
              _CalendarSubView.year => KeyedSubtree(
                  key: const ValueKey('cal_sub_year'),
                  child: _buildYearSelectorGrid(style),
                ),
            },
          ),
        ),
      ],
    );
  }
}
