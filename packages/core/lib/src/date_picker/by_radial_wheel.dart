import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'by_date_picker_defaults.dart';
import 'by_date_picker_enums.dart';
import 'by_date_picker_style.dart';

/// A virtualized radial curved wheel with vertical snap-to-item physics,
/// pointer scroll support, hold-to-focus callbacks, and toggleable depth blur.
class ByRadialWheel extends StatefulWidget {
  /// Ordered item labels rendered along the radial arc.
  final List<String> items;

  /// Currently selected item index (`0..items.length - 1`).
  final int selectedIndex;

  /// Whether the wheel wraps infinitely around the ends.
  final bool looping;

  /// Optional guard callback invoked before committing a new index.
  /// Return `false` to block the change (e.g. hard-clamp range mode).
  final bool Function(int nextIndex)? onWillChangeIndex;

  /// Callback invoked whenever the focused item index changes.
  final ValueChanged<int> onIndexChanged;

  /// Callback invoked when the user begins or releases holding/scrolling this wheel.
  final ValueChanged<bool>? onHoldChanged;

  /// Horizontal arc curvature direction: `right` (`)`), `straight` (`|`), or `left` (`(`).
  final ByDateWheelCurveDirection curveDirection;

  /// Whether this column is currently held/focused by the user.
  final bool isFocusedColumn;

  /// Whether this column should subtly dim because another column is being held.
  final bool isDimmed;

  /// Whether progressive Gaussian depth blur is enabled for off-center items.
  final bool enableDepthBlur;

  /// Maximum Gaussian blur sigma at edge items (`|d| >= 3`).
  final double maxBlurSigma;

  /// Minimum opacity for edge items (`|d| >= 3`).
  final double minEdgeOpacity;

  /// Radius of the radial arc in logical pixels.
  final double wheelCurveRadius;

  /// Whether to emit light haptic feedback on focus ticks.
  final bool enableHaptics;

  /// Optional custom pointer widget rendered at center-left when [showPointer] is true.
  final Widget? pointerIcon;

  /// Whether to render the center-left pointer icon inside this wheel.
  final bool showPointer;

  /// Resolved styling tokens.
  final ByDatePickerStyle style;

  const ByRadialWheel({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.looping,
    required this.onIndexChanged,
    required this.enableDepthBlur,
    required this.maxBlurSigma,
    required this.minEdgeOpacity,
    required this.wheelCurveRadius,
    required this.enableHaptics,
    required this.style,
    this.onWillChangeIndex,
    this.onHoldChanged,
    this.curveDirection = ByDateWheelCurveDirection.right,
    this.isFocusedColumn = false,
    this.isDimmed = false,
    this.pointerIcon,
    this.showPointer = false,
  });

  @override
  State<ByRadialWheel> createState() => _ByRadialWheelState();
}

