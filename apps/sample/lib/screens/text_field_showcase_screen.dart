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

/// Interactive showcase screen for the [ByTextField] component.
class TextFieldShowcaseScreen extends StatefulWidget {
  const TextFieldShowcaseScreen({super.key});

  @override
  State<TextFieldShowcaseScreen> createState() =>
      _TextFieldShowcaseScreenState();
}

class _TextFieldShowcaseScreenState extends State<TextFieldShowcaseScreen> {
  final TextEditingController _controller = TextEditingController();

  // Active preset tracker (-1 if custom)
  int _activePresetIndex = 0;

  // 1. Variant & Custom Dimensions
  ByTextFieldVariant _variant = ByTextFieldVariant.outline;
  bool _isFullWidth = true;
  double _customWidth = 300.0;
  double _customHeight = 52.0;
  double _cornerRadius = 14.0;
  double _horizontalPadding = 16.0;

  // 2. Kinetic Motion & Debounce
  ByTextFieldMotionEffect _focusEffect = ByTextFieldMotionEffect.scalePop;
  ByTextFieldMotionEffect _errorEffect = ByTextFieldMotionEffect.shakeAndTilt;
  ByTextFieldMotionEffect _validEffect = ByTextFieldMotionEffect.scalePop;
  double _debounceMs = 1200.0;
  double _typingPulseMs = 3200.0;
  double _resultPulseMs = 900.0;
  bool _enableFocusPulse = true;
  bool _enableTypingPulse = true;
  bool _enableValidPulse = true;
  bool _enableErrorPulse = true;
  bool _syncPulseToBorder = false;
  int _focusColorIndex = 0; // Cyan
  int _typingColorIndex = 0; // Cyan
  int _validColorIndex = 2; // Success
  int _errorColorIndex = 3; // Error
  int _focusBorderColorIndex = 0; // Cyan
  int _typingBorderColorIndex = 0; // Cyan
  int _validBorderColorIndex = 2; // Success
  int _errorBorderColorIndex = 3; // Error
  double _scalePopFactor = 0.028;
  double _shakeDistance = 6.5;
  double _tiltAngle = 0.024;
  double _nodDistance = 3.5;
  bool _enableAmbientGlow = false;
  bool _enableTintFlash = false;
  bool _enableHoverSheen = false;

  // 3. Input Type, Clear Effect, Tooltip & Labels
  ByTextFieldType _type = ByTextFieldType.password;
  ByTextFieldLabelMode _labelMode = ByTextFieldLabelMode.outside;
  bool _enableClearButton = true;
  ByTextFieldClearEffect _clearEffect = ByTextFieldClearEffect.tiltDrop;
  bool _showErrorTooltip = true;
  bool _showInlineError = false;
  bool _isLoading = false;
  bool _enabled = true;

  // Live state feedback (isolated in ValueNotifier to avoid rebuilding the whole screen)
  final ValueNotifier<ByTextFieldState> _stateNotifier =
      ValueNotifier<ByTextFieldState>(ByTextFieldState.idle);

  @override
  void dispose() {
    _stateNotifier.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _resetToDefaults() {
    setState(() {
      _activePresetIndex = 0;
      _variant = ByTextFieldVariant.outline;
      _isFullWidth = true;
      _customWidth = 300.0;
      _customHeight = 52.0;
      _cornerRadius = 14.0;
      _horizontalPadding = 16.0;
      _focusEffect = ByTextFieldMotionEffect.scalePop;
      _errorEffect = ByTextFieldMotionEffect.shakeAndTilt;
      _validEffect = ByTextFieldMotionEffect.scalePop;
      _debounceMs = 1200.0;
      _typingPulseMs = 3200.0;
      _resultPulseMs = 900.0;
      _enableFocusPulse = true;
      _enableTypingPulse = true;
      _enableValidPulse = true;
      _enableErrorPulse = true;
      _syncPulseToBorder = false;
      _focusColorIndex = 0;
      _typingColorIndex = 0;
      _validColorIndex = 2;
      _errorColorIndex = 3;
      _focusBorderColorIndex = 0;
      _typingBorderColorIndex = 0;
      _validBorderColorIndex = 2;
      _errorBorderColorIndex = 3;
      _scalePopFactor = 0.028;
      _shakeDistance = 6.5;
      _tiltAngle = 0.024;
      _nodDistance = 3.5;
      _enableAmbientGlow = false;
      _enableTintFlash = false;
      _enableHoverSheen = false;
      _type = ByTextFieldType.password;
      _labelMode = ByTextFieldLabelMode.outside;
      _enableClearButton = true;
      _clearEffect = ByTextFieldClearEffect.tiltDrop;
      _showErrorTooltip = true;
      _showInlineError = false;
      _isLoading = false;
      _enabled = true;
      _controller.clear();
      _stateNotifier.value = ByTextFieldState.idle;
    });
  }

  String? _validateInput(String value) {
    if (_type == ByTextFieldType.search) return null;
    if (_type == ByTextFieldType.password) {
      if (value.length < 8) {
        return 'Password must be at least 8 characters';
      }
      if (!RegExp(r'[A-Z]').hasMatch(value)) {
        return 'Password must include an uppercase letter';
      }
      if (!RegExp(r'[0-9]').hasMatch(value)) {
        return 'Password must include a number';
      }
      if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
        return 'Password must include a special character';
      }
      return null;
    }

    if (value.trim().length < 3) {
      return 'Enter at least 3 characters';
    }
    return null;
  }

