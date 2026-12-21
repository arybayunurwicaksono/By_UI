import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dynamic_border/by_dynamic_border.dart';
import '../dynamic_border/by_dynamic_border_controller.dart';
import '../dynamic_border/by_dynamic_border_layer.dart';
import '../tooltip/by_tooltip.dart';
import '../tooltip/by_tooltip_enums.dart';
import 'by_text_field_defaults.dart';
import 'by_text_field_enums.dart';
import 'by_text_field_style.dart';

/// A kinetic, validation-aware text input component with dynamic border pulses,
/// debounce-driven validation/search, suffix error [ByTooltip] integration,
/// and kinetic clear-text animations.
class ByTextField extends StatefulWidget {
  /// Optional external text editing controller.
  final TextEditingController? controller;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Initial text value when [controller] is not provided.
  final String? initialValue;

  /// Functional input type preset (`text`, `password`, `search`, `number`,
  /// `decimal`, `email`, `phone`, `url`, `multiline`).
  final ByTextFieldType type;

  /// Optional label text rendered according to [labelMode].
  final String? label;

  /// Placeholder hint text shown when the field is empty.
  final String? hintText;

  /// Optional helper text shown below the field when not in error state.
  final String? helperText;

  /// Explicit error text override. When non-null, forces error state.
  final String? errorText;

  /// Visual variant preset (`filled`, `outline`, `glass`, `ghost`).
  final ByTextFieldVariant variant;

  /// Sizing preset (`small`, `medium`, `large`).
  final ByTextFieldSize size;

  /// Label presentation mode (`floating`, `outside`, `none`).
  final ByTextFieldLabelMode labelMode;

  /// Whether the input is enabled and interactive.
  final bool enabled;

  /// Whether the input is read-only.
  final bool readOnly;

  /// Character used to mask text when [type] is [ByTextFieldType.password] or
  /// [obscureText] is true. Defaults to `'*'`.
  final String obscuringCharacter;

  /// Explicit obscure state override when [type] is not [ByTextFieldType.password].
  final bool obscureText;

  /// Whether to show a trailing clear (`×`) button when text is non-empty.
  ///
  /// When `null`, defaults to `true` for [ByTextFieldType.search] and `false` otherwise.
  final bool? enableClearButton;

  /// Kinetic animation played on the text snapshot when cleared via the clear button.
  final ByTextFieldClearEffect clearEffect;

  /// Optional leading widget in the prefix slot.
  ///
  /// When `null` and [type] is [ByTextFieldType.search], defaults to a search icon.
  final Widget? prefix;

  /// Optional trailing widget in the suffix slot.
  final Widget? suffix;

  /// Synchronous validator invoked after [debounceDuration] or form validation.
  ///
  /// Returning `null` marks the field as valid; returning a non-empty string
  /// marks the field as invalid with that message.
  final String? Function(String value)? validator;

  /// Asynchronous validator invoked after [debounceDuration] when [validator] passes.
  final Future<String?> Function(String value)? onAsyncValidate;

  /// Debounced (and Enter-submit) search callback.
  ///
  /// When returning a [Future], displays the suffix loading indicator until it
  /// completes without marking the border green (`valid`) or red (`error`).
  final FutureOr<void> Function(String query)? onSearch;

  /// Debounce duration after the user stops typing before validation or search runs.
  ///
  /// Defaults to `1200ms` (or `500ms` in [ByTextField.search]).
  final Duration debounceDuration;

  /// Whether the field is in an external loading state.
  ///
  /// When `true` (or while an async [onSearch]/[onAsyncValidate] future is in
  /// flight), triggers a slow periodic [ByDynamicBorderLayer] pulse starting
  /// from [loadingPulseOrigin] until loading completes.
  final bool isLoading;

  /// Starting perimeter origin for the loading pulse. Defaults to [ByBorderOrigin.topLeft].
  final ByBorderOrigin loadingPulseOrigin;

  /// Duration of one perimeter circuit for the slow loading pulse.
  final Duration loadingPulseDuration;

  /// Rest interval between periodic loading pulse cycles.
  final Duration? loadingPulseInterval;

  /// Whether to run validation/search automatically after [debounceDuration] of inactivity.
  final bool validateOnPause;

  /// Whether to show a one-shot perimeter pulse when the field gains focus.
  final bool enableFocusPulse;

  /// Whether to show a slow continuous perimeter pulse while typing/debouncing.
  ///
  /// When `null`, defaults to `false` for [ByTextFieldType.search] (so pulsing
  /// only runs during loading after debounce) and `true` for other types.
  final bool? enableTypingPulse;

  /// Whether to show a perimeter pulse when validation succeeds.
  final bool enableValidPulse;

  /// Whether to show a perimeter pulse when validation fails.
  final bool enableErrorPulse;

  /// Repeat count for the focus-state pulse (`1` = one-shot, `null` = infinite).
  final int? focusPulseRepeatCount;

  /// Repeat count for the valid-state pulse (`1` = one-shot, `null` = infinite).
  final int? validPulseRepeatCount;

  /// Repeat count for the error-state pulse (`1` = one-shot, `null` = infinite).
  final int? errorPulseRepeatCount;

  /// Optional gradient/solid colors for the focus pulse.
  final List<Color>? focusPulseColors;

  /// Optional gradient/solid colors for the typing pulse.
  final List<Color>? typingPulseColors;

  /// Optional gradient/solid colors for the valid pulse.
  final List<Color>? validPulseColors;

  /// Optional gradient/solid colors for the error pulse.
  final List<Color>? errorPulseColors;

  /// Scale amplitude for [ByTextFieldMotionEffect.scalePop] (e.g. `0.028` = +2.8%).
  final double scalePopFactor;