class _ByRadialWheelState extends State<ByRadialWheel>
    with TickerProviderStateMixin {
  late AnimationController _snapController;
  late AnimationController _pointerBounceController;

  double _scrollOffset = 0.0;
  double _snapStart = 0.0;
  double _snapEnd = 0.0;
  int _lastCommittedIndex = 0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _scrollOffset = widget.selectedIndex.toDouble();
    _lastCommittedIndex = widget.selectedIndex;

    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..addListener(() {
        final t = Curves.easeOutCubic.transform(_snapController.value);
        setState(() {
          _scrollOffset = lerpDouble(_snapStart, _snapEnd, t)!;
        });
      });

    _pointerBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
  }

  @override
  void didUpdateWidget(covariant ByRadialWheel oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.items.length != oldWidget.items.length ||
        widget.selectedIndex != oldWidget.selectedIndex) {
      if (!_snapController.isAnimating && !_isDragging) {
        _lastCommittedIndex = widget.selectedIndex;
        _animateSnapTo(widget.selectedIndex.toDouble());
      }
    }
  }

  @override
  void dispose() {
    _snapController.dispose();
    _pointerBounceController.dispose();
    super.dispose();
  }

  int _normalizeIndex(int raw) {
    final len = widget.items.length;
    if (len == 0) return 0;
    if (widget.looping) {
      return ((raw % len) + len) % len;
    }
    return raw.clamp(0, len - 1);
  }

  void _animateSnapTo(double target) {
    _snapStart = _scrollOffset;
    _snapEnd = target;
    _snapController.forward(from: 0.0);
  }

  void _commitIndexIfChanged(int rawIndex) {
    final normalized = _normalizeIndex(rawIndex);
    if (normalized == _lastCommittedIndex) return;

    if (widget.onWillChangeIndex != null &&
        !widget.onWillChangeIndex!(normalized)) {
      if (widget.enableHaptics) {
        HapticFeedback.heavyImpact();
      }
      _animateSnapTo(_lastCommittedIndex.toDouble());
      return;
    }

    _lastCommittedIndex = normalized;
    widget.onIndexChanged(normalized);
    _pointerBounceController.forward(from: 0.0);
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
  }

  void _handleDragStart(DragStartDetails details) {
    _snapController.stop();
    _isDragging = true;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final len = widget.items.length;
    if (len == 0) return;

    double next = _scrollOffset -
        (details.delta.dy / ByDatePickerDefaults.defaultItemExtent);
    if (!widget.looping) {
      next = next.clamp(-0.35, (len - 1) + 0.35);
    }

    setState(() {
      _scrollOffset = next;
    });
    _commitIndexIfChanged(_scrollOffset.round());
  }

  void _handleDragEnd(DragEndDetails details) {
    _isDragging = false;
    final vy = details.velocity.pixelsPerSecond.dy;
    final momentumItems = (-vy / ByDatePickerDefaults.defaultItemExtent) * 0.14;
    double target = (_scrollOffset + momentumItems).roundToDouble();

    if (!widget.looping) {
      target = target.clamp(0.0, (widget.items.length - 1).toDouble());
    }

    _commitIndexIfChanged(target.round());
    if (widget.looping) {
      _animateSnapTo(target);
    } else {
      _animateSnapTo(_lastCommittedIndex.toDouble());
    }
  }

  void _handleDragCancel() {
    _isDragging = false;
    _animateSnapTo(_lastCommittedIndex.toDouble());
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      final step = event.scrollDelta.dy > 0 ? 1 : -1;
      final nextRaw = _lastCommittedIndex + step;
      if (!widget.looping && (nextRaw < 0 || nextRaw >= widget.items.length)) {
        return;
      }
      _commitIndexIfChanged(nextRaw);
      _animateSnapTo(
        widget.looping ? nextRaw.toDouble() : _lastCommittedIndex.toDouble(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const double itemExtent = ByDatePickerDefaults.defaultItemExtent;
    const double viewportHeight =
        ByDatePickerDefaults.defaultWheelViewportHeight;
    const double centerY = viewportHeight / 2;

    final double radius = widget.wheelCurveRadius.clamp(80.0, 400.0);
    final double maxAngle = ((3.0 * itemExtent) / radius).clamp(0.0, 1.15);
    final double maxArcX = radius * (1.0 - math.cos(maxAngle));

    final int centerVirtual = _scrollOffset.round();
    final List<Widget> visibleItems = [];

    for (int v = centerVirtual - 4; v <= centerVirtual + 4; v++) {
      if (!widget.looping && (v < 0 || v >= widget.items.length)) {
        continue;
      }
      final int idx = _normalizeIndex(v);
      final String label = widget.items[idx];
      final double d = v - _scrollOffset;
      final double absD = d.abs();
      if (absD > 3.6) continue;

      final double y = centerY + (d * itemExtent) - (itemExtent / 2);
      final double angle = (d * itemExtent) / radius;
      final double rawArcX =
          radius * (1.0 - math.cos(angle.clamp(-1.15, 1.15)));

      final double xOffset = switch (widget.curveDirection) {
        ByDateWheelCurveDirection.right => (maxArcX * 0.30) - rawArcX,
        ByDateWheelCurveDirection.straight => 0.0,
        ByDateWheelCurveDirection.left => rawArcX - (maxArcX * 0.18),
      };

      final double tilt = switch (widget.curveDirection) {
        ByDateWheelCurveDirection.right => -angle * 0.24,
        ByDateWheelCurveDirection.straight => 0.0,
        ByDateWheelCurveDirection.left => angle * 0.24,
      };
      final double focusBoost =
          (widget.isFocusedColumn && absD < 0.5) ? 1.07 : 1.0;
      final double scale = ((1.0 - 0.11 * absD) * focusBoost).clamp(0.56, 1.12);
      final double tNorm = (absD / 3.0).clamp(0.0, 1.0);
      final double opacity = lerpDouble(
        1.0,
        widget.minEdgeOpacity,
        math.pow(tNorm, 1.2).toDouble(),
      )!;
      final double sigma = widget.enableDepthBlur
          ? widget.maxBlurSigma * math.pow(tNorm, 1.6).toDouble()
          : 0.0;

      final bool isFocused = absD < 0.45;
      final TextStyle baseTextStyle = isFocused
          ? widget.style.activeTextStyle!
          : widget.style.inactiveTextStyle!;

      Widget textWidget = Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.visible,
        textAlign: TextAlign.center,
        style: baseTextStyle,
      );

      if (widget.enableDepthBlur && sigma >= 0.05) {
        textWidget = ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: textWidget,
        );
      }

      visibleItems.add(
        Positioned(
          left: widget.showPointer ? 24.0 : 0.0,
          right: 0.0,
          top: y,
          height: itemExtent,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              _commitIndexIfChanged(v);
              _animateSnapTo(
                widget.looping ? v.toDouble() : _lastCommittedIndex.toDouble(),
              );
            },
            child: Opacity(
              opacity: opacity,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..translateByDouble(xOffset, 0.0, 0.0, 1.0)
                  ..rotateZ(tilt)
                  ..scaleByDouble(scale, scale, 1.0, 1.0),
                child: Center(child: textWidget),
              ),
            ),
          ),
        ),
      );
    }

    return Listener(
      onPointerDown: (_) => widget.onHoldChanged?.call(true),
      onPointerUp: (_) => widget.onHoldChanged?.call(false),
      onPointerCancel: (_) => widget.onHoldChanged?.call(false),
      onPointerSignal: _handlePointerSignal,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: _handleDragStart,
        onVerticalDragUpdate: _handleDragUpdate,
        onVerticalDragEnd: _handleDragEnd,
        onVerticalDragCancel: _handleDragCancel,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          opacity: widget.isDimmed ? 0.42 : 1.0,
          child: RepaintBoundary(
            child: SizedBox(
              height: viewportHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ...visibleItems,
                  if (widget.showPointer)
                    Positioned(
                      left: 0.0,
                      top: centerY - 12.0,
                      height: 24.0,
                      child: AnimatedBuilder(
                        animation: _pointerBounceController,
                        builder: (context, child) {
                          final bounce = math.sin(
                                _pointerBounceController.value * math.pi,
                              ) *
                              4.0;
                          return Transform.translate(
                            offset: Offset(bounce, 0),
                            child: child,
                          );
                        },
                        child: widget.pointerIcon ??
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 18.0,
                              color: widget.style.pointerColor,
                            ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