  void _showCodeDialog(BuildContext context) {
    showByCodeDialog(
      context,
      componentName: 'ByTextField',
      code: _generateCodeSnippet(),
    );
  }

  String _colorHex(Color c) =>
      'Color(0x${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()})';

  String _generateCodeSnippet() {
    final widthLine = _isFullWidth
        ? '  width: double.infinity,'
        : '  width: ${_customWidth.toInt()}.0,';
    final focusHex = _colorHex(_stateSwatchColors[_focusColorIndex]);
    final typingHex = _colorHex(_stateSwatchColors[_typingColorIndex]);
    final validHex = _colorHex(_stateSwatchColors[_validColorIndex]);
    final errorHex = _colorHex(_stateSwatchColors[_errorColorIndex]);
    final focusBorderHex = _colorHex(
      _stateSwatchColors[
          _syncPulseToBorder ? _focusColorIndex : _focusBorderColorIndex],
    );
    final typingBorderHex = _colorHex(
      _stateSwatchColors[
          _syncPulseToBorder ? _typingColorIndex : _typingBorderColorIndex],
    );
    final validBorderHex = _colorHex(
      _stateSwatchColors[
          _syncPulseToBorder ? _validColorIndex : _validBorderColorIndex],
    );
    final errorBorderHex = _colorHex(
      _stateSwatchColors[
          _syncPulseToBorder ? _errorColorIndex : _errorBorderColorIndex],
    );
    final styleBlock = '''
  style: const ByTextFieldStyle(
    focusedBorderColor: $focusBorderHex,
    typingBorderColor: $typingBorderHex,
    validBorderColor: $validBorderHex,
    errorBorderColor: $errorBorderHex,
  ),''';
    final isSearch = _type == ByTextFieldType.search;
    return '''
ByTextField(
  type: ByTextFieldType.${_type.name},
  label: '${_type == ByTextFieldType.password ? 'Account Password' : (isSearch ? 'Search' : 'Input Field')}',
  hintText: '${_type == ByTextFieldType.password ? 'Min 8 chars, uppercase, number & symbol' : (isSearch ? 'Search components...' : 'Enter value...')}',
  variant: ByTextFieldVariant.${_variant.name},
  labelMode: ByTextFieldLabelMode.${_labelMode.name},
  enableClearButton: $_enableClearButton,
  clearEffect: ByTextFieldClearEffect.${_clearEffect.name},
  isLoading: $_isLoading,
  enabled: $_enabled,
$widthLine
  height: ${_customHeight.toInt()}.0,
  padding: const EdgeInsets.symmetric(horizontal: ${_horizontalPadding.toInt()}.0, vertical: 10.0),
  borderRadius: BorderRadius.circular(${_cornerRadius.toInt()}.0),
  debounceDuration: const Duration(milliseconds: ${_debounceMs.toInt()}),
  typingPulseDuration: const Duration(milliseconds: ${_typingPulseMs.toInt()}),
  resultPulseDuration: const Duration(milliseconds: ${_resultPulseMs.toInt()}),
  enableFocusPulse: $_enableFocusPulse,
  enableTypingPulse: $_enableTypingPulse,
  enableValidPulse: $_enableValidPulse,
  enableErrorPulse: $_enableErrorPulse,
  focusPulseColors: const [$focusHex],
  typingPulseColors: const [$typingHex],
  validPulseColors: const [$validHex],
  errorPulseColors: const [$errorHex],$styleBlock
  focusEffect: ByTextFieldMotionEffect.${_focusEffect.name},
  errorEffect: ByTextFieldMotionEffect.${_errorEffect.name},
  validEffect: ByTextFieldMotionEffect.${_validEffect.name},
  scalePopFactor: ${_scalePopFactor.toStringAsFixed(3)},
  shakeDistance: ${_shakeDistance.toStringAsFixed(1)},
  tiltAngle: ${_tiltAngle.toStringAsFixed(3)},
  nodDistance: ${_nodDistance.toStringAsFixed(1)},
  enableAmbientGlow: $_enableAmbientGlow,
  enableTintFlash: $_enableTintFlash,
  enableHoverSheen: $_enableHoverSheen,
  showErrorTooltip: $_showErrorTooltip,
  showInlineError: $_showInlineError,
  validator: (value) {
    if (value.trim().length < 3) return 'Enter at least 3 characters';
    return null;
  },
)''';
  }

