import 'package:by_ui/by_ui.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/toast_config_store.dart';
import '../theme/app_theme.dart';
import '../widgets/by_code_dialog.dart';
import '../widgets/by_color_palette.dart';
import '../widgets/by_drawer.dart';
import '../widgets/by_showcase_choice_chip.dart';
import '../widgets/by_showcase_control_card.dart';
import '../widgets/by_showcase_header.dart';
import '../widgets/by_showcase_integration_banner.dart';
import '../widgets/by_showcase_preset_card.dart';
import '../widgets/by_showcase_preview_card.dart';
import '../widgets/by_showcase_slider_tile.dart';
import '../widgets/widget_params_dialog.dart';

/// Interactive showcase screen for the Radial Dual-Axis [ByDatePicker] component.
class DatePickerShowcaseScreen extends StatefulWidget {
  const DatePickerShowcaseScreen({super.key});

  @override
  State<DatePickerShowcaseScreen> createState() =>
      _DatePickerShowcaseScreenState();
}

class _DatePickerShowcaseScreenState extends State<DatePickerShowcaseScreen> {
  int _activePresetIndex = 0;

  // 1. Mode, Layout & Range Validation
  ByDatePickerMode _mode = ByDatePickerMode.single;
  ByDatePickerLayout _layout = ByDatePickerLayout.multiWheel;
  bool _usePopover = false;
  bool _allowLayoutSwitch = true;
  bool _showQuickPresets = false;
  ByDateFormatOrder _dateOrder = ByDateFormatOrder.dmy;
  ByDateRangeBehavior _rangeBehavior = ByDateRangeBehavior.autoPush;
  bool _showDurationBadge = true;

  // 2. Calendar & Date Restrictions
  Axis _calendarScrollDirection = Axis.horizontal;
  int _firstDayOfWeek = DateTime.monday;
  bool _enableCellPulse = true;
  int _cellPulseColorIndex = 0;
  double _cellPulseMs = 1500.0;
  bool _disableFutureDates = false;
  bool _disablePastDates = false;
  double _maxPastDays = 0.0; // 0 = unlimited

  // 2. Radial Wheel, Preview & Depth Blur
  ByDateWheelCurveDirection _curveDirection = ByDateWheelCurveDirection.right;
  bool _showPreview = false;
  ByDatePreviewPosition _previewPosition = ByDatePreviewPosition.right;
  bool _enableDepthBlur = true;
  double _maxBlurSigma = 8.5;
  double _minEdgeOpacity = 0.25;
  double _wheelCurveRadius = 150.0;

  // 3. Interaction & Styling
  bool _enableHaptics = true;
  bool _enableDynamicBorder = true;
  int _accentColorIndex = 0;