  /// Horizontal displacement amplitude in logical pixels for shake effects.
  final double shakeDistance;

  /// Maximum Z-axis rotation angle in radians for [ByTextFieldMotionEffect.shakeAndTilt].
  final double tiltAngle;

  /// Vertical displacement amplitude in logical pixels for [ByTextFieldMotionEffect.nod].
  final double nodDistance;

  /// Whether to show a soft breathing ambient glow shadow when focused or valid.
  final bool enableAmbientGlow;

  /// Whether to flash a brief status tint inside the input when valid or error triggers.
  final bool enableTintFlash;

  /// Whether to render a cursor-following border sheen on hover (Desktop/Web).
  final bool enableHoverSheen;

  /// Duration of one perimeter circuit for the slow typing pulse.
  final Duration typingPulseDuration;

  /// Duration of the one-shot pulse on valid or error transitions.
  final Duration resultPulseDuration;

  /// Optional duration override for the focus pulse. Defaults to [resultPulseDuration].
  final Duration? focusPulseDuration;

  /// Optional duration override for the valid pulse. Defaults to [resultPulseDuration].
  final Duration? validPulseDuration;

  /// Optional duration override for the error pulse. Defaults to [resultPulseDuration].
  final Duration? errorPulseDuration;

  /// Kinetic motion effect triggered on focus.
  final ByTextFieldMotionEffect focusEffect;

  /// Kinetic motion effect triggered when validation fails.
  final ByTextFieldMotionEffect errorEffect;

  /// Kinetic motion effect triggered when validation succeeds.
  final ByTextFieldMotionEffect validEffect;

  /// Whether [focusEffect] should replay on every focus gain instead of only the first.
  ///
  /// Defaults to `true`.
  final bool repeatFocusEffect;

  /// Duration of kinetic motion effects (`scalePop`, `shake`, `shakeAndTilt`, `nod`, `squashPop`).
  final Duration motionDuration;

  /// Whether to display the error message inside a [ByTooltip] below the suffix info icon.
  final bool showErrorTooltip;

  /// Offset applied to the suffix error [ByTooltip] relative to the info icon.
  final Offset errorTooltipOffset;

  /// Whether to also show error text inline below the input container.
  final bool showInlineError;

  /// Styling overrides for colors, borders, typography, blur, and pulse beams.
  final ByTextFieldStyle? style;

  /// Explicit width override.
  final double? width;

  /// Explicit minimum height override.
  final double? height;

  /// Explicit inner content padding override.
  final EdgeInsetsGeometry? padding;

  /// Explicit corner radius override.
  final BorderRadius? borderRadius;

  /// Keyboard type override for the underlying [TextField].
  final TextInputType? keyboardType;

  /// Keyboard action button override.
  final TextInputAction? textInputAction;

  /// Input formatters override.
  final List<TextInputFormatter>? inputFormatters;

  /// Minimum number of lines for multiline input.
  final int minLines;

  /// Maximum number of lines for multiline input.
  final int? maxLines;

  /// Maximum character length.
  final int? maxLength;

  /// Auto-correct toggle.
  final bool autocorrect;

  /// Auto-focus toggle.
  final bool autofocus;

  /// Called whenever the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits via keyboard action.
  final ValueChanged<String>? onSubmitted;

  /// Called when the input is tapped.
  final VoidCallback? onTap;

  /// Called when the resolved [ByTextFieldState] changes.
  final ValueChanged<ByTextFieldState>? onStateChanged;

