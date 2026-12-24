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

/// Interactive showcase screen for the [ByTimePicker] component.
class TimePickerShowcaseScreen extends StatefulWidget {
  const TimePickerShowcaseScreen({super.key});

  @override
  State<TimePickerShowcaseScreen> createState() =>
      _TimePickerShowcaseScreenState();
}

class _TimePickerShowcaseScreenState extends State<TimePickerShowcaseScreen> {
  int _activePresetIndex = 0;

  // 1. Mode, Layout & Clock Format
  ByTimePickerMode _mode = ByTimePickerMode.single;
  ByTimePickerLayout _layout = ByTimePickerLayout.multiWheel;
  bool _usePopover = false;
  bool _allowLayoutSwitch = true;
  ByTimeFormat _format = ByTimeFormat.h12;
  int _minuteInterval = 1;
  bool _showQuickPresets = false;

  // 2. Range & Restrictions
  ByTimeRangeBehavior _rangeBehavior = ByTimeRangeBehavior.autoPush;
  bool _allowOvernightRange = false;
  bool _showDurationBadge = true;
  bool _disableFutureTimes = false;
  bool _disablePastTimes = false;

  // 3. Radial Wheel, Analog Dial & Depth Blur
  ByTimeWheelCurveDirection _curveDirection = ByTimeWheelCurveDirection.right;
  bool _showPreview = false;
  ByTimePreviewPosition _previewPosition = ByTimePreviewPosition.right;
  bool _autoSwitchToMinute = true;
  bool _enableDialPulse = true;
  int _dialPulseColorIndex = 0;
  double _dialPulseMs = 1400.0;
  bool _enableDepthBlur = true;
  double _maxBlurSigma = 8.5;
  double _minEdgeOpacity = 0.25;
  double _wheelCurveRadius = 150.0;

  // 4. Interaction & Styling
  bool _enableHaptics = true;
  bool _enableDynamicBorder = true;
  int _accentColorIndex = 0;

