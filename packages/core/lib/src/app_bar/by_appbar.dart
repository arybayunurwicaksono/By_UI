import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../card/by_card_controller.dart';
import '../dynamic_border/by_dynamic_border.dart';
import '../dynamic_border/by_dynamic_border_controller.dart';
import '../dynamic_border/by_dynamic_border_layer.dart';
import 'by_scroll_scope.dart';

/// Reusable top navigation AppBar component for the ByUI library.
///
/// Features dynamic floating transitions, frosted glass blur, full customization
/// for static and floating states, and optional dynamic motion sensor tilt tracking.
///
/// By default, the content inside the app bar is completely open to modification
/// via [child] (defaults to an empty widget).
///
/// **Important Usage Note**:
/// To allow the [Scaffold.body] content to remain visible behind the floating app bar
/// (through the transparent/frosted-glass surface and around floating margins) without
/// getting clipped by the Scaffold layout, always configure your [Scaffold]:
/// ```dart
/// Scaffold(
///   extendBodyBehindAppBar: true,
///   appBar: ByAppBar(
///     child: MyCustomHeader(),
///   ),
///   body: ListView(
///     padding: EdgeInsets.fromLTRB(
///       12,
///       ByAppBar.getContentTopPadding(context),
///       12,
///       20,
///     ),
///     children: [...],
///   ),
/// )
/// ```
class ByAppBar extends StatefulWidget implements PreferredSizeWidget {
  /// Default blue & cyan gradient for dynamic sensor and gradient borders.
  static const Gradient defaultSensorGradient = LinearGradient(
    colors: [
      Color(0xFF2563EB), // Royal Blue
      Color(0xFF06B6D4), // Cyan
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// The primary custom content widget nested inside the app bar toolbar area.
  /// Defaults to null (empty widget [SizedBox.shrink]).
  final Widget? child;

  /// Optional widget displayed at the bottom of the toolbar (such as a TabBar).
  final PreferredSizeWidget? bottom;

  /// Height of the toolbar content area (defaults to [kToolbarHeight] = 56.0).
  final double toolbarHeight;

  /// Controls whether the dynamic floating transition is enabled upon scrolling.
  final bool isFloatingEnabled;

  /// Controls whether the app bar automatically slides up to hide when scrolling down,
  /// and slides down smoothly from the top when scrolling up.
  ///
  /// Defaults to `false`.
  final bool autoHideOnScroll;

  /// Synonym for [autoHideOnScroll] providing developer convenience.
  bool get hideOnScroll => autoHideOnScroll;

  /// Duration of the slide transition animation when auto-hiding or revealing.
  /// Defaults to `Duration(milliseconds: 250)`.
  final Duration autoHideDuration;

  /// Curve of the slide transition animation when auto-hiding or revealing.
  /// Defaults to [Curves.easeInOutCubic].
  final Curve autoHideCurve;

  /// Scroll delta distance (in px) required to trigger auto-hiding or revealing.
  /// Defaults to `10.0`.
  final double autoHideScrollDelta;

  /// Scroll distance (in px) required to trigger the floating transition.
  final double scrollThreshold;

  /// Optional explicit [ScrollController]. If omitted, [ByAppBar] automatically
  /// detects scroll events via ancestor [ByScrollScope].
  final ScrollController? scrollController;

  /// Duration of the transition animation between static and floating states.
  final Duration animationDuration;

  /// Curve of the transition animation.
  final Curve animationCurve;

  /// Margins applied when in static state (defaults to [EdgeInsets.zero]).
  final EdgeInsets? margin;

  /// Margins applied when in floating state (defaults to `EdgeInsets.fromLTRB(14, 8, 14, 0)`).
  final EdgeInsets? floatingMargin;

  /// Corner radius when at the top of the viewport (defaults to [BorderRadius.zero]).
  final BorderRadius? borderRadius;

  /// Corner radius when in floating state (defaults to `BorderRadius.circular(16)`).
  final BorderRadius? floatingBorderRadius;

  /// Frosted glass Gaussian blur strength applied when floating.
  final double floatingBlurSigma;

  /// Custom opacity applied to the floating background (defaults to 0.82 in dark mode, 0.88 in light mode).
  /// If [floatingBackgroundColor] is omitted, this opacity is automatically applied to [backgroundColor].
  final double? floatingOpacity;

  /// Custom background color when at the top of the viewport.
  final Color? backgroundColor;

  /// Custom background color when floating (e.g. semi-transparent fill).
  final Color? floatingBackgroundColor;

  /// Optional gradient background applied when at the top of the viewport.
  final Gradient? backgroundGradient;

  /// Optional gradient background applied when floating.
  final Gradient? floatingBackgroundGradient;

  /// Optional complete border applied when at the top of the viewport.
  final BoxBorder? border;

  /// Optional complete border applied when in floating state.
  final BoxBorder? floatingBorder;

  /// Custom border outline color when at the top of the viewport.
  final Color? borderColor;

  /// Custom border outline color when in floating state.
  final Color? floatingBorderColor;

  /// Stroke width for the border when at the top of the viewport.
  final double borderWidth;

  /// Stroke width for the border when in floating state.
  final double floatingBorderWidth;

  /// Optional gradient for border stroke (defaults to [defaultSensorGradient] when sensors active).
  final Gradient? borderGradient;

  /// Elevation shadow depth when at the top of the viewport.
  final double elevation;

  /// Elevation shadow depth when in floating state.
  final double floatingElevation;

  /// Custom box shadows applied when at the top of the viewport.
  final List<BoxShadow>? shadows;

  /// Custom box shadows applied when in floating state.
  final List<BoxShadow>? floatingShadows;

  /// Directional gradient specification for ambient glow / shadow in sensor modes.
  final Gradient? shadowGradient;

  /// Blur radius for the directional gradient shadow.
  final double shadowBlur;

  /// Maximum directional shadow translation distance when tilted.
  final double maxShadowOffset;

  /// Whether to render the dynamic directional spatial glow / inner shadow.
  /// Defaults to `false`.
  final bool enableInnerShadow;

  /// Synonym for [enableInnerShadow] providing API symmetry with [ByCard.enableInnerGlow].
  bool get enableInnerGlow => enableInnerShadow;

  /// Custom opacity multiplier for the inner shadow / spatial glow (0.0 to 1.0).
  /// Defaults to `null` (uses standard dynamic physics opacity).
  final double? innerShadowOpacity;

  /// Synonym for [innerShadowOpacity] providing API symmetry with [ByCard.innerGlowOpacity].
  double? get innerGlowOpacity => innerShadowOpacity;

  /// Enables physical accelerometer/gyroscope hardware tilt tracking on mobile devices.
  /// Defaults to `false`.
  final bool enableSensor;

  /// Enables mouse pointer hover parallax tilt on Desktop and Web platforms.
  /// Defaults to `true`.
  final bool enableHoverTilt;

  /// Optional manual tilt coordinate (-1.0 to 1.0) overriding sensor tracking.
  final Offset? manualTilt;

  /// Optional callback invoked when the spatial tilt coordinate updates.
  final ValueChanged<Offset>? onTiltChanged;

  /// Clipping behavior for child content.
  final Clip clipBehavior;

  /// Optional traveling pulse dynamic border configuration.
  final ByDynamicBorder? dynamicBorder;

  /// Whether the app bar is currently in an active loading state.
  ///
  /// - When static (`!isFloating`): displays a sliding glow pulse bar along the
  ///   bottom edge without altering [preferredSize].
  /// - When floating (`isFloating`): runs a continuous [ByDynamicBorderLayer]
  ///   perimeter pulse starting from [loadingPulseOrigin].
  final bool isLoading;

  /// Custom gradient/solid colors for the [isLoading] pulse bar and floating beam.
  ///
  /// Defaults to `[Color(0xFF06B6D4), Color(0xFF38BDF8)]`.
  final List<Color>? loadingPulseColors;

  /// Duration of one [isLoading] pulse sweep/circuit. Defaults to `2000ms`.
  final Duration loadingPulseDuration;

  /// Starting perimeter origin for the floating [isLoading] pulse.
  /// Defaults to [ByBorderOrigin.topLeft].
  final ByBorderOrigin loadingPulseOrigin;

  /// Height of the bottom sliding pulse bar when static. Defaults to `3.5`.
  final double loadingBarHeight;

  const ByAppBar({
    super.key,
    this.child,
    this.bottom,
    this.toolbarHeight = kToolbarHeight,
    this.isFloatingEnabled = true,
    this.autoHideOnScroll = false,
    this.autoHideDuration = const Duration(milliseconds: 250),
    this.autoHideCurve = Curves.easeInOutCubic,
    this.autoHideScrollDelta = 10.0,
    this.scrollThreshold = 12.0,
    this.scrollController,
    this.animationDuration = const Duration(milliseconds: 250),
    this.animationCurve = Curves.easeOutCubic,
    this.margin,
    this.floatingMargin = const EdgeInsets.fromLTRB(14.0, 8.0, 14.0, 0.0),
    this.borderRadius,
    this.floatingBorderRadius = const BorderRadius.all(Radius.circular(16.0)),
    this.floatingBlurSigma = 16.0,
    this.floatingOpacity,
    this.backgroundColor,
    this.floatingBackgroundColor,
    this.backgroundGradient,
    this.floatingBackgroundGradient,
    this.border,
    this.floatingBorder,
    this.borderColor,
    this.floatingBorderColor,
    this.borderWidth = 0.0,
    this.floatingBorderWidth = 0.0,
    this.borderGradient,
    this.elevation = 0.0,
    this.floatingElevation = 4.0,
    this.shadows,
    this.floatingShadows,
    this.shadowGradient,
    this.shadowBlur = 16.0,
    this.maxShadowOffset = 8.0,
    this.enableInnerShadow = false,
    this.innerShadowOpacity,
    this.enableSensor = false,
    this.enableHoverTilt = true,
    this.manualTilt,
    this.onTiltChanged,
    this.clipBehavior = Clip.antiAlias,
    this.dynamicBorder,
    this.isLoading = false,
    this.loadingPulseColors,
    this.loadingPulseDuration = const Duration(milliseconds: 2000),
    this.loadingPulseOrigin = ByBorderOrigin.topLeft,
    this.loadingBarHeight = 3.5,
  });

  /// Helper providing the recommended top content padding for scrollables
  /// when [extendBodyBehindAppBar] is active on [Scaffold].
  static double getContentTopPadding(
    BuildContext context, {
    double toolbarHeight = kToolbarHeight,
    double extra = 14.0,
  }) {
    final topSafeArea = MediaQuery.of(context).padding.top;
    return topSafeArea + toolbarHeight + extra;
  }

  @override
  Size get preferredSize => Size.fromHeight(
        toolbarHeight + (bottom?.preferredSize.height ?? 0.0),
      );

  @override
  State<ByAppBar> createState() => _ByAppBarState();
}

class _ByAppBarState extends State<ByAppBar> with TickerProviderStateMixin {
  bool _isScrolledLocal = false;
  ValueNotifier<bool>? _scopeNotifier;
  ValueNotifier<bool>? _scopeVisibilityNotifier;
  late AnimationController _visibilityController;
  late Animation<Offset> _slideAnimation;
  bool _isBarVisible = true;
  double _lastControllerOffset = 0.0;
  double _controllerAccumulatedDelta = 0.0;
  late ByTiltController _tiltController;
  late AnimationController _sensorBorderController;
  late AnimationController _loadingBarController;
  Timer? _sensorResumeTimer;
  ByDynamicBorderController? _internalPulseController;
  ByDynamicBorderController? _loadingPulseController;

  bool get _isMobilePlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  void initState() {
    super.initState();
    widget.scrollController?.addListener(_onControllerScroll);
    _initTiltController();
    _initSensorBorderController();
    _initVisibilityController();
    _loadingBarController = AnimationController(
      vsync: this,
      duration: widget.loadingPulseDuration,
    );
    if (widget.isLoading) {
      _loadingBarController.repeat();
    }
  }

  void _initVisibilityController() {
    _visibilityController = AnimationController(
      vsync: this,
      duration: widget.autoHideDuration,
      value: 1.0,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _visibilityController,
        curve: widget.autoHideCurve,
      ),
    );
  }

  void _updateBarVisibility(bool visible) {
    if (_isBarVisible == visible) return;
    _isBarVisible = visible;
    if (!widget.autoHideOnScroll) {
      if (_visibilityController.value != 1.0) {
        _visibilityController.value = 1.0;
      }
      return;
    }
    if (visible) {
      _visibilityController.forward();
    } else {
      _visibilityController.reverse();
    }
  }

  void _initSensorBorderController() {
    final bool hasPulse =
        widget.dynamicBorder != null && widget.dynamicBorder!.enabled;
    final bool startHeld = hasPulse && widget.dynamicBorder!.autoStart;

    _sensorBorderController = AnimationController(
      vsync: this,
      duration: widget.dynamicBorder?.sensorEntranceDuration ??
          const Duration(milliseconds: 400),
      value: startHeld ? 0.0 : 1.0,
    );
  }

  void _handlePulseStart() {
    _sensorResumeTimer?.cancel();
    if (_sensorBorderController.value > 0.0) {
      _sensorBorderController.value = 0.0;
    }
  }

  void _handlePulseComplete() {
    _sensorResumeTimer?.cancel();
    final Duration delay = widget.dynamicBorder?.sensorResumeDelay ??
        const Duration(milliseconds: 300);
    _sensorResumeTimer = Timer(delay, () {
      if (mounted) {
        final Curve curve =
            widget.dynamicBorder?.sensorEntranceCurve ?? Curves.easeIn;
        _sensorBorderController.animateTo(1.0, curve: curve);
      }
    });
  }

  void _initTiltController() {
    final bool isMobile = _isMobilePlatform;
    final bool canEnableSensor = isMobile && widget.enableSensor;
    final Offset defaultRestingTilt =
        isMobile ? const Offset(0.0, 1.0) : Offset.zero;

    _tiltController = ByTiltController(
      enableSensor: canEnableSensor,
      initialTilt: widget.manualTilt ?? defaultRestingTilt,
      onTiltChanged: widget.onTiltChanged,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newScopeNotifier = ByScrollScope.maybeOf(context);
    if (_scopeNotifier != newScopeNotifier) {
      _scopeNotifier?.removeListener(_onScopeScroll);
      _scopeNotifier = newScopeNotifier;
      _scopeNotifier?.addListener(_onScopeScroll);
      if (_scopeNotifier != null) {
        _isScrolledLocal = _scopeNotifier!.value;
      }
    }

    final newScopeVisibility = ByScrollScope.maybeVisibilityOf(context);
    if (_scopeVisibilityNotifier != newScopeVisibility) {
      _scopeVisibilityNotifier?.removeListener(_onScopeVisibilityChanged);
      _scopeVisibilityNotifier = newScopeVisibility;
      _scopeVisibilityNotifier?.addListener(_onScopeVisibilityChanged);
      if (_scopeVisibilityNotifier != null) {
        _updateBarVisibility(_scopeVisibilityNotifier!.value);
      }
    }
  }

  void _onScopeVisibilityChanged() {
    if (_scopeVisibilityNotifier != null) {
      _updateBarVisibility(_scopeVisibilityNotifier!.value);
    }
  }

  @override
  void didUpdateWidget(covariant ByAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_onControllerScroll);
      widget.scrollController?.addListener(_onControllerScroll);
    }

    if (widget.onTiltChanged != oldWidget.onTiltChanged) {
      _tiltController.onTiltChanged = widget.onTiltChanged;
    }

    if (widget.manualTilt != null &&
        widget.manualTilt != oldWidget.manualTilt) {
      _tiltController.setManualTilt(widget.manualTilt!);
    }

    final bool sensorChanged = widget.enableSensor != oldWidget.enableSensor;
    final bool manualTiltCleared =
        oldWidget.manualTilt != null && widget.manualTilt == null;

    if (sensorChanged || manualTiltCleared) {
      _tiltController.dispose();
      _initTiltController();
    }

    if (widget.dynamicBorder?.sensorEntranceDuration !=
        oldWidget.dynamicBorder?.sensorEntranceDuration) {
      _sensorBorderController.duration =
          widget.dynamicBorder?.sensorEntranceDuration ??
              const Duration(milliseconds: 400);
    }

    if (widget.loadingPulseDuration != oldWidget.loadingPulseDuration) {
      _loadingBarController.duration = widget.loadingPulseDuration;
    }

    if (widget.isLoading != oldWidget.isLoading) {
      if (widget.isLoading) {
        _loadingBarController.repeat();
      } else {
        _loadingBarController.stop();
        _loadingBarController.value = 0.0;
      }
    }

    if (oldWidget.autoHideOnScroll != widget.autoHideOnScroll) {
      if (!widget.autoHideOnScroll) {
        _isBarVisible = true;
        _visibilityController.value = 1.0;
      } else if (_scopeVisibilityNotifier != null) {
        _updateBarVisibility(_scopeVisibilityNotifier!.value);
      }
    }

    if (oldWidget.autoHideDuration != widget.autoHideDuration) {
      _visibilityController.duration = widget.autoHideDuration;
    }

    if (oldWidget.autoHideCurve != widget.autoHideCurve) {
      _slideAnimation = Tween<Offset>(
        begin: const Offset(0.0, -1.2),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _visibilityController,
          curve: widget.autoHideCurve,
        ),
      );
    }
  }

  @override
  void dispose() {
    _sensorResumeTimer?.cancel();
    _sensorBorderController.dispose();
    widget.scrollController?.removeListener(_onControllerScroll);
    _scopeNotifier?.removeListener(_onScopeScroll);
    _scopeVisibilityNotifier?.removeListener(_onScopeVisibilityChanged);
    _visibilityController.dispose();
    _loadingBarController.dispose();
    _loadingPulseController?.dispose();
    _tiltController.dispose();
    super.dispose();
  }

  void _onControllerScroll() {
    final currentOffset = widget.scrollController?.offset ?? 0.0;
    final isScrolled = currentOffset > widget.scrollThreshold;
    if (_isScrolledLocal != isScrolled) {
      setState(() {
        _isScrolledLocal = isScrolled;
      });
    }

    if (widget.autoHideOnScroll) {
      final delta = currentOffset - _lastControllerOffset;
      if (currentOffset <= widget.scrollThreshold) {
        _controllerAccumulatedDelta = 0.0;
        _updateBarVisibility(true);
      } else if (delta > 0) {
        if (_controllerAccumulatedDelta < 0) _controllerAccumulatedDelta = 0;
        _controllerAccumulatedDelta += delta;
        if (_controllerAccumulatedDelta >= widget.autoHideScrollDelta) {
          _updateBarVisibility(false);
        }
      } else if (delta < 0) {
        if (_controllerAccumulatedDelta > 0) _controllerAccumulatedDelta = 0;
        _controllerAccumulatedDelta += delta;
        if (_controllerAccumulatedDelta <= -widget.autoHideScrollDelta) {
          _updateBarVisibility(true);
        }
      }
    }
    _lastControllerOffset = currentOffset;
  }

  void _onScopeScroll() {
    if (_scopeNotifier != null && _isScrolledLocal != _scopeNotifier!.value) {
      setState(() {
        _isScrolledLocal = _scopeNotifier!.value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(() {
      final scaffold = context.findAncestorWidgetOfExactType<Scaffold>();
      if (scaffold != null && !scaffold.extendBodyBehindAppBar) {
        debugPrint(
          'ByAppBar Note: To allow scaffold.body content to remain visible through '
          'transparent floating surfaces and around margins without being clipped, '
          'set extendBodyBehindAppBar: true on Scaffold and apply ByAppBar.getContentTopPadding(context) '
          'to your scrollable body.',
        );
      }
      return true;
    }());

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bool isFloating = widget.isFloatingEnabled && _isScrolledLocal;

    // Margin resolution
    final EdgeInsets effectiveMargin = isFloating
        ? (widget.floatingMargin ??
            const EdgeInsets.fromLTRB(14.0, 8.0, 14.0, 0.0))
        : (widget.margin ?? EdgeInsets.zero);

    // Corner radius resolution
    final BorderRadius effectiveBorderRadius = isFloating
        ? (widget.floatingBorderRadius ?? BorderRadius.circular(16.0))
        : (widget.borderRadius ?? BorderRadius.zero);

    // Blur resolution
    final double blurVal = isFloating ? widget.floatingBlurSigma : 0.0;

    // Color & Background resolution
    final Color defaultCardBg = theme.cardColor;
    final Color topBgColor = widget.backgroundColor ?? defaultCardBg;
    final double defaultOpacity = isDark ? 0.82 : 0.88;
    final double effectiveOpacity = widget.floatingOpacity ?? defaultOpacity;
    final Color defaultFloatBg =
        defaultCardBg.withValues(alpha: effectiveOpacity);
    final Color floatingBgColor = widget.floatingBackgroundColor ??
        (widget.backgroundColor != null
            ? widget.backgroundColor!.withValues(alpha: effectiveOpacity)
            : defaultFloatBg);
    final Color effectiveBgColor = isFloating ? floatingBgColor : topBgColor;

    final Gradient? effectiveGradient = isFloating
        ? (widget.floatingBackgroundGradient ?? widget.backgroundGradient)
        : widget.backgroundGradient;

    // Elevation & Shadows resolution
    final double effectiveElevation =
        isFloating ? widget.floatingElevation : widget.elevation;

    final List<BoxShadow>? explicitShadows =
        isFloating ? widget.floatingShadows : widget.shadows;

    final List<BoxShadow>? effectiveShadows = explicitShadows ??
        (isFloating && effectiveElevation > 0
            ? [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isDark ? 0.38 : 0.08,
                  ),
                  blurRadius: effectiveElevation * 3,
                  offset: Offset(0, effectiveElevation * 0.7),
                ),
              ]
            : null);

    // Border resolution
    final Color normalBorderColor = widget.borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.06));
    final Color floatBorderColor = widget.floatingBorderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.16)
            : Colors.black.withValues(alpha: 0.12));
    final double effectiveBorderWidth = isFloating
        ? (widget.floatingBorderWidth > 0
            ? widget.floatingBorderWidth
            : (widget.floatingBorderColor != null ||
                    widget.borderGradient != null ||
                    widget.enableSensor
                ? 1.0
                : 0.0))
        : (widget.borderWidth > 0
            ? widget.borderWidth
            : (widget.borderColor != null ||
                    widget.borderGradient != null ||
                    widget.enableSensor
                ? 1.0
                : 0.0));

    final BoxBorder? effectiveBorder = isFloating
        ? (widget.floatingBorder ??
            (widget.borderGradient != null ||
                    widget.enableSensor ||
                    effectiveBorderWidth <= 0
                ? null
                : Border.all(
                    color: floatBorderColor,
                    width: effectiveBorderWidth,
                  )))
        : (widget.border ??
            (widget.borderGradient != null ||
                    widget.enableSensor ||
                    effectiveBorderWidth <= 0
                ? null
                : Border.all(
                    color: normalBorderColor,
                    width: effectiveBorderWidth,
                  )));

    final bool hasSensorOrGradientBorder = widget.enableSensor ||
        widget.borderGradient != null ||
        (widget.enableInnerShadow && isFloating);

    // Inner Toolbar Content (Widget kosong jika null, user memiliki kontrol penuh)
    final Widget toolbarContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: widget.child ?? const SizedBox.shrink()),
        if (widget.bottom != null) widget.bottom!,
      ],
    );

    Widget innerBar = toolbarContent;

    // Dynamic Sensor Border & Directional Glow Painting
    if (hasSensorOrGradientBorder) {
      innerBar = ListenableBuilder(
        listenable: Listenable.merge([
          _tiltController.tiltNotifier,
          _sensorBorderController,
        ]),
        child: toolbarContent,
        builder: (context, child) {
          return CustomPaint(
            painter: _ByAppBarSensorPainter(
              tilt: _tiltController.tiltNotifier.value,
              sensorBorderOpacity: _sensorBorderController.value,
              borderRadius: effectiveBorderRadius,
              borderWidth: effectiveBorderWidth,
              borderGradient:
                  widget.borderGradient ?? ByAppBar.defaultSensorGradient,
              shadowGradient: widget.shadowGradient,
              shadowBlur: widget.shadowBlur,
              maxShadowOffset: widget.maxShadowOffset,
              isFloating: isFloating,
              enableSensor: widget.enableSensor,
              enableInnerShadow: widget.enableInnerShadow,
              innerShadowOpacity: widget.innerShadowOpacity,
            ),
            child: child,
          );
        },
      );

      if (widget.enableHoverTilt) {
        final contentToWrap = innerBar;
        innerBar = Builder(
          builder: (barCtx) {
            return MouseRegion(
              onEnter: (event) {
                final RenderBox? renderBox =
                    barCtx.findRenderObject() as RenderBox?;
                if (renderBox != null) {
                  _tiltController.updateHoverPosition(
                    event.localPosition,
                    renderBox.size,
                  );
                }
              },
              onHover: (event) {
                final RenderBox? renderBox =
                    barCtx.findRenderObject() as RenderBox?;
                if (renderBox != null) {
                  _tiltController.updateHoverPosition(
                    event.localPosition,
                    renderBox.size,
                  );
                }
              },
              onExit: (_) => _tiltController.smoothResetToNeutral(),
              child: contentToWrap,
            );
          },
        );
      }
    }

    final double topSafeArea = MediaQuery.paddingOf(context).top;

    final List<Color> effectiveLoadingColors =
        widget.loadingPulseColors != null &&
                widget.loadingPulseColors!.isNotEmpty
            ? widget.loadingPulseColors!
            : const [Color(0xFF06B6D4), Color(0xFF38BDF8)];

    final Widget barBody = Stack(
      children: [
        innerBar,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: widget.loadingBarHeight,
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: (widget.isLoading && !isFloating)
                  ? _ByAppBarLoadingPulseBar(
                      key: const ValueKey('by_appbar_loading_bar'),
                      controller: _loadingBarController,
                      colors: effectiveLoadingColors,
                      barHeight: widget.loadingBarHeight,
                    )
                  : const SizedBox.shrink(
                      key: ValueKey('by_appbar_loading_empty'),
                    ),
            ),
          ),
        ),
      ],
    );

    Widget barSurface = ClipRRect(
      borderRadius: effectiveBorderRadius,
      clipBehavior: widget.clipBehavior,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurVal, sigmaY: blurVal),
        child: AnimatedContainer(
          duration: widget.animationDuration,
          curve: widget.animationCurve,
          decoration: BoxDecoration(
            color: effectiveGradient == null ? effectiveBgColor : null,
            gradient: effectiveGradient,
            borderRadius: effectiveBorderRadius,
            border: effectiveBorder,
          ),
          child: barBody,
        ),
      ),
    );

    if (widget.isLoading && isFloating) {
      final primaryColor = effectiveLoadingColors.first;
      barSurface = ByDynamicBorderLayer(
        key: const ValueKey('by_appbar_loading_pulse'),
        config: ByDynamicBorder(
          enabled: true,
          colors: effectiveLoadingColors,
          shadowColor: primaryColor.withValues(alpha: 0.45),
          shadowBlur: 2.0,
          shadowWidth: 1.0,
          width: 2.2,
          origin: widget.loadingPulseOrigin,
          duration: widget.loadingPulseDuration,
          repeatCount: null,
          autoStart: true,
          controller: _loadingPulseController ??= ByDynamicBorderController(),
        ),
        borderRadius: effectiveBorderRadius,
        child: barSurface,
      );
    } else if (widget.dynamicBorder != null && widget.dynamicBorder!.enabled) {
      final effectiveDynamicBorder = widget.dynamicBorder!.controller != null
          ? widget.dynamicBorder!
          : widget.dynamicBorder!.copyWith(
              controller: _internalPulseController ??=
                  ByDynamicBorderController(),
            );

      barSurface = ByDynamicBorderLayer(
        config: effectiveDynamicBorder,
        borderRadius: effectiveBorderRadius,
        onPulseStart: _handlePulseStart,
        onPulseComplete: _handlePulseComplete,
        child: barSurface,
      );
    }

    final Widget barContent = AnimatedContainer(
      duration: widget.animationDuration,
      curve: widget.animationCurve,
      margin: effectiveMargin,
      decoration: BoxDecoration(
        borderRadius: effectiveBorderRadius,
        boxShadow: effectiveShadows,
      ),
      child: barSurface,
    );

    final Widget safeAreaContent = SafeArea(
      bottom: false,
      child: barContent,
    );

    final Widget result = topSafeArea <= 0
        ? safeAreaContent
        : Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topSafeArea,
                child: AnimatedOpacity(
                  duration: widget.animationDuration,
                  curve: widget.animationCurve,
                  opacity: isFloating ? 0.0 : 1.0,
                  child: DecoratedBox(
                    decoration: effectiveGradient != null
                        ? BoxDecoration(gradient: effectiveGradient)
                        : BoxDecoration(color: topBgColor),
                  ),
                ),
              ),
              safeAreaContent,
            ],
          );

    if (!widget.autoHideOnScroll && _visibilityController.value == 1.0) {
      return result;
    }

    return SlideTransition(
      position: _slideAnimation,
      child: AnimatedBuilder(
        animation: _visibilityController,
        builder: (context, child) {
          return IgnorePointer(
            ignoring: _visibilityController.value == 0.0,
            child: child,
          );
        },
        child: result,
      ),
    );
  }
}

