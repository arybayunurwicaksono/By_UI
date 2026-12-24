import 'dart:async';
import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dynamic_border/by_dynamic_border.dart';
import '../dynamic_border/by_dynamic_border_layer.dart';
import 'by_tooltip.dart';

/// Shared imperative anchored popover overlay helper used by `ByDatePicker` and
/// `ByTimePicker` to present interactive pickers anchored to a target widget.
abstract final class ByPopoverOverlay {
  /// Opens an animated, target-anchored popover overlay and completes with the
  /// value passed to `close(result)` (or `null` when dismissed).
  static Future<T?> show<T>(
    BuildContext anchorContext, {
    required Widget Function(
      BuildContext popoverContext,
      void Function(T? result) close,
    ) builder,
    double width = 340.0,
    double estimatedHeight = 400.0,
    Offset offset = const Offset(0, 8),
    Color? backgroundColor,
    Color? borderColor,
    BorderRadius? borderRadius,
    ByDynamicBorder? dynamicBorder,
    bool barrierDismissible = true,
    bool fallbackToDialogOnTightSpace = true,
    Future<T?> Function()? onFallbackToDialog,
  }) async {
    final overlay = Overlay.maybeOf(anchorContext, rootOverlay: true) ??
        Overlay.maybeOf(anchorContext);
    if (overlay == null) {
      return onFallbackToDialog != null ? onFallbackToDialog() : null;
    }

    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    final overlayOrigin = (overlayBox != null && overlayBox.hasSize)
        ? overlayBox.localToGlobal(Offset.zero)
        : Offset.zero;
    final overlaySize = (overlayBox != null && overlayBox.hasSize)
        ? overlayBox.size
        : MediaQuery.of(anchorContext).size;

    final anchorBox = anchorContext.findRenderObject() as RenderBox?;
    final Rect targetRect;
    if (anchorBox != null && anchorBox.hasSize) {
      final globalTopLeft = anchorBox.localToGlobal(Offset.zero);
      targetRect = (globalTopLeft - overlayOrigin) & anchorBox.size;
    } else {
      final center = Offset(overlaySize.width / 2, overlaySize.height / 2);
      targetRect = Rect.fromCenter(center: center, width: 40, height: 40);
    }

    final viewPadding = MediaQuery.of(anchorContext).padding;
    const double screenMargin = 12.0;

    final spaceAbove =
        targetRect.top - (screenMargin + viewPadding.top) - offset.dy;
    final spaceBelow =
        (overlaySize.height - screenMargin - viewPadding.bottom) -
            targetRect.bottom -
            offset.dy;

    if (fallbackToDialogOnTightSpace &&
        onFallbackToDialog != null &&
        math.max(spaceAbove, spaceBelow) < 360.0) {
      return onFallbackToDialog();
    }

    final completer = Completer<T?>();
    late OverlayEntry entry;
    final animNotifier = ValueNotifier<bool>(true);
    var isClosed = false;

    void close(T? result) {
      if (isClosed) return;
      isClosed = true;
      animNotifier.value = false;
      Timer(const Duration(milliseconds: 180), () {
        if (entry.mounted) entry.remove();
        animNotifier.dispose();
        if (!completer.isCompleted) completer.complete(result);
      });
    }

    final effectiveRadius = borderRadius ?? BorderRadius.circular(24.0);
    final maxAllowedWidth =
        (overlaySize.width - screenMargin * 2).clamp(200.0, double.infinity);
    final effectiveWidth = width.clamp(200.0, maxAllowedWidth);

    double left =
        targetRect.left + (targetRect.width - effectiveWidth) / 2 + offset.dx;
    final double maxLeft = (overlaySize.width - effectiveWidth - screenMargin)
        .clamp(screenMargin, double.infinity);
    left = left.clamp(screenMargin, maxLeft);

    double top = targetRect.bottom + offset.dy;
    if (top + estimatedHeight >
        overlaySize.height - screenMargin - viewPadding.bottom) {
      final flippedTop = targetRect.top - estimatedHeight - offset.dy;
      if (flippedTop >= screenMargin + viewPadding.top ||
          spaceAbove > spaceBelow) {
        top = flippedTop;
      }
    }
    final minTop = screenMargin + viewPadding.top;
    final maxTop = (overlaySize.height -
            estimatedHeight -
            screenMargin -
            viewPadding.bottom)
        .clamp(minTop, double.infinity);
    top = top.clamp(minTop, maxTop);

    final maxCardHeight = (overlaySize.height -
            viewPadding.top -
            viewPadding.bottom -
            screenMargin * 2)
        .clamp(120.0, double.infinity);

    entry = OverlayEntry(
      builder: (overlayCtx) {
        final isDark = Theme.of(overlayCtx).brightness == Brightness.dark;
        final bg = backgroundColor ??
            (isDark ? const Color(0xFF0F172A) : const Color(0xFFFFFFFF));
        final border = borderColor ??
            (isDark
                ? Colors.white.withValues(alpha: 0.14)
                : const Color(0xFFE2E8F0));

        Widget card = Material(
          color: Colors.transparent,
          child: Container(
            width: effectiveWidth,
            constraints: BoxConstraints(
              maxWidth: effectiveWidth,
              maxHeight: maxCardHeight,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: effectiveRadius,
              border: Border.all(color: border, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.38 : 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: effectiveRadius,
              child: ByTooltipScope(
                onClose: () => close(null),
                child: NotificationListener<ScrollNotification>(
                  onNotification: (_) => true,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: builder(overlayCtx, close),
                  ),
                ),
              ),
            ),
          ),
        );

        if (dynamicBorder != null && dynamicBorder.enabled) {
          card = ByDynamicBorderLayer(
            config: dynamicBorder,
            borderRadius: effectiveRadius,
            child: card,
          );
        }

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () => close(null),
          },
          child: Focus(
            autofocus: true,
            child: Stack(
              children: [
                if (barrierDismissible)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => close(null),
                    ),
                  ),
                Positioned(
                  left: left,
                  top: top,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: animNotifier,
                    builder: (_, visible, child) => AnimatedOpacity(
                      opacity: visible ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: AnimatedScale(
                        scale: visible ? 1.0 : 0.94,
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        child: child,
                      ),
                    ),
                    child: card,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    return completer.future;
  }
}