  // Selected result state
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 30);
  ByTimeRange _selectedRange = const ByTimeRange(
    start: TimeOfDay(hour: 9, minute: 0),
    end: TimeOfDay(hour: 17, minute: 0),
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
      _mode = ByTimePickerMode.single;
      _layout = ByTimePickerLayout.multiWheel;
      _usePopover = false;
      _allowLayoutSwitch = true;
      _format = ByTimeFormat.h12;
      _minuteInterval = 1;
      _showQuickPresets = false;
      _rangeBehavior = ByTimeRangeBehavior.autoPush;
      _allowOvernightRange = false;
      _showDurationBadge = true;
      _disableFutureTimes = false;
      _disablePastTimes = false;
      _curveDirection = ByTimeWheelCurveDirection.right;
      _showPreview = false;
      _previewPosition = ByTimePreviewPosition.right;
      _autoSwitchToMinute = true;
      _enableDialPulse = true;
      _dialPulseColorIndex = 0;
      _dialPulseMs = 1400.0;
      _enableDepthBlur = true;
      _maxBlurSigma = 8.5;
      _minEdgeOpacity = 0.25;
      _wheelCurveRadius = 150.0;
      _enableHaptics = true;
      _enableDynamicBorder = true;
      _accentColorIndex = 0;
    });
  }

  void _applyPreset(int index) {
    setState(() {
      _activePresetIndex = index;
      switch (index) {
        case 0: // 12h AM/PM Wheel
          _mode = ByTimePickerMode.single;
          _layout = ByTimePickerLayout.multiWheel;
          _format = ByTimeFormat.h12;
          _minuteInterval = 1;
          _showQuickPresets = false;
          _showPreview = false;
          break;
        case 1: // 24h Analog Dial
          _mode = ByTimePickerMode.single;
          _layout = ByTimePickerLayout.analog;
          _format = ByTimeFormat.h24;
          _minuteInterval = 5;
          _showQuickPresets = true;
          _autoSwitchToMinute = true;
          break;
        case 2: // Shift Range
          _mode = ByTimePickerMode.range;
          _layout = ByTimePickerLayout.analog;
          _format = ByTimeFormat.h12;
          _minuteInterval = 15;
          _allowOvernightRange = true;
          _showDurationBadge = true;
          _showQuickPresets = true;
          break;
        case 3: // Step-by-Step
          _mode = ByTimePickerMode.single;
          _layout = ByTimePickerLayout.stepByStep;
          _format = ByTimeFormat.h12;
          _minuteInterval = 5;
          _showPreview = true;
          _previewPosition = ByTimePreviewPosition.right;
          break;
      }
    });
  }

  String _formatTime(TimeOfDay t) {
    final m = t.minute.toString().padLeft(2, '0');
    if (_format == ByTimeFormat.h24) {
      return '${t.hour.toString().padLeft(2, '0')}:$m';
    }
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    final h12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    return '${h12.toString().padLeft(2, '0')}:$m $period';
  }

  Future<void> _openTimePicker(BuildContext anchorContext) async {
    final accent = _accentSwatches[_accentColorIndex];
    final pulseColor = _accentSwatches[_dialPulseColorIndex];
    final pulseDuration = Duration(milliseconds: _dialPulseMs.toInt());
    final style = ByTimePickerStyle(
      accentColor: accent,
      pointerColor: accent,
      dialHandColor: accent,
      dialPulseColors: [
        pulseColor,
        pulseColor == AppColors.cyanAccent
            ? const Color(0xFF38BDF8)
            : pulseColor,
      ],
      dialPulseDuration: pulseDuration,
    );

    if (_mode == ByTimePickerMode.single) {
      final result = _usePopover
          ? await ByTimePicker.showPopover(
              anchorContext,
              layout: _layout,
              allowLayoutSwitch: _allowLayoutSwitch,
              format: _format,
              minuteInterval: _minuteInterval,
              initialTime: _selectedTime,
              disableFutureTimes: _disableFutureTimes,
              disablePastTimes: _disablePastTimes,
              curveDirection: _curveDirection,
              showPreview: _showPreview,
              previewPosition: _previewPosition,
              autoSwitchToMinute: _autoSwitchToMinute,
              enableDialPulse: _enableDialPulse,
              dialPulseColors: [
                pulseColor,
                pulseColor == AppColors.cyanAccent
                    ? const Color(0xFF38BDF8)
                    : pulseColor,
              ],
              dialPulseDuration: pulseDuration,
              showQuickPresets: _showQuickPresets,
              enableDepthBlur: _enableDepthBlur,
              maxBlurSigma: _maxBlurSigma,
              minEdgeOpacity: _minEdgeOpacity,
              wheelCurveRadius: _wheelCurveRadius,
              enableHaptics: _enableHaptics,
              enableDynamicBorder: _enableDynamicBorder,
              style: style,
            )
          : await ByTimePicker.show(
              context,
              layout: _layout,
              allowLayoutSwitch: _allowLayoutSwitch,
              format: _format,
              minuteInterval: _minuteInterval,
              initialTime: _selectedTime,
              disableFutureTimes: _disableFutureTimes,
              disablePastTimes: _disablePastTimes,
              curveDirection: _curveDirection,
              showPreview: _showPreview,
              previewPosition: _previewPosition,
              autoSwitchToMinute: _autoSwitchToMinute,
              enableDialPulse: _enableDialPulse,
              dialPulseColors: [
                pulseColor,
                pulseColor == AppColors.cyanAccent
                    ? const Color(0xFF38BDF8)
                    : pulseColor,
              ],
              dialPulseDuration: pulseDuration,
              showQuickPresets: _showQuickPresets,
              enableDepthBlur: _enableDepthBlur,
              maxBlurSigma: _maxBlurSigma,
              minEdgeOpacity: _minEdgeOpacity,
              wheelCurveRadius: _wheelCurveRadius,
              enableHaptics: _enableHaptics,
              enableDynamicBorder: _enableDynamicBorder,
              style: style,
            );

      if (result != null && mounted) {
        setState(() => _selectedTime = result);
        ToastConfigStore.instance.showFeedback(
          context,
          message: 'Selected time: ${_formatTime(result)}',
          icon: AppIcons.successFilled,
        );
      }
    } else {
      final result = _usePopover
          ? await ByTimePicker.showRangePopover(
              anchorContext,
              layout: _layout,
              allowLayoutSwitch: _allowLayoutSwitch,
              format: _format,
              minuteInterval: _minuteInterval,
              initialTimeRange: _selectedRange,
              disableFutureTimes: _disableFutureTimes,
              disablePastTimes: _disablePastTimes,
              rangeBehavior: _rangeBehavior,
              allowOvernightRange: _allowOvernightRange,
              showDurationBadge: _showDurationBadge,
              curveDirection: _curveDirection,
              showPreview: _showPreview,
              previewPosition: _previewPosition,
              autoSwitchToMinute: _autoSwitchToMinute,
              enableDialPulse: _enableDialPulse,
              dialPulseColors: [
                pulseColor,
                pulseColor == AppColors.cyanAccent
                    ? const Color(0xFF38BDF8)
                    : pulseColor,
              ],
              dialPulseDuration: pulseDuration,
              showQuickPresets: _showQuickPresets,
              enableDepthBlur: _enableDepthBlur,
              maxBlurSigma: _maxBlurSigma,
              minEdgeOpacity: _minEdgeOpacity,
              wheelCurveRadius: _wheelCurveRadius,
              enableHaptics: _enableHaptics,
              enableDynamicBorder: _enableDynamicBorder,
              style: style,
            )
          : await ByTimePicker.showRange(
              context,
              layout: _layout,
              allowLayoutSwitch: _allowLayoutSwitch,
              format: _format,
              minuteInterval: _minuteInterval,
              initialTimeRange: _selectedRange,
              disableFutureTimes: _disableFutureTimes,
              disablePastTimes: _disablePastTimes,
              rangeBehavior: _rangeBehavior,
              allowOvernightRange: _allowOvernightRange,
              showDurationBadge: _showDurationBadge,
              curveDirection: _curveDirection,
              showPreview: _showPreview,
              previewPosition: _previewPosition,
              autoSwitchToMinute: _autoSwitchToMinute,
              enableDialPulse: _enableDialPulse,
              dialPulseColors: [
                pulseColor,
                pulseColor == AppColors.cyanAccent
                    ? const Color(0xFF38BDF8)
                    : pulseColor,
              ],
              dialPulseDuration: pulseDuration,
              showQuickPresets: _showQuickPresets,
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
        final dur = result.duration(allowOvernight: _allowOvernightRange);
        ToastConfigStore.instance.showFeedback(
          context,
          message:
              'Range: ${_formatTime(result.start)} → ${_formatTime(result.end)} (${dur.inHours}h ${dur.inMinutes % 60}m)',
          icon: AppIcons.successFilled,
        );
      }
    }
  }

  void _showParamsDialog(BuildContext context) {
    showWidgetParametersDialog(
      context,
      howToTry:
          'Tap "Open ByTimePicker" to launch the modal. Switch between Wheel and Analog dial, scroll radial columns (Hour, Minute, AM/PM), or drag the analog clock hand.',
      howToTryIcon: AppIcons.touch,
      parameters: const [
        WidgetParamInfo(
          name: 'mode',
          type: 'ByTimePickerMode',
          defaultValue: 'single',
          description:
              'Switches between single TimeOfDay selection and START/END ByTimeRange selection.',
        ),
        WidgetParamInfo(
          name: 'layout',
          type: 'ByTimePickerLayout',
          defaultValue: 'multiWheel',
          description:
              'Choose between multiWheel radial columns, stepByStep guided tabs, or interactive analog clock dial.',
        ),
        WidgetParamInfo(
          name: 'format',
          type: 'ByTimeFormat',
          defaultValue: 'h12',
          description:
              'Switches between 12-hour AM/PM clock and 24-hour (00–23) clock.',
        ),
        WidgetParamInfo(
          name: 'minuteInterval',
          type: 'int',
          defaultValue: '1',
          description:
              'Snaps minutes to discrete steps (1, 5, 10, 15, or 30 minutes).',
        ),
        WidgetParamInfo(
          name: 'allowOvernightRange',
          type: 'bool',
          defaultValue: 'false',
          description:
              'Allows END time to wrap past midnight (e.g. 22:00 → 06:00) in range mode.',
        ),
        WidgetParamInfo(
          name: 'enableDialPulse',
          type: 'bool',
          defaultValue: 'true',
          description:
              'Fires a one-shot ByDynamicBorderLayer pulse around the analog dial on selection.',
        ),
      ],
    );
  }

  void _showCodeDialog(BuildContext context) {
    showByCodeDialog(
      context,
      componentName: 'ByTimePicker',
      code: _generateCodeSnippet(),
    );
  }

  String _generateCodeSnippet() {
    final accent = _accentSwatches[_accentColorIndex];
    final hex =
        'Color(0x${accent.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()})';
    if (_mode == ByTimePickerMode.single) {
      return '''
final time = await ByTimePicker.show(
  context,
  layout: ByTimePickerLayout.${_layout.name},
  allowLayoutSwitch: $_allowLayoutSwitch,
  format: ByTimeFormat.${_format.name},
  minuteInterval: $_minuteInterval,
  showQuickPresets: $_showQuickPresets,
  disableFutureTimes: $_disableFutureTimes,
  disablePastTimes: $_disablePastTimes,
  curveDirection: ByTimeWheelCurveDirection.${_curveDirection.name},
  autoSwitchToMinute: $_autoSwitchToMinute,
  enableDialPulse: $_enableDialPulse,
  enableDepthBlur: $_enableDepthBlur,
  enableHaptics: $_enableHaptics,
  enableDynamicBorder: $_enableDynamicBorder,
  style: const ByTimePickerStyle(
    accentColor: $hex,
    pointerColor: $hex,
  ),
);''';
    }
    return '''
final range = await ByTimePicker.showRange(
  context,
  layout: ByTimePickerLayout.${_layout.name},
  allowLayoutSwitch: $_allowLayoutSwitch,
  format: ByTimeFormat.${_format.name},
  minuteInterval: $_minuteInterval,
  rangeBehavior: ByTimeRangeBehavior.${_rangeBehavior.name},
  allowOvernightRange: $_allowOvernightRange,
  showDurationBadge: $_showDurationBadge,
  showQuickPresets: $_showQuickPresets,
  curveDirection: ByTimeWheelCurveDirection.${_curveDirection.name},
  autoSwitchToMinute: $_autoSwitchToMinute,
  enableDialPulse: $_enableDialPulse,
  style: const ByTimePickerStyle(
    accentColor: $hex,
    pointerColor: $hex,
  ),
);''';
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final accent = _accentSwatches[_accentColorIndex];

    final summaryText = _mode == ByTimePickerMode.single
        ? _formatTime(_selectedTime)
        : '${_formatTime(_selectedRange.start)} → ${_formatTime(_selectedRange.end)}';

    return ByScrollScope(
      child: Scaffold(
        backgroundColor: colors.scaffoldBg,
        extendBodyBehindAppBar: true,
        appBar: ByAppBar(
          child: ByShowcaseHeader(
            componentName: 'ByTimePicker',
            onReset: _resetToDefaults,
            onOpenParams: () => _showParamsDialog(context),
            onViewCode: () => _showCodeDialog(context),
          ),
        ),
        drawer: const ByDrawer(activeComponent: 'ByTimePicker'),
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
              icon: Icons.access_time_rounded,
              subtitle: 'Live metrics for ByTimePicker configuration state',
              description:
                  'Radial wheel columns, guided step-by-step tabs, and interactive polar analog dial with AM/PM & range support.',
              metrics: [
                ByMetricBadge(label: 'Mode', value: _mode.name.toUpperCase()),
                ByMetricBadge(label: 'Layout', value: _layout.name),
                ByMetricBadge(
                  label: 'Format',
                  value: _format == ByTimeFormat.h12 ? '12H AM/PM' : '24H',
                ),
                ByMetricBadge(label: 'Step', value: '${_minuteInterval}m'),
              ],
            ),

            const SizedBox(height: 12),

            // 2. Preset Examples
            ByShowcasePresetCard(
              presets: [
                ByShowcasePresetItem(
                  label: '12h AM/PM Wheel',
                  themeColor: AppColors.cyanAccent,
                  isSelected: _activePresetIndex == 0,
                  onTap: () => _applyPreset(0),
                ),
                ByShowcasePresetItem(
                  label: '24h Analog Dial',
                  themeColor: AppColors.primary,
                  isSelected: _activePresetIndex == 1,
                  onTap: () => _applyPreset(1),
                ),
                ByShowcasePresetItem(
                  label: 'Shift Range',
                  themeColor: AppColors.success,
                  isSelected: _activePresetIndex == 2,
                  onTap: () => _applyPreset(2),
                ),
                ByShowcasePresetItem(
                  label: 'Step-by-Step',
                  themeColor: AppColors.primaryAccent,
                  isSelected: _activePresetIndex == 3,
                  onTap: () => _applyPreset(3),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 3. Integration Banner
            const ByShowcaseIntegrationBanner(
              componentName: 'ByDialog, ByTabBar & ByDynamicBorder',
              description:
                  'ByTimePicker presents inside ByDialog with ByTabBar layout/range switchers and ByDynamicBorderLayer dial pulses.',
            ),

            const SizedBox(height: 14),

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
                  Text(
                    summaryText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _usePopover
                      ? ByTooltip(
                          anchor: ByTooltipAnchor.target,
                          offset: const Offset(0, 8),
                          width: ByTimePickerDefaults.defaultMaxWidth,
                          estimatedHeight: 400.0,
                          closeDelay: const Duration(milliseconds: 350),
                          padding: EdgeInsets.zero,
                          borderRadius:
                              ByTimePickerDefaults.defaultBorderRadius,
                          dynamicBorder: _enableDynamicBorder
                              ? ByDynamicBorder(
                                  enabled: true,
                                  colors: [accent, const Color(0xFF38BDF8)],
                                  width: 2.0,
                                  repeatCount: 1,
                                  autoStart: true,
                                )
                              : null,
                          builder: (tooltipCtx) =>
                              _buildHoveredTimePicker(tooltipCtx),
                          child: ByButton(
                            variant: ByButtonVariant.filled,
                            backgroundColor: accent,
                            foregroundColor: accent.computeLuminance() > 0.55
                                ? Colors.black
                                : Colors.white,
                            prefix: const Icon(
                              Icons.access_time_rounded,
                              size: 18,
                            ),
                            onPressed: () {},
                            child: const Text('Hover to Pick Time'),
                          ),
                        )
                      : ByButton(
                          variant: ByButtonVariant.filled,
                          backgroundColor: accent,
                          foregroundColor: accent.computeLuminance() > 0.55
                              ? Colors.black
                              : Colors.white,
                          prefix: const Icon(
                            Icons.access_time_rounded,
                            size: 18,
                          ),
                          onPressed: () => _openTimePicker(context),
                          child: const Text('Open ByTimePicker'),
                        ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 5. Mode, Layout & Clock Format Setup
            ByShowcaseControlCard(
              title: '1. MODE, LAYOUT & CLOCK FORMAT',
              icon: Icons.tune_rounded,
              children: [
                _buildOptionRow(
                  label: 'Selection Mode',
                  colors: colors,
                  children: [
                    for (final m in ByTimePickerMode.values)
                      ByShowcaseChoiceChip(
                        label: m == ByTimePickerMode.single
                            ? 'Single'
                            : 'Range',
                        isSelected: _mode == m,
                        onTap: () => setState(() => _mode = m),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildOptionRow(
                  label: 'Presentation',
                  colors: colors,
                  children: [
                    ByShowcaseChoiceChip(
                      label: 'Dialog',
                      isSelected: !_usePopover,
                      onTap: () => setState(() => _usePopover = false),
                    ),
                    ByShowcaseChoiceChip(
                      label: 'Tooltip Hover',
                      isSelected: _usePopover,
                      onTap: () => setState(() => _usePopover = true),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildOptionRow(
                  label: 'Layout',
                  colors: colors,
                  children: [
                    ByShowcaseChoiceChip(
                      label: 'Multi-Wheel',
                      isSelected: _layout == ByTimePickerLayout.multiWheel,
                      onTap: () => setState(
                        () => _layout = ByTimePickerLayout.multiWheel,
                      ),
                    ),
                    ByShowcaseChoiceChip(
                      label: 'Step-by-Step',
                      isSelected: _layout == ByTimePickerLayout.stepByStep,
                      onTap: () => setState(
                        () => _layout = ByTimePickerLayout.stepByStep,
                      ),
                    ),
                    ByShowcaseChoiceChip(
                      label: 'Analog Dial',
                      isSelected: _layout == ByTimePickerLayout.analog,
                      onTap: () =>
                          setState(() => _layout = ByTimePickerLayout.analog),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildOptionRow(
                  label: 'Clock Format',
                  colors: colors,
                  children: [
                    ByShowcaseChoiceChip(
                      label: '12h (AM / PM)',
                      isSelected: _format == ByTimeFormat.h12,
                      onTap: () => setState(() => _format = ByTimeFormat.h12),
                    ),
                    ByShowcaseChoiceChip(
                      label: '24h (00–23)',
                      isSelected: _format == ByTimeFormat.h24,
                      onTap: () => setState(() => _format = ByTimeFormat.h24),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildOptionRow(
                  label: 'Minute Interval',
                  colors: colors,
                  children: [
                    for (final step in const [1, 5, 10, 15, 30])
                      ByShowcaseChoiceChip(
                        label: '${step}m',
                        isSelected: _minuteInterval == step,
                        onTap: () => setState(() => _minuteInterval = step),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Allow User Layout Switch (Wheel ↔ Analog)',
                  value: _allowLayoutSwitch,
                  onChanged: (v) => setState(() => _allowLayoutSwitch = v),
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Show Quick Presets',
                  value: _showQuickPresets,
                  onChanged: (v) => setState(() => _showQuickPresets = v),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 6. Range & Time Restrictions
            ByShowcaseControlCard(
              title: '2. RANGE & RESTRICTIONS',
              icon: Icons.date_range_rounded,
              children: [
                if (_mode == ByTimePickerMode.range) ...[
                  _buildOptionRow(
                    label: 'Range Behavior',
                    colors: colors,
                    children: [
                      ByShowcaseChoiceChip(
                        label: 'Auto Push',
                        isSelected:
                            _rangeBehavior == ByTimeRangeBehavior.autoPush,
                        onTap: () => setState(
                          () => _rangeBehavior = ByTimeRangeBehavior.autoPush,
                        ),
                      ),
                      ByShowcaseChoiceChip(
                        label: 'Hard Clamp',
                        isSelected:
                            _rangeBehavior == ByTimeRangeBehavior.hardClamp,
                        onTap: () => setState(
                          () => _rangeBehavior = ByTimeRangeBehavior.hardClamp,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ByShowcaseSwitchTile(
                    title: 'Allow Overnight Range (e.g. 22:00 → 06:00)',
                    value: _allowOvernightRange,
                    onChanged: (v) => setState(() => _allowOvernightRange = v),
                  ),
                  const SizedBox(height: 8),
                  ByShowcaseSwitchTile(
                    title: 'Show Duration Badge',
                    value: _showDurationBadge,
                    onChanged: (v) => setState(() => _showDurationBadge = v),
                  ),
                  const SizedBox(height: 8),
                ],
                ByShowcaseSwitchTile(
                  title: 'Disable Future Times',
                  value: _disableFutureTimes,
                  onChanged: (v) => setState(() => _disableFutureTimes = v),
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Disable Past Times',
                  value: _disablePastTimes,
                  onChanged: (v) => setState(() => _disablePastTimes = v),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 7. Wheel & Analog Dial Styling
            ByShowcaseControlCard(
              title: '3. WHEEL, ANALOG DIAL & STYLING',
              icon: Icons.palette_outlined,
              children: [
                _buildOptionRow(
                  label: 'Wheel Curve Direction',
                  colors: colors,
                  children: [
                    ByShowcaseChoiceChip(
                      label: 'Right )',
                      isSelected:
                          _curveDirection == ByTimeWheelCurveDirection.right,
                      onTap: () => setState(
                        () => _curveDirection = ByTimeWheelCurveDirection.right,
                      ),
                    ),
                    ByShowcaseChoiceChip(
                      label: 'Straight |',
                      isSelected:
                          _curveDirection == ByTimeWheelCurveDirection.straight,
                      onTap: () => setState(
                        () => _curveDirection =
                            ByTimeWheelCurveDirection.straight,
                      ),
                    ),
                    ByShowcaseChoiceChip(
                      label: 'Left (',
                      isSelected:
                          _curveDirection == ByTimeWheelCurveDirection.left,
                      onTap: () => setState(
                        () => _curveDirection = ByTimeWheelCurveDirection.left,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Auto-Advance Hour → Minute (Analog)',
                  value: _autoSwitchToMinute,
                  onChanged: (v) => setState(() => _autoSwitchToMinute = v),
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Enable Analog Dial Pulse',
                  value: _enableDialPulse,
                  onChanged: (v) => setState(() => _enableDialPulse = v),
                ),
                if (_enableDialPulse) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Dial Pulse Color:',
                    style: AppTextStyle.fieldLabel.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ByColorPalette(
                    items: _accentSwatches
                        .map((c) => ByColorPaletteItem.fromColor(c))
                        .toList(),
                    selectedIndex: _dialPulseColorIndex,
                    onSelected: (i) => setState(() => _dialPulseColorIndex = i),
                  ),
                  const SizedBox(height: 8),
                  ByShowcaseSliderTile(
                    label: 'Dial Pulse Duration:',
                    valueText: '${_dialPulseMs.toInt()} ms',
                    value: _dialPulseMs,
                    min: 600,
                    max: 3000,
                    divisions: 12,
                    onChanged: (v) => setState(() => _dialPulseMs = v),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  'Accent Color:',
                  style: AppTextStyle.fieldLabel.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                ByColorPalette(
                  items: _accentSwatches
                      .map((c) => ByColorPaletteItem.fromColor(c))
                      .toList(),
                  selectedIndex: _accentColorIndex,
                  onSelected: (i) => setState(() => _accentColorIndex = i),
                ),
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Enable Depth Blur',
                  value: _enableDepthBlur,
                  onChanged: (v) => setState(() => _enableDepthBlur = v),
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Enable Haptics',
                  value: _enableHaptics,
                  onChanged: (v) => setState(() => _enableHaptics = v),
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Enable Modal Dynamic Border',
                  value: _enableDynamicBorder,
                  onChanged: (v) => setState(() => _enableDynamicBorder = v),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHoveredTimePicker(BuildContext tooltipCtx) {
    final accent = _accentSwatches[_accentColorIndex];
    final pulseColor = _accentSwatches[_dialPulseColorIndex];
    final pulseDuration = Duration(milliseconds: _dialPulseMs.toInt());
    final style = ByTimePickerStyle(
      accentColor: accent,
      pointerColor: accent,
      dialHandColor: accent,
      dialPulseColors: [
        pulseColor,
        pulseColor == AppColors.cyanAccent
            ? const Color(0xFF38BDF8)
            : pulseColor,
      ],
      dialPulseDuration: pulseDuration,
    );

    return ByTimePicker(
      mode: _mode,
      layout: _layout,
      allowLayoutSwitch: _allowLayoutSwitch,
      format: _format,
      minuteInterval: _minuteInterval,
      initialTime: _selectedTime,
      initialTimeRange: _selectedRange,
      disableFutureTimes: _disableFutureTimes,
      disablePastTimes: _disablePastTimes,
      rangeBehavior: _rangeBehavior,
      allowOvernightRange: _allowOvernightRange,
      showDurationBadge: _showDurationBadge,
      curveDirection: _curveDirection,
      showPreview: _showPreview,
      previewPosition: _previewPosition,
      autoSwitchToMinute: _autoSwitchToMinute,
      enableDialPulse: _enableDialPulse,
      dialPulseColors: [
        pulseColor,
        pulseColor == AppColors.cyanAccent
            ? const Color(0xFF38BDF8)
            : pulseColor,
      ],
      dialPulseDuration: pulseDuration,
      showQuickPresets: _showQuickPresets,
      enableDepthBlur: _enableDepthBlur,
      maxBlurSigma: _maxBlurSigma,
      minEdgeOpacity: _minEdgeOpacity,
      wheelCurveRadius: _wheelCurveRadius,
      enableHaptics: _enableHaptics,
      style: style,
      embedded: true,
      onConfirmTime: (result) {
        ByTooltipScope.close(tooltipCtx);
        setState(() => _selectedTime = result);
        ToastConfigStore.instance.showFeedback(
          context,
          message: 'Selected time: ${_formatTime(result)}',
          icon: AppIcons.successFilled,
        );
      },
      onConfirmRange: (result) {
        ByTooltipScope.close(tooltipCtx);
        setState(() => _selectedRange = result);
        final dur = result.duration(allowOvernight: _allowOvernightRange);
        ToastConfigStore.instance.showFeedback(
          context,
          message:
              'Range: ${_formatTime(result.start)} → ${_formatTime(result.end)} (${dur.inHours}h ${dur.inMinutes % 60}m)',
          icon: AppIcons.successFilled,
        );
      },
      onCancel: () => ByTooltipScope.close(tooltipCtx),
    );
  }

  Widget _buildOptionRow({
    required String label,
    required AppColorPalette colors,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