  void _showParamsDialog(BuildContext context) {
    showWidgetParametersDialog(
      context,
      howToTry:
          'Type into the preview field and pause for the debounce duration to trigger validation. Invalid input shakes the field and reveals a suffix error tooltip; valid input plays a scale-pop and green border pulse.',
      howToTryIcon: AppIcons.touch,
      parameters: const [
        WidgetParamInfo(
          name: 'variant',
          type: 'ByTextFieldVariant',
          defaultValue: 'outline',
          description:
              'Visual surface preset (filled, outline, glass, or ghost).',
        ),
        WidgetParamInfo(
          name: 'width / height / padding',
          type: 'double? / EdgeInsetsGeometry?',
          description:
              'Custom geometry overrides allowing full control over dimensions.',
        ),
        WidgetParamInfo(
          name: 'debounceDuration',
          type: 'Duration',
          defaultValue: '1200ms',
          description:
              'Inactivity delay after typing before validation executes.',
        ),
        WidgetParamInfo(
          name: 'focusEffect / errorEffect / validEffect',
          type: 'ByTextFieldMotionEffect',
          description:
              'Kinetic container animations (scalePop, shake, shakeAndTilt).',
        ),
        WidgetParamInfo(
          name: 'type',
          type: 'ByTextFieldType',
          defaultValue: 'text',
          description:
              'Functional preset (text, password with *, search, number, decimal, email, phone, url, multiline).',
        ),
        WidgetParamInfo(
          name: 'enableClearButton / clearEffect',
          type: 'bool? / ByTextFieldClearEffect',
          defaultValue: 'tiltDrop',
          description:
              'Trailing clear button with kinetic snapshot animations (none, fade, tiltDrop, scatter).',
        ),
        WidgetParamInfo(
          name: 'showErrorTooltip',
          type: 'bool',
          defaultValue: 'true',
          description:
              'Displays validation errors in a text-only ByTooltip above the suffix.',
        ),
      ],
    );
  }

  static const List<Color> _stateSwatchColors = [
    AppColors.cyanAccent,
    AppColors.primary,
    AppColors.success,
    AppColors.error,
    AppColors.warning,
    AppColors.primaryAccent,
    AppColors.info,
    AppColors.roseAccent,
    AppColors.tealAccent,
    Colors.white,
    Colors.black,
  ];

  Widget _horizontalChips(List<Widget> chips) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: chips
            .map((c) => Padding(padding: const EdgeInsets.only(right: 8), child: c))
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final focusColor = _stateSwatchColors[_focusColorIndex];
    final typingColor = _stateSwatchColors[_typingColorIndex];
    final validColor = _stateSwatchColors[_validColorIndex];
    final errorColor = _stateSwatchColors[_errorColorIndex];
    final focusBorderColor = _syncPulseToBorder
        ? focusColor
        : _stateSwatchColors[_focusBorderColorIndex];
    final typingBorderColor = _syncPulseToBorder
        ? typingColor
        : _stateSwatchColors[_typingBorderColorIndex];
    final validBorderColor = _syncPulseToBorder
        ? validColor
        : _stateSwatchColors[_validBorderColorIndex];
    final errorBorderColor = _syncPulseToBorder
        ? errorColor
        : _stateSwatchColors[_errorBorderColorIndex];