  const ByTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.type = ByTextFieldType.text,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.variant = ByTextFieldVariant.outline,
    this.size = ByTextFieldSize.medium,
    this.labelMode = ByTextFieldLabelMode.outside,
    this.enabled = true,
    this.readOnly = false,
    this.obscuringCharacter = '*',
    this.obscureText = false,
    this.enableClearButton,
    this.clearEffect = ByTextFieldClearEffect.tiltDrop,
    this.prefix,
    this.suffix,
    this.validator,
    this.onAsyncValidate,
    this.onSearch,
    this.debounceDuration = ByTextFieldDefaults.defaultDebounceDuration,
    this.isLoading = false,
    this.loadingPulseOrigin = ByBorderOrigin.topLeft,
    this.loadingPulseDuration = const Duration(milliseconds: 3400),
    this.loadingPulseInterval = const Duration(milliseconds: 800),
    this.validateOnPause = true,
    this.enableFocusPulse = false,
    this.enableTypingPulse,
    this.enableValidPulse = true,
    this.enableErrorPulse = true,
    this.focusPulseRepeatCount = 1,
    this.validPulseRepeatCount = 1,
    this.errorPulseRepeatCount = 1,
    this.focusPulseColors,
    this.typingPulseColors,
    this.validPulseColors,
    this.errorPulseColors,
    this.scalePopFactor = 0.028,
    this.shakeDistance = 6.5,
    this.tiltAngle = 0.024,
    this.nodDistance = 3.5,
    this.enableAmbientGlow = false,
    this.enableTintFlash = false,
    this.enableHoverSheen = false,
    this.typingPulseDuration = ByTextFieldDefaults.defaultTypingPulseDuration,
    this.resultPulseDuration = ByTextFieldDefaults.defaultResultPulseDuration,
    this.focusPulseDuration,
    this.validPulseDuration,
    this.errorPulseDuration,
    this.focusEffect = ByTextFieldMotionEffect.scalePop,
    this.errorEffect = ByTextFieldMotionEffect.shakeAndTilt,
    this.validEffect = ByTextFieldMotionEffect.scalePop,
    this.repeatFocusEffect = true,
    this.motionDuration = ByTextFieldDefaults.defaultMotionDuration,
    this.showErrorTooltip = true,
    this.errorTooltipOffset = const Offset(0, 8),
    this.showInlineError = false,
    this.style,
    this.width,
    this.height,
    this.padding,
    this.borderRadius,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.minLines = 1,
    this.maxLines = 1,
    this.maxLength,
    this.autocorrect = true,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onStateChanged,
  });

  /// Creates a search-optimized [ByTextField] with leading search icon,
  /// trailing clear button, pill radius, and `500ms` debounce.
  const ByTextField.search({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.hintText = 'Search...',
    this.variant = ByTextFieldVariant.glass,
    this.size = ByTextFieldSize.medium,
    this.enabled = true,
    this.readOnly = false,
    this.enableClearButton = true,
    this.clearEffect = ByTextFieldClearEffect.tiltDrop,
    this.prefix,
    this.suffix,
    this.onSearch,
    this.debounceDuration = const Duration(milliseconds: 500),
    this.isLoading = false,
    this.loadingPulseOrigin = ByBorderOrigin.topLeft,
    this.loadingPulseDuration = const Duration(milliseconds: 3400),
    this.loadingPulseInterval = const Duration(milliseconds: 800),
    this.enableFocusPulse = false,
    this.enableTypingPulse = false,
    this.focusEffect = ByTextFieldMotionEffect.scalePop,
    this.repeatFocusEffect = true,
    this.motionDuration = ByTextFieldDefaults.defaultMotionDuration,
    this.enableAmbientGlow = false,
    this.enableHoverSheen = false,
    this.typingPulseDuration = ByTextFieldDefaults.defaultTypingPulseDuration,
    this.resultPulseDuration = ByTextFieldDefaults.defaultResultPulseDuration,
    this.focusPulseDuration,
    this.focusPulseColors,
    this.typingPulseColors,
    this.style,
    this.width,
    this.height,
    this.padding,
    this.borderRadius = const BorderRadius.all(Radius.circular(25.0)),
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onStateChanged,
  })  : type = ByTextFieldType.search,
        label = null,
        helperText = null,
        errorText = null,
        labelMode = ByTextFieldLabelMode.none,
        obscuringCharacter = '*',
        obscureText = false,
        validator = null,
        onAsyncValidate = null,
        validateOnPause = true,
        enableValidPulse = false,
        enableErrorPulse = false,
        focusPulseRepeatCount = 1,
        validPulseRepeatCount = 1,
        errorPulseRepeatCount = 1,
        validPulseColors = null,
        errorPulseColors = null,
        scalePopFactor = 0.028,
        shakeDistance = 6.5,
        tiltAngle = 0.024,
        nodDistance = 3.5,
        enableTintFlash = false,
        validPulseDuration = null,
        errorPulseDuration = null,
        errorEffect = ByTextFieldMotionEffect.shakeAndTilt,
        validEffect = ByTextFieldMotionEffect.scalePop,
        showErrorTooltip = false,
        errorTooltipOffset = const Offset(0, 8),
        showInlineError = false,
        keyboardType = TextInputType.text,
        textInputAction = TextInputAction.search,
        inputFormatters = null,
        minLines = 1,
        maxLines = 1,
        maxLength = null,
        autocorrect = false;

  @override
  State<ByTextField> createState() => _ByTextFieldState();
}

