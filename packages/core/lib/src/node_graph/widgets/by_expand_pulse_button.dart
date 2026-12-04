// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../button/by_button_defaults.dart';
import '../../dynamic_border/by_dynamic_border.dart';
import '../../dynamic_border/by_dynamic_border_layer.dart';
import '../models/by_expand_icon_config.dart';

/// Corner expand/collapse button with a one-shot pop and radar pulse animation.
class ByExpandPulseButton extends StatefulWidget {
  /// Whether the associated node is currently expanded.
  final bool isExpanded;

  /// Whether async children are currently being loaded.
  final bool isLoading;

  /// Visual and animation configuration.
  final ByExpandIconConfig config;

  /// Callback invoked when the button is tapped.
  final VoidCallback onTap;

  /// Creates a [ByExpandPulseButton].
  const ByExpandPulseButton({
    super.key,
    required this.isExpanded,
    required this.config,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  State<ByExpandPulseButton> createState() => _ByExpandPulseButtonState();
}

class _ByExpandPulseButtonState extends State<ByExpandPulseButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _buttonScale;
  late Animation<double> _radarScale;
  late Animation<double> _radarOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.config.pulseDuration,
    );
    _configureAnimations();
  }

  void _configureAnimations() {
    _buttonScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: widget.config.buttonPopScale)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: widget.config.buttonPopScale, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 60,
      ),
    ]).animate(_controller);

    _radarScale = Tween<double>(
      begin: 1.0,
      end: widget.config.radarMaxScale,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _radarOpacity = Tween<double>(
      begin: 0.65,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(covariant ByExpandPulseButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.pulseDuration != widget.config.pulseDuration) {
      _controller.duration = widget.config.pulseDuration;
    }
    if (oldWidget.config.buttonPopScale != widget.config.buttonPopScale ||
        oldWidget.config.radarMaxScale != widget.config.radarMaxScale) {
      _configureAnimations();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.isLoading) return;
    if (widget.config.enablePulse) {
      _controller.forward(from: 0.0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.config;
    final radarColor = cfg.pulseColor ?? cfg.backgroundColor;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: cfg.size,
        height: cfg.size,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (cfg.enablePulse)
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  if (_controller.isDismissed) return const SizedBox.shrink();
                  return Transform.scale(
                    scale: _radarScale.value,
                    child: Opacity(
                      opacity: _radarOpacity.value,
                      child: Container(
                        width: cfg.size,
                        height: cfg.size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: radarColor.withValues(alpha: 0.35),
                          boxShadow: [
                            BoxShadow(
                              color: radarColor,
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ScaleTransition(
              scale: cfg.enablePulse
                  ? _buttonScale
                  : const AlwaysStoppedAnimation(1.0),
              child: _buildButtonCircle(cfg),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonCircle(ByExpandIconConfig cfg) {
    final circle = Container(
      width: cfg.size,
      height: cfg.size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: cfg.backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: widget.isLoading
          ? const SizedBox.shrink()
          : Icon(
              widget.isExpanded ? cfg.collapseIcon : cfg.expandIcon,
              size: cfg.size * 0.65,
              color: cfg.iconColor,
            ),
    );

    if (!widget.isLoading) {
      return circle;
    }

    final loadingBorder = cfg.loadingPulseConfig ??
        ByDynamicBorder(
          origin: ByBorderOrigin.topLeft,
          colors: cfg.loadingPulseColors ??
              [
                cfg.iconColor,
                cfg.iconColor.withValues(alpha: 0.7),
              ],
          gradient: cfg.loadingPulseGradient,
          duration: cfg.loadingPulseDuration,
          beamLength: 0.30,
          width: cfg.loadingBorderWidth,
          shadowBlur: cfg.enableLoadingPulseGlow
              ? ByButtonDefaults.defaultPulseShadowBlur
              : 0.0,
          shadowWidth: cfg.enableLoadingPulseGlow
              ? ByButtonDefaults.defaultPulseShadowWidth
              : 0.0,
          repeatCount: null,
          autoStart: true,
        );

    return ByDynamicBorderLayer(
      config: loadingBorder,
      borderRadius: BorderRadius.circular(cfg.size / 2),
      child: circle,
    );
  }
}