  // Selected result state
  DateTime _selectedDate = DateTime.now();
  DateTimeRange _selectedRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now().add(const Duration(days: 5)),
  );

  static const List<Color> _accentSwatches = [
    AppColors.cyanAccent,
    AppColors.primary,
    AppColors.primaryAccent,
    AppColors.success,
    AppColors.warning,
    AppColors.error,
    AppColors.info,
    AppColors.roseAccent,
    AppColors.tealAccent,
    Colors.white,
    Colors.black,
  ];

  void _resetToDefaults() {
    setState(() {
      _activePresetIndex = 0;
      _mode = ByDatePickerMode.single;
      _layout = ByDatePickerLayout.multiWheel;
      _usePopover = false;
      _allowLayoutSwitch = true;
      _showQuickPresets = false;
      _dateOrder = ByDateFormatOrder.dmy;
      _rangeBehavior = ByDateRangeBehavior.autoPush;
      _showDurationBadge = true;
      _calendarScrollDirection = Axis.horizontal;
      _firstDayOfWeek = DateTime.monday;
      _enableCellPulse = true;
      _cellPulseColorIndex = 0;
      _cellPulseMs = 1500.0;
      _disableFutureDates = false;
      _disablePastDates = false;
      _maxPastDays = 0.0;
      _curveDirection = ByDateWheelCurveDirection.right;
      _showPreview = false;
      _previewPosition = ByDatePreviewPosition.right;
      _enableDepthBlur = true;
      _maxBlurSigma = 8.5;
      _minEdgeOpacity = 0.25;
      _wheelCurveRadius = 150.0;
      _enableHaptics = true;
      _enableDynamicBorder = true;
      _accentColorIndex = 0;
    });
  }

  String _formatDate(DateTime d) {
    const months = [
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
    final day = d.day.toString().padLeft(2, '0');
    final mon = months[d.month - 1];
    final yr = '${d.year}';
    return switch (_dateOrder) {
      ByDateFormatOrder.dmy => '$day $mon $yr',
      ByDateFormatOrder.mdy => '$mon $day $yr',
      ByDateFormatOrder.ymd => '$yr $mon $day',
    };
  }

  Future<void> _openDatePicker(BuildContext anchorContext) async {
    final accent = _accentSwatches[_accentColorIndex];
    final style = ByDatePickerStyle(accentColor: accent, pointerColor: accent);

    final maxPast = _maxPastDays > 0
        ? Duration(days: _maxPastDays.toInt())
        : null;

    final cellPulseColor = _accentSwatches[_cellPulseColorIndex];
    final cellPulseDuration = Duration(milliseconds: _cellPulseMs.toInt());

    if (_mode == ByDatePickerMode.single) {
      final result = _usePopover
          ? await ByDatePicker.showPopover(
              anchorContext,
              layout: _layout,
              allowLayoutSwitch: _allowLayoutSwitch,
              showQuickPresets: _showQuickPresets,
              initialDate: _selectedDate,
              disableFutureDates: _disableFutureDates,
              disablePastDates: _disablePastDates,
              maxPastDuration: maxPast,
              dateOrder: _dateOrder,
              curveDirection: _curveDirection,
              showPreview: _showPreview,
              previewPosition: _previewPosition,
              calendarScrollDirection: _calendarScrollDirection,
              firstDayOfWeek: _firstDayOfWeek,
              enableCellPulse: _enableCellPulse,
              cellPulseColors: [
                cellPulseColor,
                cellPulseColor == AppColors.cyanAccent
                    ? const Color(0xFF38BDF8)
                    : cellPulseColor,
              ],
              cellPulseDuration: cellPulseDuration,
              enableDepthBlur: _enableDepthBlur,
              maxBlurSigma: _maxBlurSigma,
              minEdgeOpacity: _minEdgeOpacity,
              wheelCurveRadius: _wheelCurveRadius,
              enableHaptics: _enableHaptics,
              enableDynamicBorder: _enableDynamicBorder,
              style: style,
            )
          : await ByDatePicker.show(
              context,
              layout: _layout,
              allowLayoutSwitch: _allowLayoutSwitch,
              showQuickPresets: _showQuickPresets,
              initialDate: _selectedDate,
              disableFutureDates: _disableFutureDates,
              disablePastDates: _disablePastDates,
              maxPastDuration: maxPast,
              dateOrder: _dateOrder,
              curveDirection: _curveDirection,
              showPreview: _showPreview,
              previewPosition: _previewPosition,
              calendarScrollDirection: _calendarScrollDirection,
              firstDayOfWeek: _firstDayOfWeek,
              enableCellPulse: _enableCellPulse,
              cellPulseColors: [
                cellPulseColor,
                cellPulseColor == AppColors.cyanAccent
                    ? const Color(0xFF38BDF8)
                    : cellPulseColor,
              ],
              cellPulseDuration: cellPulseDuration,
              enableDepthBlur: _enableDepthBlur,
              maxBlurSigma: _maxBlurSigma,
              minEdgeOpacity: _minEdgeOpacity,
              wheelCurveRadius: _wheelCurveRadius,
              enableHaptics: _enableHaptics,
              enableDynamicBorder: _enableDynamicBorder,
              style: style,
            );

      if (result != null && mounted) {
        setState(() => _selectedDate = result);
        ToastConfigStore.instance.showFeedback(
          context,
          message: 'Selected date: ${_formatDate(result)}',
          icon: AppIcons.successFilled,
        );
      }
    } else {
      final result = _usePopover
          ? await ByDatePicker.showRangePopover(
              anchorContext,
              layout: _layout,
              allowLayoutSwitch: _allowLayoutSwitch,
              showQuickPresets: _showQuickPresets,
              initialDateRange: _selectedRange,
              disableFutureDates: _disableFutureDates,
              disablePastDates: _disablePastDates,
              maxPastDuration: maxPast,
              dateOrder: _dateOrder,
              rangeBehavior: _rangeBehavior,
              showDurationBadge: _showDurationBadge,
              curveDirection: _curveDirection,
              showPreview: _showPreview,
              previewPosition: _previewPosition,
              calendarScrollDirection: _calendarScrollDirection,
              firstDayOfWeek: _firstDayOfWeek,
              enableCellPulse: _enableCellPulse,
              cellPulseColors: [
                cellPulseColor,
                cellPulseColor == AppColors.cyanAccent
                    ? const Color(0xFF38BDF8)
                    : cellPulseColor,
              ],
              cellPulseDuration: cellPulseDuration,
              enableDepthBlur: _enableDepthBlur,
              maxBlurSigma: _maxBlurSigma,
              minEdgeOpacity: _minEdgeOpacity,
              wheelCurveRadius: _wheelCurveRadius,
              enableHaptics: _enableHaptics,
              enableDynamicBorder: _enableDynamicBorder,
              style: style,
            )
          : await ByDatePicker.showRange(
              context,
              layout: _layout,
              allowLayoutSwitch: _allowLayoutSwitch,
              showQuickPresets: _showQuickPresets,
              initialDateRange: _selectedRange,
              disableFutureDates: _disableFutureDates,
              disablePastDates: _disablePastDates,
              maxPastDuration: maxPast,
              dateOrder: _dateOrder,
              rangeBehavior: _rangeBehavior,
              showDurationBadge: _showDurationBadge,
              curveDirection: _curveDirection,
              showPreview: _showPreview,
              previewPosition: _previewPosition,
              calendarScrollDirection: _calendarScrollDirection,
              firstDayOfWeek: _firstDayOfWeek,
              enableCellPulse: _enableCellPulse,
              cellPulseColors: [
                cellPulseColor,
                cellPulseColor == AppColors.cyanAccent
                    ? const Color(0xFF38BDF8)
                    : cellPulseColor,
              ],
              cellPulseDuration: cellPulseDuration,
              enableDepthBlur: _enableDepthBlur,
              maxBlurSigma: _maxBlurSigma,
              minEdgeOpacity: _minEdgeOpacity,
              wheelCurveRadius: _wheelCurveRadius,
              enableHaptics: _enableHaptics,
              enableDynamicBorder: _enableDynamicBorder,
              style: style,
            );

      if (result != null && mounted) {
        setState(() => _selectedRange = result);
        final days = result.end.difference(result.start).inDays + 1;
        ToastConfigStore.instance.showFeedback(
          context,
          message:
              'Range: ${_formatDate(result.start)} → ${_formatDate(result.end)} ($days Days)',
          icon: AppIcons.successFilled,
        );
      }
    }
  }

  void _showParamsDialog(BuildContext context) {
    showWidgetParametersDialog(
      context,
      howToTry:
          'Tap "Open ByDatePicker" to launch the modal. Hold and scroll any column (Day, Month, or Year) to expand it into focus while adjacent columns step aside, then release to restore.',
      howToTryIcon: AppIcons.touch,
      parameters: const [
        WidgetParamInfo(
          name: 'mode',
          type: 'ByDatePickerMode',
          defaultValue: 'single',
          description:
              'Switches between single DateTime selection and START/END DateTimeRange selection.',
        ),
        WidgetParamInfo(
          name: 'rangeBehavior',
          type: 'ByDateRangeBehavior',
          defaultValue: 'autoPush',
          description:
              'Controls whether crossing Start/End pushes the paired date or clamps with haptics.',
        ),
        WidgetParamInfo(
          name: 'enableDepthBlur',
          type: 'bool',
          defaultValue: 'true',
          description:
              'Applies progressive Gaussian blur to off-center items while keeping the active item sharp.',
        ),
        WidgetParamInfo(
          name: 'maxBlurSigma / minEdgeOpacity',
          type: 'double',
          defaultValue: '8.5 / 0.25',
          description:
              'Configures depth-of-field blur intensity and minimum edge opacity.',
        ),
        WidgetParamInfo(
          name: 'wheelCurveRadius',
          type: 'double',
          defaultValue: '150.0',
          description:
              'Radius of the radial arc along which wheel items curve.',
        ),
        WidgetParamInfo(
          name: 'enableDynamicBorder',
          type: 'bool',
          defaultValue: 'true',
          description:
              'Triggers a perimeter beam pulse around the modal via ByDialog.',
        ),
      ],
    );
  }

  void _showCodeDialog(BuildContext context) {
    showByCodeDialog(
      context,
      componentName: 'ByDatePicker',
      code: _generateCodeSnippet(),
    );
  }

  String _generateCodeSnippet() {
    final accent = _accentSwatches[_accentColorIndex];
    final hex =
        'Color(0x${accent.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()})';
    final maxPastLine = _maxPastDays > 0
        ? '\n  maxPastDuration: const Duration(days: ${_maxPastDays.toInt()}),'
        : '';
    if (_mode == ByDatePickerMode.single) {
      return '''
final date = await ByDatePicker.show(
  context,
  layout: ByDatePickerLayout.${_layout.name},
  allowLayoutSwitch: $_allowLayoutSwitch,
  showQuickPresets: $_showQuickPresets,
  disableFutureDates: $_disableFutureDates,
  disablePastDates: $_disablePastDates,$maxPastLine
  initialDate: DateTime.now(),
  dateOrder: ByDateFormatOrder.${_dateOrder.name},
  curveDirection: ByDateWheelCurveDirection.${_curveDirection.name},
  showPreview: $_showPreview,
  previewPosition: ByDatePreviewPosition.${_previewPosition.name},
  calendarScrollDirection: Axis.${_calendarScrollDirection.name},
  enableCellPulse: $_enableCellPulse,
  enableDepthBlur: $_enableDepthBlur,
  maxBlurSigma: ${_maxBlurSigma.toStringAsFixed(1)},
  minEdgeOpacity: ${_minEdgeOpacity.toStringAsFixed(2)},
  wheelCurveRadius: ${_wheelCurveRadius.toInt()}.0,
  enableHaptics: $_enableHaptics,
  enableDynamicBorder: $_enableDynamicBorder,
  style: const ByDatePickerStyle(
    accentColor: $hex,
    pointerColor: $hex,
  ),
);''';
    }
    return '''
final range = await ByDatePicker.showRange(
  context,
  layout: ByDatePickerLayout.${_layout.name},
  allowLayoutSwitch: $_allowLayoutSwitch,
  showQuickPresets: $_showQuickPresets,
  disableFutureDates: $_disableFutureDates,
  disablePastDates: $_disablePastDates,$maxPastLine
  dateOrder: ByDateFormatOrder.${_dateOrder.name},
  rangeBehavior: ByDateRangeBehavior.${_rangeBehavior.name},
  showDurationBadge: $_showDurationBadge,
  curveDirection: ByDateWheelCurveDirection.${_curveDirection.name},
  showPreview: $_showPreview,
  previewPosition: ByDatePreviewPosition.${_previewPosition.name},
  calendarScrollDirection: Axis.${_calendarScrollDirection.name},
  enableCellPulse: $_enableCellPulse,
  enableDepthBlur: $_enableDepthBlur,
  maxBlurSigma: ${_maxBlurSigma.toStringAsFixed(1)},
  minEdgeOpacity: ${_minEdgeOpacity.toStringAsFixed(2)},
  wheelCurveRadius: ${_wheelCurveRadius.toInt()}.0,
  enableHaptics: $_enableHaptics,
  enableDynamicBorder: $_enableDynamicBorder,
  style: const ByDatePickerStyle(
    accentColor: $hex,
    pointerColor: $hex,
  ),
);''';
  }

  Widget _buildHoveredDatePicker(BuildContext tooltipCtx) {
    final accent = _accentSwatches[_accentColorIndex];
    final style = ByDatePickerStyle(accentColor: accent, pointerColor: accent);
    final maxPast = _maxPastDays > 0
        ? Duration(days: _maxPastDays.toInt())
        : null;
    final cellPulseColor = _accentSwatches[_cellPulseColorIndex];
    final cellPulseDuration = Duration(milliseconds: _cellPulseMs.toInt());

    return ByDatePicker(
      mode: _mode,
      layout: _layout,
      allowLayoutSwitch: _allowLayoutSwitch,
      showQuickPresets: _showQuickPresets,
      initialDate: _selectedDate,
      initialDateRange: _selectedRange,
      disableFutureDates: _disableFutureDates,
      disablePastDates: _disablePastDates,
      maxPastDuration: maxPast,
      dateOrder: _dateOrder,
      rangeBehavior: _rangeBehavior,
      showDurationBadge: _showDurationBadge,
      curveDirection: _curveDirection,
      showPreview: _showPreview,
      previewPosition: _previewPosition,
      calendarScrollDirection: _calendarScrollDirection,
      firstDayOfWeek: _firstDayOfWeek,
      enableCellPulse: _enableCellPulse,
      cellPulseColors: [
        cellPulseColor,
        cellPulseColor == AppColors.cyanAccent
            ? const Color(0xFF38BDF8)
            : cellPulseColor,
      ],
      cellPulseDuration: cellPulseDuration,
      enableDepthBlur: _enableDepthBlur,
      maxBlurSigma: _maxBlurSigma,
      minEdgeOpacity: _minEdgeOpacity,
      wheelCurveRadius: _wheelCurveRadius,
      enableHaptics: _enableHaptics,
      style: style,
      embedded: true,
      onConfirmDate: (result) {
        ByTooltipScope.close(tooltipCtx);
        setState(() => _selectedDate = result);
        ToastConfigStore.instance.showFeedback(
          context,
          message: 'Selected date: ${_formatDate(result)}',
          icon: AppIcons.successFilled,
        );
      },
      onConfirmRange: (result) {
        ByTooltipScope.close(tooltipCtx);
        setState(() => _selectedRange = result);
        final days = result.end.difference(result.start).inDays + 1;
        ToastConfigStore.instance.showFeedback(
          context,
          message:
              'Range: ${_formatDate(result.start)} → ${_formatDate(result.end)} ($days Days)',
          icon: AppIcons.successFilled,
        );
      },
      onCancel: () => ByTooltipScope.close(tooltipCtx),
    );
  }

  Widget _horizontalChips(List<Widget> chips) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: chips
            .map(
              (c) =>
                  Padding(padding: const EdgeInsets.only(right: 8), child: c),
            )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final selectedText = _mode == ByDatePickerMode.single
        ? _formatDate(_selectedDate)
        : '${_formatDate(_selectedRange.start)} → ${_formatDate(_selectedRange.end)}';

    return ByScrollScope(
      child: Scaffold(
        backgroundColor: colors.scaffoldBg,
        extendBodyBehindAppBar: true,
        appBar: ByAppBar(
          child: ByShowcaseHeader(
            componentName: 'ByDatePicker',
            onReset: _resetToDefaults,
            onOpenParams: () => _showParamsDialog(context),
            onViewCode: () => _showCodeDialog(context),
          ),
        ),
        drawer: const ByDrawer(activeComponent: 'ByDatePicker'),
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            12,
            ByAppBar.getContentTopPadding(context, extra: 10),
            12,
            24,
          ),
          children: [
            // 1. Active Configuration Preview
            ByShowcasePreviewCard(
              icon: Icons.calendar_month_rounded,
              subtitle: 'Live metrics for ByDatePicker configuration state',
              description:
                  'Radial dual-axis wheel with axis-locked gestures and toggleable progressive depth blur.',
              metrics: [
                ByMetricBadge(label: 'Mode', value: _mode.name.toUpperCase()),
                ByMetricBadge(label: 'Layout', value: _layout.name),
                ByMetricBadge(
                  label: 'Depth Blur',
                  value: _enableDepthBlur
                      ? '${_maxBlurSigma.toStringAsFixed(1)}σ'
                      : 'OFF',
                ),
                ByMetricBadge(
                  label: 'Radius',
                  value: '${_wheelCurveRadius.toInt()}px',
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 2. Preset Example (Text-only pills)
            ByShowcasePresetCard(
              presets: [
                ByShowcasePresetItem(
                  label: 'Single Date',
                  themeColor: AppColors.cyanAccent,
                  isSelected: _activePresetIndex == 0,
                  onTap: () {
                    setState(() {
                      _activePresetIndex = 0;
                      _mode = ByDatePickerMode.single;
                      _enableDepthBlur = true;
                      _maxBlurSigma = 8.5;
                      _wheelCurveRadius = 150.0;
                    });
                  },
                ),
                ByShowcasePresetItem(
                  label: 'Date Range',
                  themeColor: AppColors.primary,
                  isSelected: _activePresetIndex == 1,
                  onTap: () {
                    setState(() {
                      _activePresetIndex = 1;
                      _mode = ByDatePickerMode.range;
                      _rangeBehavior = ByDateRangeBehavior.autoPush;
                      _showDurationBadge = true;
                      _enableDepthBlur = true;
                    });
                  },
                ),
                ByShowcasePresetItem(
                  label: 'Sharp No-Blur',
                  themeColor: AppColors.success,
                  isSelected: _activePresetIndex == 2,
                  onTap: () {
                    setState(() {
                      _activePresetIndex = 2;
                      _enableDepthBlur = false;
                      _minEdgeOpacity = 0.35;
                    });
                  },
                ),
                ByShowcasePresetItem(
                  label: 'Deep Arc',
                  themeColor: AppColors.primaryAccent,
                  isSelected: _activePresetIndex == 3,
                  onTap: () {
                    setState(() {
                      _activePresetIndex = 3;
                      _enableDepthBlur = true;
                      _maxBlurSigma = 10.0;
                      _wheelCurveRadius = 105.0;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 3. Integration Banner
            const ByShowcaseIntegrationBanner(
              componentName: 'ByDialog, ByButton & ByDynamicBorder',
              description:
                  'ByDatePicker presents inside ByDialog with ByButton footer actions and optional ByDynamicBorder perimeter pulses.',
            ),
            const SizedBox(height: 16),

            // 4. Modal Trigger & Selected Result Display
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.border, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _mode == ByDatePickerMode.single
                            ? 'Selected Date'
                            : 'Selected Date Range',
                        style: AppTextStyle.captionBold.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        selectedText,
                        style: AppTextStyle.bodyMedium.copyWith(
                          color: AppColors.cyanAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _usePopover
                      ? ByTooltip(
                          anchor: ByTooltipAnchor.target,
                          offset: const Offset(0, 8),
                          width: 340.0,
                          estimatedHeight: 420.0,
                          closeDelay: const Duration(milliseconds: 350),
                          padding: EdgeInsets.zero,
                          borderRadius:
                              ByDatePickerDefaults.defaultBorderRadius,
                          dynamicBorder: _enableDynamicBorder
                              ? ByDynamicBorder(
                                  enabled: true,
                                  colors: [
                                    _accentSwatches[_accentColorIndex],
                                    const Color(0xFF38BDF8),
                                  ],
                                  width: 2.0,
                                  repeatCount: 1,
                                  autoStart: true,
                                )
                              : null,
                          builder: (tooltipCtx) =>
                              _buildHoveredDatePicker(tooltipCtx),
                          child: ByButton(
                            variant: ByButtonVariant.filled,
                            size: ByButtonSize.medium,
                            backgroundColor: _accentSwatches[_accentColorIndex],
                            foregroundColor:
                                _accentSwatches[_accentColorIndex]
                                        .computeLuminance() >
                                    0.6
                                ? const Color(0xFF0F172A)
                                : Colors.white,
                            prefix: const Icon(
                              Icons.calendar_today_rounded,
                              size: 18,
                            ),
                            onPressed: () {},
                            child: Text(
                              _mode == ByDatePickerMode.single
                                  ? 'Hover to Pick Date'
                                  : 'Hover to Pick Date Range',
                            ),
                          ),
                        )
                      : ByButton(
                          variant: ByButtonVariant.filled,
                          size: ByButtonSize.medium,
                          backgroundColor: _accentSwatches[_accentColorIndex],
                          foregroundColor:
                              _accentSwatches[_accentColorIndex]
                                      .computeLuminance() >
                                  0.6
                              ? const Color(0xFF0F172A)
                              : Colors.white,
                          prefix: const Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                          ),
                          onPressed: () => _openDatePicker(context),
                          child: Text(
                            _mode == ByDatePickerMode.single
                                ? 'Open Single Date Picker'
                                : 'Open Date Range Picker',
                          ),
                        ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 5. Numbered Control Cards
            ByShowcaseControlCard(
              title: '1. MODE & RANGE VALIDATION',
              icon: Icons.date_range_rounded,
              children: [
                Text(
                  'Picker Mode:',
                  style: AppTextStyle.fieldLabel.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _horizontalChips(
                  ByDatePickerMode.values.map((m) {
                    return ByShowcaseChoiceChip(
                      label: m.name.toUpperCase(),
                      isSelected: _mode == m,
                      onTap: () {
                        setState(() {
                          _mode = m;
                          _activePresetIndex = -1;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  'Presentation:',
                  style: AppTextStyle.fieldLabel.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _horizontalChips([
                  ByShowcaseChoiceChip(
                    label: 'DIALOG',
                    isSelected: !_usePopover,
                    onTap: () => setState(() => _usePopover = false),
                  ),
                  ByShowcaseChoiceChip(
                    label: 'TOOLTIP HOVER',
                    isSelected: _usePopover,
                    onTap: () => setState(() => _usePopover = true),
                  ),
                ]),
                const SizedBox(height: 12),
                Text(
                  'Wheel Layout:',
                  style: AppTextStyle.fieldLabel.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _horizontalChips([
                  ByShowcaseChoiceChip(
                    label: '3-COLUMN',
                    isSelected: _layout == ByDatePickerLayout.multiWheel,
                    onTap: () {
                      setState(() {
                        _layout = ByDatePickerLayout.multiWheel;
                        _showPreview = false;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  ByShowcaseChoiceChip(
                    label: '1-BY-1 (STEP)',
                    isSelected: _layout == ByDatePickerLayout.stepByStep,
                    onTap: () {
                      setState(() {
                        _layout = ByDatePickerLayout.stepByStep;
                        _showPreview = true;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  ByShowcaseChoiceChip(
                    label: 'CALENDAR',
                    isSelected: _layout == ByDatePickerLayout.calendar,
                    onTap: () {
                      setState(() {
                        _layout = ByDatePickerLayout.calendar;
                        _showPreview = false;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ]),
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Allow User Layout Switch',
                  value: _allowLayoutSwitch,
                  onChanged: (val) {
                    setState(() {
                      _allowLayoutSwitch = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Show Quick Presets Bar',
                  value: _showQuickPresets,
                  onChanged: (val) {
                    setState(() {
                      _showQuickPresets = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Date Format Order:',
                  style: AppTextStyle.fieldLabel.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _horizontalChips([
                  ByShowcaseChoiceChip(
                    label: 'DD MMM YYYY',
                    isSelected: _dateOrder == ByDateFormatOrder.dmy,
                    onTap: () {
                      setState(() {
                        _dateOrder = ByDateFormatOrder.dmy;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  ByShowcaseChoiceChip(
                    label: 'MMM DD YYYY',
                    isSelected: _dateOrder == ByDateFormatOrder.mdy,
                    onTap: () {
                      setState(() {
                        _dateOrder = ByDateFormatOrder.mdy;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  ByShowcaseChoiceChip(
                    label: 'YYYY MMM DD',
                    isSelected: _dateOrder == ByDateFormatOrder.ymd,
                    onTap: () {
                      setState(() {
                        _dateOrder = ByDateFormatOrder.ymd;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ]),
                if (_mode == ByDatePickerMode.range) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Range Validation Behavior:',
                    style: AppTextStyle.fieldLabel.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _horizontalChips(
                    ByDateRangeBehavior.values.map((b) {
                      return ByShowcaseChoiceChip(
                        label: b.name,
                        isSelected: _rangeBehavior == b,
                        onTap: () {
                          setState(() {
                            _rangeBehavior = b;
                            _activePresetIndex = -1;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  ByShowcaseSwitchTile(
                    title: 'Show Duration Badge',
                    value: _showDurationBadge,
                    onChanged: (val) {
                      setState(() {
                        _showDurationBadge = val;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),

            ByShowcaseControlCard(
              title: '2. RADIAL WHEEL & DEPTH BLUR',
              icon: Icons.blur_on_rounded,
              children: [
                Text(
                  'Wheel Curve Shape:',
                  style: AppTextStyle.fieldLabel.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _horizontalChips([
                  ByShowcaseChoiceChip(
                    label: ') RIGHT',
                    isSelected:
                        _curveDirection == ByDateWheelCurveDirection.right,
                    onTap: () {
                      setState(() {
                        _curveDirection = ByDateWheelCurveDirection.right;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  ByShowcaseChoiceChip(
                    label: '| STRAIGHT',
                    isSelected:
                        _curveDirection == ByDateWheelCurveDirection.straight,
                    onTap: () {
                      setState(() {
                        _curveDirection = ByDateWheelCurveDirection.straight;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  ByShowcaseChoiceChip(
                    label: '( LEFT',
                    isSelected:
                        _curveDirection == ByDateWheelCurveDirection.left,
                    onTap: () {
                      setState(() {
                        _curveDirection = ByDateWheelCurveDirection.left;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ]),
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Show Weekday & Value Preview',
                  value: _showPreview,
                  onChanged: (val) {
                    setState(() {
                      _showPreview = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                if (_showPreview) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Preview Position:',
                    style: AppTextStyle.fieldLabel.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _horizontalChips(
                    ByDatePreviewPosition.values.map((pos) {
                      return ByShowcaseChoiceChip(
                        label: pos.name.toUpperCase(),
                        isSelected: _previewPosition == pos,
                        onTap: () {
                          setState(() {
                            _previewPosition = pos;
                            _activePresetIndex = -1;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Enable Progressive Depth Blur',
                  value: _enableDepthBlur,
                  onChanged: (val) {
                    setState(() {
                      _enableDepthBlur = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                if (_enableDepthBlur) ...[
                  const SizedBox(height: 8),
                  ByShowcaseSliderTile(
                    label: 'Max Edge Blur Sigma:',
                    value: _maxBlurSigma,
                    min: 2.0,
                    max: 14.0,
                    divisions: 24,
                    onChanged: (val) {
                      setState(() {
                        _maxBlurSigma = val;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
                ByShowcaseSliderTile(
                  label: 'Min Edge Opacity:',
                  value: _minEdgeOpacity,
                  min: 0.10,
                  max: 0.60,
                  divisions: 10,
                  onChanged: (val) {
                    setState(() {
                      _minEdgeOpacity = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                ByShowcaseSliderTile(
                  label: 'Wheel Curve Radius:',
                  value: _wheelCurveRadius,
                  min: 90.0,
                  max: 240.0,
                  divisions: 15,
                  suffix: 'px',
                  onChanged: (val) {
                    setState(() {
                      _wheelCurveRadius = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            ByShowcaseControlCard(
              title: '3. INTERACTION & ACCENT THEME',
              icon: Icons.palette_rounded,
              children: [
                ByShowcaseSwitchTile(
                  title: 'Tactile Haptics',
                  value: _enableHaptics,
                  onChanged: (val) {
                    setState(() {
                      _enableHaptics = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Dynamic Modal Border',
                  value: _enableDynamicBorder,
                  onChanged: (val) {
                    setState(() {
                      _enableDynamicBorder = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  'Accent & Pointer Color:',
                  style: AppTextStyle.fieldLabel.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ByColorPalette(
                  items: _accentSwatches
                      .map((c) => ByColorPaletteItem.fromColor(c))
                      .toList(),
                  selectedIndex: _accentColorIndex,
                  onSelected: (idx) {
                    setState(() {
                      _accentColorIndex = idx;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 14),
              ],
            ),
            const SizedBox(height: 14),

            ByShowcaseControlCard(
              title: '4. CALENDAR & DATE RESTRICTIONS',
              icon: Icons.event_available_rounded,
              children: [
                Text(
                  'Calendar Scroll Direction:',
                  style: AppTextStyle.fieldLabel.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _horizontalChips([
                  ByShowcaseChoiceChip(
                    label: 'HORIZONTAL',
                    isSelected: _calendarScrollDirection == Axis.horizontal,
                    onTap: () {
                      setState(() {
                        _calendarScrollDirection = Axis.horizontal;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  ByShowcaseChoiceChip(
                    label: 'VERTICAL',
                    isSelected: _calendarScrollDirection == Axis.vertical,
                    onTap: () {
                      setState(() {
                        _calendarScrollDirection = Axis.vertical;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ]),
                const SizedBox(height: 12),
                Text(
                  'First Day of Week:',
                  style: AppTextStyle.fieldLabel.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _horizontalChips([
                  ByShowcaseChoiceChip(
                    label: 'MONDAY',
                    isSelected: _firstDayOfWeek == DateTime.monday,
                    onTap: () {
                      setState(() {
                        _firstDayOfWeek = DateTime.monday;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  ByShowcaseChoiceChip(
                    label: 'SUNDAY',
                    isSelected: _firstDayOfWeek == DateTime.sunday,
                    onTap: () {
                      setState(() {
                        _firstDayOfWeek = DateTime.sunday;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ]),
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Calendar Cell & Range Pulse',
                  value: _enableCellPulse,
                  onChanged: (val) {
                    setState(() {
                      _enableCellPulse = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                if (_enableCellPulse) ...[
                  const SizedBox(height: 10),
                  ByShowcaseSliderTile(
                    label: 'Cell & Range Pulse Duration:',
                    value: _cellPulseMs,
                    min: 600,
                    max: 3000,
                    divisions: 24,
                    suffix: 'ms',
                    onChanged: (val) {
                      setState(() {
                        _cellPulseMs = val;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  Text(
                    'Cell & Range Pulse Color:',
                    style: AppTextStyle.fieldLabel.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ByColorPalette(
                    items: _accentSwatches
                        .map((c) => ByColorPaletteItem.fromColor(c))
                        .toList(),
                    selectedIndex: _cellPulseColorIndex,
                    onSelected: (idx) {
                      setState(() {
                        _cellPulseColorIndex = idx;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                ],
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Disable Future Dates (> Today)',
                  value: _disableFutureDates,
                  onChanged: (val) {
                    setState(() {
                      _disableFutureDates = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Disable Past Dates (< Today)',
                  value: _disablePastDates,
                  onChanged: (val) {
                    setState(() {
                      _disablePastDates = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 10),
                ByShowcaseSliderTile(
                  label: 'Max Past Days (0 = Unlimited):',
                  value: _maxPastDays,
                  min: 0,
                  max: 180,
                  divisions: 18,
                  suffix: 'd',
                  onChanged: (val) {
                    setState(() {
                      _maxPastDays = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