/// Custom painter rendering dynamic directional gradient borders and spatial glow
/// for [ByAppBar] based on physical sensor tilt or cursor hover.
class _ByAppBarSensorPainter extends CustomPainter {
  final Offset tilt;
  final double sensorBorderOpacity;
  final BorderRadius borderRadius;
  final double borderWidth;
  final Gradient borderGradient;
  final Gradient? shadowGradient;
  final double shadowBlur;
  final double maxShadowOffset;
  final bool isFloating;
  final bool enableSensor;
  final bool enableInnerShadow;
  final double? innerShadowOpacity;

  _ByAppBarSensorPainter({
    required this.tilt,
    this.sensorBorderOpacity = 1.0,
    required this.borderRadius,
    required this.borderWidth,
    required this.borderGradient,
    this.shadowGradient,
    required this.shadowBlur,
    required this.maxShadowOffset,
    required this.isFloating,
    required this.enableSensor,
    this.enableInnerShadow = false,
    this.innerShadowOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect rect = Offset.zero & size;
    final RRect rrect = borderRadius.toRRect(rect);

    // 1. Resolve colors from borderGradient or fall back to defaults
    List<Color> resolvedColors = const [
      Color(0xFF2563EB), // Royal Blue
      Color(0xFF06B6D4), // Cyan
    ];

    final List<Color> nonTransparent =
        borderGradient.colors.where((c) => c.a > 0.05).toList();
    if (nonTransparent.isNotEmpty) {
      resolvedColors = nonTransparent;
    } else {
      resolvedColors = borderGradient.colors;
    }

    final Color colorA = resolvedColors.first;
    final Color colorB =
        resolvedColors.length > 1 ? resolvedColors.last : colorA;

    final double magnitude = tilt.distance.clamp(0.0, 1.0);

    // 2. Paint Directional Spatial Glow when floating with tilt
    if (enableInnerShadow && isFloating && shadowBlur > 0) {
      final double opacity =
          ((innerShadowOpacity ?? 1.0) * sensorBorderOpacity).clamp(0.0, 1.0);
      if (opacity > 0.005) {
        final Offset shadowOffset = magnitude < 0.08
            ? Offset.zero
            : Offset(tilt.dx * maxShadowOffset, tilt.dy * maxShadowOffset);
        final RRect shadowRRect = rrect.shift(shadowOffset);
        final Paint glowPaint = Paint()
          ..style = PaintingStyle.fill
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadowBlur);

        List<Color> shadowColors = resolvedColors;
        if (shadowGradient != null) {
          final List<Color> nonTransShadow =
              shadowGradient!.colors.where((c) => c.a > 0.05).toList();
          if (nonTransShadow.isNotEmpty) {
            shadowColors = nonTransShadow;
          } else {
            shadowColors = shadowGradient!.colors;
          }
        }
        final Color sColorA = shadowColors.first;
        final Color sColorB =
            shadowColors.length > 1 ? shadowColors.last : sColorA;

        if (magnitude < 0.08) {
          // Balanced even ambient glow across the entire bar when neutral
          final Alignment begin;
          final Alignment end;
          if (shadowGradient is LinearGradient) {
            begin = (shadowGradient as LinearGradient)
                .begin
                .resolve(TextDirection.ltr);
            end = (shadowGradient as LinearGradient)
                .end
                .resolve(TextDirection.ltr);
          } else if (borderGradient is LinearGradient) {
            begin = (borderGradient as LinearGradient)
                .begin
                .resolve(TextDirection.ltr);
            end = (borderGradient as LinearGradient)
                .end
                .resolve(TextDirection.ltr);
          } else {
            begin = Alignment.centerLeft;
            end = Alignment.centerRight;
          }

          final Gradient fallbackGlow = LinearGradient(
            begin: begin,
            end: end,
            colors: [
              sColorA.withValues(alpha: 0.25 * opacity),
              sColorB.withValues(alpha: 0.25 * opacity),
            ],
          );
          glowPaint.shader = fallbackGlow.createShader(shadowRRect.outerRect);
        } else {
          final double dirX = tilt.dx / magnitude;
          final double dirY = tilt.dy / magnitude;

          glowPaint.shader = LinearGradient(
            begin: Alignment(-dirX, -dirY),
            end: Alignment(dirX, dirY),
            colors: [
              Colors.transparent,
              sColorA.withValues(alpha: 0.25 * magnitude * opacity),
              sColorB.withValues(alpha: 0.40 * magnitude * opacity),
            ],
            stops: const [0.0, 0.50, 1.0],
          ).createShader(shadowRRect.outerRect);
        }

        canvas.drawRRect(shadowRRect, glowPaint);
      }
    }

    // 3. Paint Dynamic Gradient Border Stroke
    if (borderWidth > 0 && sensorBorderOpacity > 0.001) {
      final bool needsOpacityLayer = sensorBorderOpacity < 0.999;
      if (needsOpacityLayer) {
        canvas.saveLayer(
          rect.inflate(borderWidth),
          Paint()..color = Color.fromRGBO(0, 0, 0, sensorBorderOpacity),
        );
      }

      final RRect borderRRect = rrect.deflate(borderWidth / 2);
      final Paint borderPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth;

      // Determine baseline resting gradient alignment
      final AlignmentGeometry staticBegin = borderGradient is LinearGradient
          ? (borderGradient as LinearGradient).begin
          : Alignment.topLeft;
      final AlignmentGeometry staticEnd = borderGradient is LinearGradient
          ? (borderGradient as LinearGradient).end
          : Alignment.bottomRight;

      final Alignment resolvedStaticBegin =
          staticBegin.resolve(TextDirection.ltr);
      final Alignment resolvedStaticEnd = staticEnd.resolve(TextDirection.ltr);

      // Smoothly blend between static resting alignment and directional lighting vector
      final double dirX = magnitude > 0.001 ? tilt.dx / magnitude : 0.0;
      final double dirY = magnitude > 0.001 ? tilt.dy / magnitude : 0.0;

      final double blend = ((magnitude - 0.03) / 0.12).clamp(0.0, 1.0);
      final double s = blend * blend * (3.0 - 2.0 * blend);

      final Alignment effectiveBegin = Alignment.lerp(
            resolvedStaticBegin,
            Alignment(-dirX, -dirY),
            s,
          ) ??
          Alignment(-dirX, -dirY);
      final Alignment effectiveEnd = Alignment.lerp(
            resolvedStaticEnd,
            Alignment(dirX, dirY),
            s,
          ) ??
          Alignment(dirX, dirY);

      final double oppositeAlpha =
          (1.0 - ((magnitude - 0.03) / 0.35) * s).clamp(0.08, 1.0);
      final double midStop = (0.50 - 0.15 * magnitude * s).clamp(0.25, 0.50);
      final double highlightStop =
          (0.75 - 0.10 * magnitude * s).clamp(0.60, 0.85);

      final Color blendColorOpposite =
          Color.lerp(colorA, colorA.withValues(alpha: oppositeAlpha), s) ??
              colorA;
      final Color blendColorMid = Color.lerp(
            colorA,
            colorA.withValues(
                alpha: oppositeAlpha > 0.15 ? oppositeAlpha : 0.15),
            s,
          ) ??
          colorA;

      borderPaint.shader = LinearGradient(
        begin: effectiveBegin,
        end: effectiveEnd,
        colors: [
          blendColorOpposite,
          blendColorMid,
          colorA,
          colorB,
        ],
        stops: [
          0.0,
          0.33 * (1.0 - s) + midStop * s,
          0.66 * (1.0 - s) + highlightStop * s,
          1.0,
        ],
      ).createShader(borderRRect.outerRect);

      if (!isFloating && borderRadius == BorderRadius.zero) {
        // When static and flush against viewport edges, draw dynamic gradient
        // along the bottom border divider so it remains clean, elegant, and visible
        // above scrolling content rather than being clipped on 3 outer screen edges.
        final Path bottomLine = Path()
          ..moveTo(0, size.height - borderWidth / 2)
          ..lineTo(size.width, size.height - borderWidth / 2);
        canvas.drawPath(bottomLine, borderPaint);
      } else {
        canvas.drawRRect(borderRRect, borderPaint);
      }

      if (needsOpacityLayer) {
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ByAppBarSensorPainter oldDelegate) {
    return oldDelegate.tilt != tilt ||
        oldDelegate.sensorBorderOpacity != sensorBorderOpacity ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.borderGradient != borderGradient ||
        oldDelegate.shadowGradient != shadowGradient ||
        oldDelegate.shadowBlur != shadowBlur ||
        oldDelegate.maxShadowOffset != maxShadowOffset ||
        oldDelegate.isFloating != isFloating ||
        oldDelegate.enableSensor != enableSensor ||
        oldDelegate.enableInnerShadow != enableInnerShadow ||
        oldDelegate.innerShadowOpacity != innerShadowOpacity;
  }
}

class _ByAppBarLoadingPulseBar extends StatelessWidget {
  final AnimationController controller;
  final List<Color> colors;
  final double barHeight;

  const _ByAppBarLoadingPulseBar({
    super.key,
    required this.controller,
    required this.colors,
    required this.barHeight,
  });

  @override
  Widget build(BuildContext context) {
    final primary = colors.first;
    final gradientColors = colors.length == 1 ? [primary, primary] : colors;

    return RepaintBoundary(
      child: SizedBox(
        height: barHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final trackWidth = constraints.maxWidth;
            final segmentWidth = trackWidth * 0.62;

            return AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final t = Curves.easeInOutCubic.transform(controller.value);
                final left = -segmentWidth + (trackWidth + segmentWidth) * t;
                final pulseAlpha = 0.25 + 0.30 * (1 - (2 * t - 1).abs());

                return Stack(
                  children: [
                    Positioned(
                      left: left,
                      top: 0,
                      bottom: 0,
                      width: segmentWidth,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: gradientColors),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withValues(alpha: pulseAlpha),
                              blurRadius: 6.0,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