    return ByScrollScope(
      child: Scaffold(
        backgroundColor: colors.scaffoldBg,
        extendBodyBehindAppBar: true,
        appBar: ByAppBar(
          child: ByShowcaseHeader(
            componentName: 'ByTextField',
            onReset: _resetToDefaults,
            onOpenParams: () => _showParamsDialog(context),
            onViewCode: () => _showCodeDialog(context),
          ),
        ),
        drawer: const ByDrawer(activeComponent: 'ByTextField'),
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            12,
            ByAppBar.getContentTopPadding(context, extra: 10),
            12,
            24,
          ),
          children: [
            // 1. Active Configuration Preview
            ValueListenableBuilder<ByTextFieldState>(
              valueListenable: _stateNotifier,
              builder: (context, currentState, _) {
                return ByShowcasePreviewCard(
                  icon: Icons.text_fields_rounded,
                  subtitle: 'Live metrics for ByTextField configuration state',
                  description:
                      'Kinetic input with continuous typing pulse, debounce validation, and suffix error tooltip.',
                  metrics: [
                    ByMetricBadge(
                      label: 'Variant',
                      value: _variant.name.toUpperCase(),
                    ),
                    ByMetricBadge(
                      label: 'Size',
                      value:
                          '${_isFullWidth ? "Full" : "${_customWidth.toInt()}px"} × ${_customHeight.toInt()}px',
                    ),
                    ByMetricBadge(
                      label: 'State',
                      value: currentState.name.toUpperCase(),
                    ),
                    ByMetricBadge(
                      label: 'Debounce',
                      value: '${_debounceMs.toInt()}ms',
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),

            // 2. Preset Example
            ByShowcasePresetCard(
              presets: [
                ByShowcasePresetItem(
                  label: 'Register Password',
                  themeColor: AppColors.primary,
                  isSelected: _activePresetIndex == 0,
                  onTap: () {
                    setState(() {
                      _activePresetIndex = 0;
                      _variant = ByTextFieldVariant.outline;
                      _isFullWidth = true;
                      _customHeight = 52.0;
                      _cornerRadius = 14.0;
                      _horizontalPadding = 16.0;
                      _type = ByTextFieldType.password;
                      _labelMode = ByTextFieldLabelMode.outside;
                      _enableClearButton = true;
                      _debounceMs = 1200.0;
                      _focusEffect = ByTextFieldMotionEffect.scalePop;
                      _errorEffect = ByTextFieldMotionEffect.shakeAndTilt;
                      _validEffect = ByTextFieldMotionEffect.scalePop;
                      _showErrorTooltip = true;
                    });
                  },
                ),
                ByShowcasePresetItem(
                  label: 'Glass Search',
                  themeColor: AppColors.cyanAccent,
                  isSelected: _activePresetIndex == 1,
                  onTap: () {
                    setState(() {
                      _activePresetIndex = 1;
                      _variant = ByTextFieldVariant.glass;
                      _isFullWidth = true;
                      _customHeight = 50.0;
                      _cornerRadius = 25.0;
                      _horizontalPadding = 20.0;
                      _type = ByTextFieldType.search;
                      _labelMode = ByTextFieldLabelMode.none;
                      _enableClearButton = true;
                      _clearEffect = ByTextFieldClearEffect.scatter;
                      _enableTypingPulse = false;
                      _debounceMs = 500.0;
                      _isLoading = false;
                      _showErrorTooltip = false;
                    });
                  },
                ),
                ByShowcasePresetItem(
                  label: 'Compact Pill',
                  themeColor: AppColors.primaryAccent,
                  isSelected: _activePresetIndex == 2,
                  onTap: () {
                    setState(() {
                      _activePresetIndex = 2;
                      _variant = ByTextFieldVariant.filled;
                      _isFullWidth = false;
                      _customWidth = 280.0;
                      _customHeight = 42.0;
                      _cornerRadius = 21.0;
                      _horizontalPadding = 16.0;
                      _type = ByTextFieldType.number;
                      _labelMode = ByTextFieldLabelMode.none;
                      _debounceMs = 1000.0;
                    });
                  },
                ),
                ByShowcasePresetItem(
                  label: 'Tall Hero Input',
                  themeColor: AppColors.success,
                  isSelected: _activePresetIndex == 3,
                  onTap: () {
                    setState(() {
                      _activePresetIndex = 3;
                      _variant = ByTextFieldVariant.filled;
                      _isFullWidth = true;
                      _customHeight = 64.0;
                      _cornerRadius = 18.0;
                      _horizontalPadding = 20.0;
                      _type = ByTextFieldType.multiline;
                      _labelMode = ByTextFieldLabelMode.floating;
                      _debounceMs = 1500.0;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 3. Integration Banner
            const ByShowcaseIntegrationBanner(
              componentName: 'ByDynamicBorder & ByTooltip',
              description:
                  'ByTextField combines ByDynamicBorder perimeter pulses for typing and validation states with ByTooltip for suffix error messages.',
            ),
            const SizedBox(height: 16),

            // 4. Standalone Widget Display
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.border, width: 1.2),
              ),
              child: Center(
                child: ByTextField(
                  controller: _controller,
                  type: _type,
                  label: _type == ByTextFieldType.password
                      ? 'Account Password'
                      : (_type == ByTextFieldType.search ? null : 'Input'),
                  hintText: _type == ByTextFieldType.password
                      ? 'Min 8 chars, uppercase, number & symbol'
                      : (_type == ByTextFieldType.search
                          ? 'Search components...'
                          : 'Enter ${_type.name}...'),
                  variant: _variant,
                  labelMode: _labelMode,
                  isLoading: _isLoading,
                  enabled: _enabled,
                  enableClearButton: _enableClearButton,
                  clearEffect: _clearEffect,
                  width: _isFullWidth ? double.infinity : _customWidth,
                  height: _customHeight,
                  padding: EdgeInsets.symmetric(
                    horizontal: _horizontalPadding,
                    vertical: 10.0,
                  ),
                  borderRadius: BorderRadius.circular(_cornerRadius),
                  debounceDuration: Duration(milliseconds: _debounceMs.toInt()),
                  typingPulseDuration: Duration(milliseconds: _typingPulseMs.toInt()),
                  loadingPulseDuration: Duration(milliseconds: _typingPulseMs.toInt()),
                  resultPulseDuration: Duration(milliseconds: _resultPulseMs.toInt()),
                  enableFocusPulse: _enableFocusPulse,
                  enableTypingPulse: _enableTypingPulse,
                  enableValidPulse: _enableValidPulse,
                  enableErrorPulse: _enableErrorPulse,
                  focusPulseColors: [focusColor],
                  typingPulseColors: [typingColor],
                  validPulseColors: [validColor],
                  errorPulseColors: [errorColor],
                  style: ByTextFieldStyle(
                    focusedBorderColor: focusBorderColor,
                    typingBorderColor: typingBorderColor,
                    validBorderColor: validBorderColor,
                    errorBorderColor: errorBorderColor,
                  ),
                  scalePopFactor: _scalePopFactor,
                  shakeDistance: _shakeDistance,
                  tiltAngle: _tiltAngle,
                  nodDistance: _nodDistance,
                  enableAmbientGlow: _enableAmbientGlow,
                  enableTintFlash: _enableTintFlash,
                  enableHoverSheen: _enableHoverSheen,
                  focusEffect: _focusEffect,
                  errorEffect: _errorEffect,
                  validEffect: _validEffect,
                  showErrorTooltip: _showErrorTooltip,
                  showInlineError: _showInlineError,
                  validator: _type == ByTextFieldType.search
                      ? null
                      : _validateInput,
                  onSearch: _type == ByTextFieldType.search
                      ? (q) async {
                          if (q.isEmpty) return;
                          await Future<void>.delayed(
                            const Duration(milliseconds: 1400),
                          );
                          if (context.mounted) {
                            ToastConfigStore.instance.showFeedback(
                              context,
                              message: 'Found results for "$q"',
                              icon: AppIcons.successFilled,
                            );
                          }
                        }
                      : null,
                  onStateChanged: (next) {
                    if (mounted) {
                      _stateNotifier.value = next;
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),

            // 5. Numbered Control Cards
            ByShowcaseControlCard(
              title: '1. VARIANT & CUSTOM DIMENSIONS',
              icon: Icons.straighten_rounded,
              children: [
                Text(
                  'Surface Variant:',
                  style: AppTextStyle.fieldLabel
                      .copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: 8),
                _horizontalChips(
                  ByTextFieldVariant.values.map((v) {
                    return ByShowcaseChoiceChip(
                      label: v.name.toUpperCase(),
                      isSelected: _variant == v,
                      onTap: () {
                        setState(() {
                          _variant = v;
                          _activePresetIndex = -1;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                ByShowcaseSwitchTile(
                  title: 'Full Width Container',
                  value: _isFullWidth,
                  onChanged: (val) {
                    setState(() {
                      _isFullWidth = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                if (!_isFullWidth)
                  ByShowcaseSliderTile(
                    label: 'Custom Width:',
                    value: _customWidth,
                    min: 200,
                    max: 360,
                    divisions: 16,
                    suffix: 'px',
                    onChanged: (val) {
                      setState(() {
                        _customWidth = val;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ByShowcaseSliderTile(
                  label: 'Custom Height:',
                  value: _customHeight,
                  min: 36,
                  max: 76,
                  divisions: 20,
                  suffix: 'px',
                  onChanged: (val) {
                    setState(() {
                      _customHeight = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                ByShowcaseSliderTile(
                  label: 'Corner Radius:',
                  value: _cornerRadius,
                  min: 0,
                  max: 32,
                  divisions: 16,
                  suffix: 'px',
                  onChanged: (val) {
                    setState(() {
                      _cornerRadius = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                ByShowcaseSliderTile(
                  label: 'Horizontal Padding:',
                  value: _horizontalPadding,
                  min: 8,
                  max: 28,
                  divisions: 10,
                  suffix: 'px',
                  onChanged: (val) {
                    setState(() {
                      _horizontalPadding = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            ByShowcaseControlCard(
              title: '2. KINETIC MOTION & DEBOUNCE',
              icon: Icons.bolt_rounded,
              children: [
                Text(
                  'Focus Effect:',
                  style: AppTextStyle.fieldLabel
                      .copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: 8),
                _horizontalChips(
                  ByTextFieldMotionEffect.values.map((e) {
                    return ByShowcaseChoiceChip(
                      label: e.name,
                      isSelected: _focusEffect == e,
                      onTap: () {
                        setState(() {
                          _focusEffect = e;
                          _activePresetIndex = -1;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  'Error Effect:',
                  style: AppTextStyle.fieldLabel
                      .copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: 8),
                _horizontalChips(
                  ByTextFieldMotionEffect.values.map((e) {
                    return ByShowcaseChoiceChip(
                      label: e.name,
                      isSelected: _errorEffect == e,
                      onTap: () {
                        setState(() {
                          _errorEffect = e;
                          _activePresetIndex = -1;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  'Valid Effect:',
                  style: AppTextStyle.fieldLabel
                      .copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: 8),
                _horizontalChips(
                  ByTextFieldMotionEffect.values.map((e) {
                    return ByShowcaseChoiceChip(
                      label: e.name,
                      isSelected: _validEffect == e,
                      onTap: () {
                        setState(() {
                          _validEffect = e;
                          _activePresetIndex = -1;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                ByShowcaseSliderTile(
                  label: 'Debounce Duration:',
                  value: _debounceMs,
                  min: 400,
                  max: 2500,
                  divisions: 21,
                  suffix: 'ms',
                  onChanged: (val) {
                    setState(() {
                      _debounceMs = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                ByShowcaseSliderTile(
                  label: 'Scale Pop Amplitude:',
                  value: _scalePopFactor * 100,
                  min: 1.0,
                  max: 8.0,
                  divisions: 14,
                  suffix: '%',
                  onChanged: (val) {
                    setState(() {
                      _scalePopFactor = val / 100.0;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                ByShowcaseSliderTile(
                  label: 'Shake Distance:',
                  value: _shakeDistance,
                  min: 2.0,
                  max: 16.0,
                  divisions: 14,
                  suffix: 'px',
                  onChanged: (val) {
                    setState(() {
                      _shakeDistance = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                ByShowcaseSliderTile(
                  label: 'Tilt Angle:',
                  value: _tiltAngle,
                  min: 0.0,
                  max: 0.08,
                  divisions: 16,
                  suffix: 'rad',
                  onChanged: (val) {
                    setState(() {
                      _tiltAngle = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                ByShowcaseSliderTile(
                  label: 'Nod Distance:',
                  value: _nodDistance,
                  min: 1.0,
                  max: 8.0,
                  divisions: 14,
                  suffix: 'px',
                  onChanged: (val) {
                    setState(() {
                      _nodDistance = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                ByShowcaseSwitchTile(
                  title: 'Breathing Ambient Glow',
                  value: _enableAmbientGlow,
                  onChanged: (val) {
                    setState(() {
                      _enableAmbientGlow = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Status Tint Flash',
                  value: _enableTintFlash,
                  onChanged: (val) {
                    setState(() {
                      _enableTintFlash = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Hover Border Sheen (Desktop/Web)',
                  value: _enableHoverSheen,
                  onChanged: (val) {
                    setState(() {
                      _enableHoverSheen = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Sync Pulse Color to Border',
                  value: _syncPulseToBorder,
                  onChanged: (val) {
                    setState(() {
                      _syncPulseToBorder = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Focus Border Pulse (One-Shot)',
                  value: _enableFocusPulse,
                  onChanged: (val) {
                    setState(() {
                      _enableFocusPulse = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                if (_enableFocusPulse) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Focus Pulse Color:',
                    style: AppTextStyle.caption
                        .copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  ByColorPalette(
                    items: _stateSwatchColors
                        .map((c) => ByColorPaletteItem.fromColor(c))
                        .toList(),
                    selectedIndex: _focusColorIndex,
                    onSelected: (index) {
                      setState(() {
                        _focusColorIndex = index;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
                if (!_syncPulseToBorder) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Focus Border Color:',
                    style: AppTextStyle.caption
                        .copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  ByColorPalette(
                    items: _stateSwatchColors
                        .map((c) => ByColorPaletteItem.fromColor(c))
                        .toList(),
                    selectedIndex: _focusBorderColorIndex,
                    onSelected: (index) {
                      setState(() {
                        _focusBorderColorIndex = index;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 14),
                ByShowcaseSwitchTile(
                  title: 'Continuous Typing Pulse',
                  value: _enableTypingPulse,
                  onChanged: (val) {
                    setState(() {
                      _enableTypingPulse = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                if (_enableTypingPulse) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Typing Pulse Color:',
                    style: AppTextStyle.caption
                        .copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  ByColorPalette(
                    items: _stateSwatchColors
                        .map((c) => ByColorPaletteItem.fromColor(c))
                        .toList(),
                    selectedIndex: _typingColorIndex,
                    onSelected: (index) {
                      setState(() {
                        _typingColorIndex = index;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
                if (!_syncPulseToBorder) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Typing Border Color:',
                    style: AppTextStyle.caption
                        .copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  ByColorPalette(
                    items: _stateSwatchColors
                        .map((c) => ByColorPaletteItem.fromColor(c))
                        .toList(),
                    selectedIndex: _typingBorderColorIndex,
                    onSelected: (index) {
                      setState(() {
                        _typingBorderColorIndex = index;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 14),
                ByShowcaseSwitchTile(
                  title: 'Valid Pulse (One-Shot)',
                  value: _enableValidPulse,
                  onChanged: (val) {
                    setState(() {
                      _enableValidPulse = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                if (_enableValidPulse) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Valid Pulse Color:',
                    style: AppTextStyle.caption
                        .copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  ByColorPalette(
                    items: _stateSwatchColors
                        .map((c) => ByColorPaletteItem.fromColor(c))
                        .toList(),
                    selectedIndex: _validColorIndex,
                    onSelected: (index) {
                      setState(() {
                        _validColorIndex = index;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
                if (!_syncPulseToBorder) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Valid Border Color:',
                    style: AppTextStyle.caption
                        .copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  ByColorPalette(
                    items: _stateSwatchColors
                        .map((c) => ByColorPaletteItem.fromColor(c))
                        .toList(),
                    selectedIndex: _validBorderColorIndex,
                    onSelected: (index) {
                      setState(() {
                        _validBorderColorIndex = index;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 14),
                ByShowcaseSwitchTile(
                  title: 'Error Pulse (One-Shot)',
                  value: _enableErrorPulse,
                  onChanged: (val) {
                    setState(() {
                      _enableErrorPulse = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                if (_enableErrorPulse) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Error Pulse Color:',
                    style: AppTextStyle.caption
                        .copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  ByColorPalette(
                    items: _stateSwatchColors
                        .map((c) => ByColorPaletteItem.fromColor(c))
                        .toList(),
                    selectedIndex: _errorColorIndex,
                    onSelected: (index) {
                      setState(() {
                        _errorColorIndex = index;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
                if (!_syncPulseToBorder) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Error Border Color:',
                    style: AppTextStyle.caption
                        .copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  ByColorPalette(
                    items: _stateSwatchColors
                        .map((c) => ByColorPaletteItem.fromColor(c))
                        .toList(),
                    selectedIndex: _errorBorderColorIndex,
                    onSelected: (index) {
                      setState(() {
                        _errorBorderColorIndex = index;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
                if (_enableFocusPulse ||
                    _enableTypingPulse ||
                    _enableValidPulse ||
                    _enableErrorPulse) ...[
                  const SizedBox(height: 14),
                  ByShowcaseSliderTile(
                    label: 'One-Shot Pulse Duration:',
                    value: _resultPulseMs,
                    min: 300,
                    max: 2500,
                    divisions: 22,
                    suffix: 'ms',
                    onChanged: (val) {
                      setState(() {
                        _resultPulseMs = val;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                  ByShowcaseSliderTile(
                    label: 'Typing / Loading Pulse Duration:',
                    value: _typingPulseMs,
                    min: 1200,
                    max: 5000,
                    divisions: 19,
                    suffix: 'ms',
                    onChanged: (val) {
                      setState(() {
                        _typingPulseMs = val;
                        _activePresetIndex = -1;
                      });
                    },
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),

            ByShowcaseControlCard(
              title: '3. INPUT TYPE, CLEAR & LABELS',
              icon: Icons.security_rounded,
              children: [
                Text(
                  'Input Type:',
                  style: AppTextStyle.fieldLabel
                      .copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: 8),
                _horizontalChips(
                  ByTextFieldType.values.map((t) {
                    return ByShowcaseChoiceChip(
                      label: t.name.toUpperCase(),
                      isSelected: _type == t,
                      onTap: () {
                        setState(() {
                          _type = t;
                          _activePresetIndex = -1;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  'Label Mode:',
                  style: AppTextStyle.fieldLabel
                      .copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: 8),
                _horizontalChips(
                  ByTextFieldLabelMode.values.map((mode) {
                    return ByShowcaseChoiceChip(
                      label: mode.name.toUpperCase(),
                      isSelected: _labelMode == mode,
                      onTap: () {
                        setState(() {
                          _labelMode = mode;
                          _activePresetIndex = -1;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Enable Clear Button (×)',
                  value: _enableClearButton,
                  onChanged: (val) {
                    setState(() {
                      _enableClearButton = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                if (_enableClearButton) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Clear Text Animation:',
                    style: AppTextStyle.fieldLabel
                        .copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  _horizontalChips(
                    ByTextFieldClearEffect.values.map((eff) {
                      return ByShowcaseChoiceChip(
                        label: eff.name,
                        isSelected: _clearEffect == eff,
                        onTap: () {
                          setState(() {
                            _clearEffect = eff;
                            _activePresetIndex = -1;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                ByShowcaseSwitchTile(
                  title: 'Show Suffix Error Tooltip',
                  value: _showErrorTooltip,
                  onChanged: (val) {
                    setState(() {
                      _showErrorTooltip = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Show Inline Error Below',
                  value: _showInlineError,
                  onChanged: (val) {
                    setState(() {
                      _showInlineError = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Loading State (Top-Left Pulse)',
                  value: _isLoading,
                  onChanged: (val) {
                    setState(() {
                      _isLoading = val;
                      _activePresetIndex = -1;
                    });
                  },
                ),
                const SizedBox(height: 8),
                ByShowcaseSwitchTile(
                  title: 'Enabled',
                  value: _enabled,
                  onChanged: (val) {
                    setState(() {
                      _enabled = val;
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