class _ByTextFieldState extends State<ByTextField>
    with TickerProviderStateMixin {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;

  late AnimationController _motionController;
  late AnimationController _glowController;
  late AnimationController _tintController;
  late AnimationController _clearController;
  final ByDynamicBorderController _borderPulseController =
      ByDynamicBorderController();
  final ValueNotifier<Offset?> _hoverLocalPos = ValueNotifier<Offset?>(null);

  Color _tintFlashColor = Colors.transparent;
  String? _clearingSnapshot;

  Timer? _debounceTimer;
  int _validationEpoch = 0;
  int _pulseGeneration = 0;

  bool _isHovered = false;
  bool _hasFocusedOnce = false;
  bool _allowFocusPulseOnCurrentFocus = false;
  bool _isObscured = false;
  bool _isTyping = false;
  bool _isValidating = false;
  bool _hasValidResult = false;
  String? _validationError;

  ByTextFieldMotionEffect _activeMotionEffect = ByTextFieldMotionEffect.none;
  ByTextFieldState _lastReportedState = ByTextFieldState.idle;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  String? get _effectiveErrorText => widget.errorText ?? _validationError;

  bool get _isPasswordType => widget.type == ByTextFieldType.password;

  bool get _effectiveEnableClear =>
      widget.enableClearButton ?? (widget.type == ByTextFieldType.search);

  bool get _effectiveEnableTypingPulse =>
      widget.enableTypingPulse ?? (widget.type != ByTextFieldType.search);

  bool get _hasPauseAction =>
      widget.validator != null ||
      widget.onAsyncValidate != null ||
      widget.onSearch != null;

  @override
  void initState() {
    super.initState();
    _isObscured = _isPasswordType || widget.obscureText;

    if (widget.controller == null) {
      _internalController = TextEditingController(text: widget.initialValue);
    }
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }

    _motionController = AnimationController(
      vsync: this,
      duration: widget.motionDuration,
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _tintController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );

    _clearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _clearingSnapshot = null);
        }
      });

    _effectiveFocusNode.addListener(_handleFocusChange);

    if (widget.errorText != null) {
      _validationError = widget.errorText;
    }
  }

  @override
  void didUpdateWidget(covariant ByTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null) {
        _internalController?.dispose();
        _internalController = null;
      }
      if (widget.controller == null) {
        _internalController = TextEditingController(text: widget.initialValue);
      }
    }

    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)
          ?.removeListener(_handleFocusChange);
      if (oldWidget.focusNode == null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      }
      if (widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
      _effectiveFocusNode.addListener(_handleFocusChange);
    }

    if (widget.motionDuration != oldWidget.motionDuration) {
      _motionController.duration = widget.motionDuration;
    }

    if (widget.type != oldWidget.type ||
        widget.obscureText != oldWidget.obscureText) {
      _isObscured = _isPasswordType || widget.obscureText;
    }

    if (widget.errorText != oldWidget.errorText) {
      if (widget.errorText != null) {
        _hasValidResult = false;
        _triggerMotion(widget.errorEffect);
        _bumpPulse();
      }
    }

    if (widget.focusEffect != oldWidget.focusEffect) {
      _hasFocusedOnce = false;
    }

    if (widget.enableAmbientGlow != oldWidget.enableAmbientGlow) {
      _syncAmbientGlow(_computeState());
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _motionController.dispose();
    _glowController.dispose();
    _tintController.dispose();
    _clearController.dispose();
    _hoverLocalPos.dispose();
    _borderPulseController.dispose();
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  ByTextFieldState _computeState() {
    if (!widget.enabled) return ByTextFieldState.disabled;
    if (widget.isLoading || _isValidating) return ByTextFieldState.validating;
    if (_isTyping) return ByTextFieldState.typing;
    if (_effectiveErrorText != null) return ByTextFieldState.error;
    if (_hasValidResult) return ByTextFieldState.valid;
    if (_effectiveFocusNode.hasFocus) return ByTextFieldState.focused;
    return ByTextFieldState.idle;
  }

  void _syncAmbientGlow(ByTextFieldState state) {
    final shouldGlow = widget.enableAmbientGlow &&
        (state == ByTextFieldState.focused || state == ByTextFieldState.valid);
    if (shouldGlow) {
      if (!_glowController.isAnimating) {
        _glowController.repeat(reverse: true);
      }
    } else if (_glowController.isAnimating || _glowController.value != 0.0) {
      _glowController.stop();
      _glowController.value = 0.0;
    }
  }

  void _triggerTintFlash(Color color) {
    if (!widget.enableTintFlash) return;
    _tintFlashColor = color;
    _tintController.forward(from: 0.0);
  }

  void _notifyStateIfChanged() {
    final next = _computeState();
    _syncAmbientGlow(next);
    if (next != _lastReportedState) {
      _lastReportedState = next;
      widget.onStateChanged?.call(next);
    }
  }

  void _bumpPulse() {
    _pulseGeneration++;
  }

  void _triggerMotion(ByTextFieldMotionEffect effect) {
    if (effect == ByTextFieldMotionEffect.none) return;
    _activeMotionEffect = effect;
    _motionController.forward(from: 0.0);
  }

  void _handleFocusChange() {
    if (!mounted) return;
    if (_effectiveFocusNode.hasFocus) {
      _allowFocusPulseOnCurrentFocus = true;
      if (!_hasFocusedOnce || widget.repeatFocusEffect) {
        _hasFocusedOnce = true;
        _triggerMotion(widget.focusEffect);
      }
      _bumpPulse();
    } else {
      _allowFocusPulseOnCurrentFocus = false;
    }
    setState(() {
      _notifyStateIfChanged();
    });
  }

  void _handleTextChanged(String value) {
    widget.onChanged?.call(value);

    if (!widget.validateOnPause || !_hasPauseAction) {
      if (_validationError != null || _hasValidResult) {
        setState(() {
          _validationError = null;
          _hasValidResult = false;
          _notifyStateIfChanged();
        });
      }
      return;
    }

    _debounceTimer?.cancel();
    _validationEpoch++;

    final needsStateUpdate = !_isTyping ||
        _isValidating ||
        _hasValidResult ||
        _validationError != null;

    if (needsStateUpdate) {
      _allowFocusPulseOnCurrentFocus = false;
      setState(() {
        _isTyping = true;
        _isValidating = false;
        _hasValidResult = false;
        _validationError = null;
        _bumpPulse();
        _notifyStateIfChanged();
      });
    }

    _debounceTimer = Timer(widget.debounceDuration, () {
      if (mounted) {
        _runPauseAction(_effectiveController.text);
      }
    });
  }

  Future<void> _runSearch(String query) async {
    if (widget.onSearch == null) return;
    _allowFocusPulseOnCurrentFocus = false;
    final epoch = ++_validationEpoch;
    final res = widget.onSearch!(query);
    if (res is Future) {
      setState(() {
        _isTyping = false;
        _isValidating = true;
        _notifyStateIfChanged();
      });
      try {
        await res;
      } finally {
        if (mounted && epoch == _validationEpoch) {
          setState(() {
            _isValidating = false;
            _notifyStateIfChanged();
          });
        }
      }
    } else if (mounted && epoch == _validationEpoch) {
      setState(() {
        _isTyping = false;
        _isValidating = false;
        _notifyStateIfChanged();
      });
    }
  }

  Future<void> _runPauseAction(String value) async {
    if (widget.validator == null &&
        widget.onAsyncValidate == null &&
        widget.onSearch != null) {
      await _runSearch(value);
      return;
    }

    final epoch = ++_validationEpoch;

    String? syncError;
    if (widget.validator != null) {
      syncError = widget.validator!(value);
    }

    if (syncError != null) {
      if (!mounted || epoch != _validationEpoch) return;
      setState(() {
        _isTyping = false;
        _isValidating = false;
        _hasValidResult = false;
        _validationError = syncError;
        _bumpPulse();
        _notifyStateIfChanged();
      });
      _triggerMotion(widget.errorEffect);
      _triggerTintFlash(
        widget.style?.errorBorderColor ?? ByTextFieldDefaults.defaultErrorColor,
      );
      return;
    }

    if (widget.onAsyncValidate != null) {
      setState(() {
        _isTyping = false;
        _isValidating = true;
        _notifyStateIfChanged();
      });

      String? asyncError;
      try {
        asyncError = await widget.onAsyncValidate!(value);
      } catch (e) {
        asyncError = e.toString();
      }

      if (!mounted || epoch != _validationEpoch) return;

      if (asyncError != null) {
        setState(() {
          _isValidating = false;
          _hasValidResult = false;
          _validationError = asyncError;
          _bumpPulse();
          _notifyStateIfChanged();
        });
        _triggerMotion(widget.errorEffect);
        _triggerTintFlash(
          widget.style?.errorBorderColor ??
              ByTextFieldDefaults.defaultErrorColor,
        );
        return;
      }
    }

    if (!mounted || epoch != _validationEpoch) return;
    setState(() {
      _isTyping = false;
      _isValidating = false;
      _validationError = null;
      _hasValidResult = true;
      _bumpPulse();
      _notifyStateIfChanged();
    });
    _triggerMotion(widget.validEffect);
    _triggerTintFlash(
      widget.style?.validBorderColor ?? ByTextFieldDefaults.defaultValidColor,
    );
  }

  void _handleClear() {
    final currentText = _effectiveController.text;
    if (currentText.isEmpty) return;

    _debounceTimer?.cancel();
    _validationEpoch++;

    final snapshot = _isObscured
        ? List.filled(currentText.length, widget.obscuringCharacter).join()
        : currentText;

    _effectiveController.clear();
    _effectiveFocusNode.requestFocus();

    setState(() {
      _isTyping = false;
      _isValidating = false;
      _hasValidResult = false;
      _validationError = null;
      if (widget.clearEffect != ByTextFieldClearEffect.none) {
        _clearingSnapshot = snapshot;
      }
      _notifyStateIfChanged();
    });

    if (widget.clearEffect != ByTextFieldClearEffect.none) {
      _clearController.forward(from: 0.0);
    }

    widget.onChanged?.call('');
    if (widget.onSearch != null) {
      _runSearch('');
    }
  }

  void _handleSubmitted(String value) {
    widget.onSubmitted?.call(value);
    if (_hasPauseAction && (_isTyping || widget.onSearch != null)) {
      _debounceTimer?.cancel();
      _runPauseAction(value);
    }
  }

  TextInputType _resolveKeyboardType() {
    if (widget.keyboardType != null) return widget.keyboardType!;
    return switch (widget.type) {
      ByTextFieldType.number => TextInputType.number,
      ByTextFieldType.decimal =>
        const TextInputType.numberWithOptions(decimal: true, signed: true),
      ByTextFieldType.email => TextInputType.emailAddress,
      ByTextFieldType.phone => TextInputType.phone,
      ByTextFieldType.url => TextInputType.url,
      ByTextFieldType.multiline => TextInputType.multiline,
      _ => TextInputType.text,
    };
  }

  TextInputAction? _resolveTextInputAction() {
    if (widget.textInputAction != null) return widget.textInputAction;
    return switch (widget.type) {
      ByTextFieldType.search => TextInputAction.search,
      ByTextFieldType.multiline => TextInputAction.newline,
      _ => null,
    };
  }

  List<TextInputFormatter>? _resolveInputFormatters() {
    if (widget.inputFormatters != null) return widget.inputFormatters;
    return switch (widget.type) {
      ByTextFieldType.number => [FilteringTextInputFormatter.digitsOnly],
      ByTextFieldType.decimal => [
          FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
        ],
      ByTextFieldType.phone => [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s()]')),
        ],
      _ => null,
    };
  }

  ByDynamicBorder _makePulseBorder({
    required List<Color> colors,
    required Duration duration,
    required int? repeatCount,
    ByBorderOrigin origin = ByBorderOrigin.topCenter,
    Duration? periodicInterval,
  }) {
    final primaryColor = colors.isNotEmpty
        ? colors.first
        : ByTextFieldDefaults.defaultFocusColor;
    return ByDynamicBorder(
      enabled: true,
      colors: colors,
      shadowColor: primaryColor.withValues(alpha: 0.45),
      shadowBlur: 2.0,
      shadowWidth: 1.0,
      width: ByTextFieldDefaults.defaultPulseWidth,
      origin: origin,
      duration: duration,
      periodicInterval: periodicInterval,
      repeatCount: repeatCount,
      autoStart: true,
      controller: _borderPulseController,
    );
  }

  ByDynamicBorder _buildDynamicBorderConfig(
    ByTextFieldState state,
    ByTextFieldStyle resolvedStyle,
  ) {
    return switch (state) {
      ByTextFieldState.focused
          when widget.enableFocusPulse && _allowFocusPulseOnCurrentFocus =>
        _makePulseBorder(
          colors: widget.focusPulseColors ?? resolvedStyle.focusPulseColors!,
          duration: widget.focusPulseDuration ?? widget.resultPulseDuration,
          repeatCount: widget.focusPulseRepeatCount,
        ),
      ByTextFieldState.validating => _makePulseBorder(
          colors: widget.typingPulseColors ?? resolvedStyle.typingPulseColors!,
          origin: widget.loadingPulseOrigin,
          duration: widget.loadingPulseDuration,
          periodicInterval: widget.loadingPulseInterval,
          repeatCount: null,
        ),
      ByTextFieldState.typing when _effectiveEnableTypingPulse =>
        _makePulseBorder(
          colors: widget.typingPulseColors ?? resolvedStyle.typingPulseColors!,
          duration: widget.typingPulseDuration,
          repeatCount: null,
        ),
      ByTextFieldState.valid when widget.enableValidPulse => _makePulseBorder(
          colors: widget.validPulseColors ?? resolvedStyle.validPulseColors!,
          duration: widget.validPulseDuration ?? widget.resultPulseDuration,
          repeatCount: widget.validPulseRepeatCount,
        ),
      ByTextFieldState.error when widget.enableErrorPulse => _makePulseBorder(
          colors: widget.errorPulseColors ?? resolvedStyle.errorPulseColors!,
          duration: widget.errorPulseDuration ?? widget.resultPulseDuration,
          repeatCount: widget.errorPulseRepeatCount,
        ),
      _ => ByDynamicBorder(
          enabled: false,
          colors: resolvedStyle.typingPulseColors!,
          controller: _borderPulseController,
        ),
    };
  }

  Color _resolveBorderColor(
    ByTextFieldState state,
    ByTextFieldStyle resolvedStyle,
  ) {
    return switch (state) {
      ByTextFieldState.error => resolvedStyle.errorBorderColor!,
      ByTextFieldState.valid => resolvedStyle.validBorderColor!,
      ByTextFieldState.focused => resolvedStyle.focusedBorderColor!,
      ByTextFieldState.typing ||
      ByTextFieldState.validating =>
        resolvedStyle.typingBorderColor ?? resolvedStyle.focusedBorderColor!,
      ByTextFieldState.disabled =>
        resolvedStyle.borderColor!.withValues(alpha: 0.5),
      ByTextFieldState.idle => _isHovered
          ? resolvedStyle.hoverBorderColor!
          : resolvedStyle.borderColor!,
    };
  }

  double _resolveBorderWidth(
    ByTextFieldState state,
    ByTextFieldStyle resolvedStyle,
  ) {
    return switch (state) {
      ByTextFieldState.focused ||
      ByTextFieldState.typing ||
      ByTextFieldState.validating ||
      ByTextFieldState.valid ||
      ByTextFieldState.error =>
        resolvedStyle.focusedBorderWidth!,
      _ => resolvedStyle.borderWidth!,
    };
  }

  Widget? _buildSuffixSlot(
    ByTextFieldState state,
    ByTextFieldStyle resolvedStyle,
  ) {
    final iconSize = ByTextFieldDefaults.iconSizeFor(widget.size);
    final errorMsg = _effectiveErrorText;
    final showErrorIcon = state == ByTextFieldState.error &&
        errorMsg != null &&
        widget.showErrorTooltip;

    final List<Widget> items = [];

    if (showErrorIcon) {
      items.add(
        ByTooltip(
          anchor: ByTooltipAnchor.target,
          offset: widget.errorTooltipOffset,
          backgroundColor: resolvedStyle.tooltipBackgroundColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: resolvedStyle.tooltipBorderColor!,
            width: 1.0,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          builder: (context) => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: Text(
              errorMsg,
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w500,
                color: resolvedStyle.tooltipTextColor,
              ),
            ),
          ),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: Icon(
                Icons.info_outline_rounded,
                size: iconSize,
                color: resolvedStyle.errorBorderColor,
              ),
            ),
          ),
        ),
      );
    }

    if (_effectiveEnableClear) {
      items.add(
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _effectiveController,
          builder: (context, val, _) {
            final visible = val.text.isNotEmpty && widget.enabled;
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: anim,
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: visible
                  ? GestureDetector(
                      key: const ValueKey('by_tf_clear_btn'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _handleClear,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                          child: Icon(
                            Icons.close_rounded,
                            size: iconSize,
                            color: resolvedStyle.hintColor,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('by_tf_clear_empty')),
            );
          },
        ),
      );
    }

    if (_isPasswordType) {
      items.add(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled
              ? () {
                  setState(() {
                    _isObscured = !_isObscured;
                  });
                }
              : null,
          child: MouseRegion(
            cursor: widget.enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: Icon(
                _isObscured
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                size: iconSize,
                color: resolvedStyle.hintColor,
              ),
            ),
          ),
        ),
      );
    }

    if (widget.suffix != null) {
      items.add(widget.suffix!);
    }

    if (items.isEmpty) return null;

    return Padding(
      padding: const EdgeInsets.only(left: 6.0),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 6.0),
              items[i],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildClearSnapshotOverlay(TextStyle? textStyle) {
    final snapshot = _clearingSnapshot;
    if (snapshot == null || snapshot.isEmpty) {
      return const SizedBox.shrink();
    }

    final chars = snapshot.split('');
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _clearController,
        builder: (context, _) {
          final t = _clearController.value;
          if (t >= 1.0) return const SizedBox.shrink();

          if (widget.clearEffect == ByTextFieldClearEffect.fade) {
            final opacity = (1.0 - Curves.easeOut.transform(t)).clamp(0.0, 1.0);
            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(0, -8.0 * t),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    snapshot,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: textStyle,
                  ),
                ),
              ),
            );
          }

          return Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(chars.length, (i) {
                final delay = (i * 0.035).clamp(0.0, 0.35);
                final localT = ((t - delay) / (1.0 - delay)).clamp(0.0, 1.0);
                final opacity =
                    (1.0 - Curves.easeIn.transform(localT)).clamp(0.0, 1.0);

                if (widget.clearEffect == ByTextFieldClearEffect.tiltDrop) {
                  final dropY = (localT * localT) * 32.0;
                  final tilt = localT * (0.22 + (i % 3) * 0.06);
                  return Opacity(
                    opacity: opacity,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..translateByDouble(0.0, dropY, 0.0, 1.0)
                        ..rotateZ(tilt),
                      child: Text(chars[i], style: textStyle),
                    ),
                  );
                }

                // Scatter: deterministic outward explosion per character
                final seed = (i * 37 + chars[i].codeUnitAt(0)) % 360;
                final rad = seed * math.pi / 180.0;
                final dist = Curves.easeOutCubic.transform(localT) *
                    (18.0 + (i % 4) * 7.0);
                final dx = math.cos(rad) * dist;
                final dy = math.sin(rad) * dist;
                final rot = localT * ((i.isEven ? 1 : -1) * 0.9);
                final scale = (1.0 - 0.55 * localT).clamp(0.3, 1.0);

                return Opacity(
                  opacity: opacity,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..translateByDouble(dx, dy, 0.0, 1.0)
                      ..rotateZ(rot)
                      ..scaleByDouble(scale, scale, 1.0, 1.0),
                    child: Text(chars[i], style: textStyle),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _applyMotionTransform(Widget child) {
    return AnimatedBuilder(
      animation: _motionController,
      builder: (context, inner) {
        final t = _motionController.value;
        final Matrix4 matrix = Matrix4.identity();

        if (t > 0.0 &&
            t < 1.0 &&
            _activeMotionEffect != ByTextFieldMotionEffect.none) {
          switch (_activeMotionEffect) {
            case ByTextFieldMotionEffect.scalePop:
              final eased = Curves.easeInOutSine.transform(t);
              final scale =
                  1.0 + widget.scalePopFactor * math.sin(eased * math.pi);
              matrix.scaleByDouble(scale, scale, 1.0, 1.0);
              break;
            case ByTextFieldMotionEffect.shake:
              final decay = (1.0 - t) * (1.0 - t);
              final dx =
                  math.sin(t * math.pi * 6) * decay * widget.shakeDistance;
              matrix.translateByDouble(dx, 0.0, 0.0, 1.0);
              break;
            case ByTextFieldMotionEffect.shakeAndTilt:
              final decay = (1.0 - t) * (1.0 - t);
              final wave = math.sin(t * math.pi * 6) * decay;
              matrix
                ..translateByDouble(wave * widget.shakeDistance, 0.0, 0.0, 1.0)
                ..rotateZ(wave * widget.tiltAngle);
              break;
            case ByTextFieldMotionEffect.nod:
              final eased = Curves.easeInOutSine.transform(t);
              final dy = math.sin(eased * math.pi) * widget.nodDistance;
              matrix.translateByDouble(0.0, dy, 0.0, 1.0);
              break;
            case ByTextFieldMotionEffect.squashPop:
              final eased = Curves.easeInOutSine.transform(t);
              final wave = math.sin(eased * math.pi);
              final sx = 1.0 + widget.scalePopFactor * wave;
              final sy = 1.0 - (widget.scalePopFactor * 0.55) * wave;
              matrix.scaleByDouble(sx, sy, 1.0, 1.0);
              break;
            case ByTextFieldMotionEffect.none:
              break;
          }
        }

        return Transform(
          alignment: Alignment.center,
          transform: matrix,
          child: inner,
        );
      },
      child: RepaintBoundary(child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedStyle = ByTextFieldDefaults.resolveStyle(
      context,
      variant: widget.variant,
      size: widget.size,
      override: widget.style,
    );

    final state = _computeState();
    final radius = widget.borderRadius ?? resolvedStyle.borderRadius!;
    final borderColor = _resolveBorderColor(state, resolvedStyle);
    final borderWidth = _resolveBorderWidth(state, resolvedStyle);
    final bgColor = _isHovered && widget.enabled
        ? resolvedStyle.hoverBackgroundColor!
        : resolvedStyle.backgroundColor!;
    final minHeight =
        widget.height ?? ByTextFieldDefaults.heightFor(widget.size);
    final effectivePadding = widget.padding ?? resolvedStyle.padding!;

    final dynamicConfig = _buildDynamicBorderConfig(state, resolvedStyle);
    final suffixWidget = _buildSuffixSlot(state, resolvedStyle);
    final effectivePrefix = widget.prefix ??
        (widget.type == ByTextFieldType.search
            ? Icon(
                Icons.search_rounded,
                size: ByTextFieldDefaults.iconSizeFor(widget.size),
                color: resolvedStyle.hintColor,
              )
            : null);

    final effectiveTextStyle = resolvedStyle.textStyle?.copyWith(
      color: widget.enabled
          ? resolvedStyle.textColor
          : resolvedStyle.textColor!.withValues(alpha: 0.5),
    );

    final InputDecoration decoration =
        widget.labelMode == ByTextFieldLabelMode.floating &&
                widget.label != null
            ? InputDecoration(
                labelText: widget.label,
                labelStyle: resolvedStyle.labelStyle?.copyWith(
                  color: resolvedStyle.labelColor,
                ),
                hintText: widget.hintText,
                hintStyle: resolvedStyle.textStyle?.copyWith(
                  color: resolvedStyle.hintColor,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                counterText: '',
              )
            : InputDecoration.collapsed(
                hintText: widget.hintText,
                hintStyle: resolvedStyle.textStyle?.copyWith(
                  color: resolvedStyle.hintColor,
                ),
              );

    final int effectiveMinLines =
        widget.type == ByTextFieldType.multiline && widget.minLines < 3
            ? 3
            : widget.minLines;
    final int? effectiveMaxLines = _isPasswordType
        ? 1
        : (widget.type == ByTextFieldType.multiline && widget.maxLines == 1
            ? null
            : widget.maxLines);

    Widget inputRow = Padding(
      padding: effectivePadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (effectivePrefix != null) ...[
            effectivePrefix,
            const SizedBox(width: 8.0),
          ],
          Expanded(
            child: Stack(
              alignment: Alignment.centerLeft,
              clipBehavior: Clip.none,
              children: [
                TextField(
                  controller: _effectiveController,
                  focusNode: _effectiveFocusNode,
                  enabled: widget.enabled,
                  readOnly: widget.readOnly,
                  obscureText: _isObscured,
                  obscuringCharacter: widget.obscuringCharacter,
                  keyboardType: _resolveKeyboardType(),
                  textInputAction: _resolveTextInputAction(),
                  inputFormatters: _resolveInputFormatters(),
                  minLines: effectiveMinLines,
                  maxLines: effectiveMaxLines,
                  maxLength: widget.maxLength,
                  autocorrect: _isPasswordType ? false : widget.autocorrect,
                  autofocus: widget.autofocus,
                  cursorColor: resolvedStyle.cursorColor,
                  style: effectiveTextStyle,
                  decoration: decoration,
                  onChanged: _handleTextChanged,
                  onSubmitted: _handleSubmitted,
                  onTap: widget.onTap,
                ),
                if (_clearingSnapshot != null)
                  Positioned.fill(
                    child: _buildClearSnapshotOverlay(effectiveTextStyle),
                  ),
              ],
            ),
          ),
          if (suffixWidget != null) suffixWidget,
        ],
      ),
    );

    if ((resolvedStyle.blurSigma ?? 0) > 0) {
      inputRow = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: resolvedStyle.blurSigma!,
            sigmaY: resolvedStyle.blurSigma!,
          ),
          child: inputRow,
        ),
      );
    }

    Widget box = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        border: Border.all(
          color: borderColor,
          width: borderWidth,
        ),
      ),
      child: inputRow,
    );

    if (widget.enableAmbientGlow) {
      final glowColor = state == ByTextFieldState.valid
          ? resolvedStyle.validBorderColor!
          : resolvedStyle.focusedBorderColor!;
      box = AnimatedBuilder(
        animation: _glowController,
        builder: (context, child) {
          final t = Curves.easeInOutSine.transform(_glowController.value);
          final alpha = (state == ByTextFieldState.focused ||
                  state == ByTextFieldState.valid)
              ? (0.08 + 0.16 * t)
              : 0.0;
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: alpha > 0
                  ? [
                      BoxShadow(
                        color: glowColor.withValues(alpha: alpha),
                        blurRadius: 14.0 + 6.0 * t,
                        spreadRadius: 0.5,
                      ),
                    ]
                  : const [],
            ),
            child: child,
          );
        },
        child: box,
      );
    }

    box = Stack(
      clipBehavior: Clip.none,
      children: [
        box,
        if (widget.enableTintFlash)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _tintController,
                builder: (context, _) {
                  final t = _tintController.value;
                  if (t == 0.0 || t == 1.0) return const SizedBox.shrink();
                  final alpha = 0.16 * (1.0 - Curves.easeOut.transform(t));
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: _tintFlashColor.withValues(alpha: alpha),
                      borderRadius: radius,
                    ),
                  );
                },
              ),
            ),
          ),
        if (widget.enableHoverSheen)
          Positioned.fill(
            child: IgnorePointer(
              child: ValueListenableBuilder<Offset?>(
                valueListenable: _hoverLocalPos,
                builder: (context, pos, _) {
                  if (pos == null || !widget.enabled) {
                    return const SizedBox.shrink();
                  }
                  return RepaintBoundary(
                    child: CustomPaint(
                      painter: _ByHoverSheenPainter(
                        localPos: pos,
                        borderRadius: radius,
                        color: resolvedStyle.focusedBorderColor!,
                        strokeWidth: borderWidth,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        if (dynamicConfig.enabled)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: ByDynamicBorderLayer(
                  key: ValueKey('by_tf_pulse_${state.name}_$_pulseGeneration'),
                  config: dynamicConfig,
                  borderRadius: radius,
                ),
              ),
            ),
          ),
      ],
    );

    box = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onHover: widget.enableHoverSheen
          ? (event) => _hoverLocalPos.value = event.localPosition
          : null,
      onExit: (_) {
        _hoverLocalPos.value = null;
        setState(() => _isHovered = false);
      },
      child: _applyMotionTransform(box),
    );

    final showInlineErrorText =
        widget.showInlineError && _effectiveErrorText != null;
    final showHelper = !showInlineErrorText && widget.helperText != null;

    return SizedBox(
      width: widget.width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.labelMode == ByTextFieldLabelMode.outside &&
              widget.label != null) ...[
            Text(
              widget.label!,
              style: resolvedStyle.labelStyle?.copyWith(
                color: state == ByTextFieldState.error
                    ? resolvedStyle.errorBorderColor
                    : resolvedStyle.labelColor,
              ),
            ),
            const SizedBox(height: 6.0),
          ],
          box,
          if (showInlineErrorText) ...[
            const SizedBox(height: 5.0),
            Text(
              _effectiveErrorText!,
              style: TextStyle(
                fontSize: 12.0,
                color: resolvedStyle.errorBorderColor,
              ),
            ),
          ] else if (showHelper) ...[
            const SizedBox(height: 5.0),
            Text(
              widget.helperText!,
              style: TextStyle(
                fontSize: 12.0,
                color: resolvedStyle.hintColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ByHoverSheenPainter extends CustomPainter {
  final Offset localPos;
  final BorderRadius borderRadius;
  final Color color;
  final double strokeWidth;

  const _ByHoverSheenPainter({
    required this.localPos,
    required this.borderRadius,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(strokeWidth / 2);
    final shader = RadialGradient(
      center: Alignment(
        (localPos.dx / size.width) * 2 - 1,
        (localPos.dy / size.height) * 2 - 1,
      ),
      radius: 0.65,
      colors: [
        color.withValues(alpha: 0.65),
        color.withValues(alpha: 0.0),
      ],
    ).createShader(rect);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = shader;

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _ByHoverSheenPainter oldDelegate) {
    return oldDelegate.localPos != localPos ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.borderRadius != borderRadius;
  }
}
