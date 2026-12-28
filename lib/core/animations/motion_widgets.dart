import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/animations/app_motion.dart';

/// Staggered list row entrance ("Stagger List Rows" & "Scroll Reveal Stagger").
class StaggerListRow extends StatefulWidget {
  final int index;
  final Widget child;
  final double slideOffsetY;

  const StaggerListRow({
    super.key,
    required this.index,
    required this.child,
    this.slideOffsetY = 14,
  });

  @override
  State<StaggerListRow> createState() => _StaggerListRowState();
}

class _StaggerListRowState extends State<StaggerListRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.enter);
    _opacity = CurvedAnimation(parent: _controller, curve: AppMotion.easeEnter);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.slideOffsetY / 100),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.easeEnter));

    final delay = Duration(
      milliseconds:
          AppMotion.staggerStep.inMilliseconds *
          (widget.index.clamp(0, AppMotion.maxStaggerIndex)),
    );
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.isReducedMotion(context)) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Clean white/black card with animated selected theme border ("Spotlight Border").
class SpotlightBorder extends StatelessWidget {
  final Widget child;
  final bool highlighted;
  final Color? highlightColor;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const SpotlightBorder({
    super.key,
    required this.child,
    this.highlighted = false,
    this.highlightColor,
    this.borderRadius = 14,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final cardBg = theme.brightness == Brightness.dark
        ? Colors.black
        : Colors.white;
    final activeColor = highlightColor ?? cs.primary;

    final container = AnimatedContainer(
      duration: AppMotion.effective(context, AppMotion.quick),
      curve: AppMotion.easeMove,
      padding: padding,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: highlighted ? activeColor : cs.outlineVariant,
          width: highlighted ? 1.6 : 1,
        ),
      ),
      child: child,
    );

    if (onTap == null) return container;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: onTap,
        child: container,
      ),
    );
  }
}

/// Smooth expandable accordion ("Accordion Glide").
class AccordionGlide extends StatelessWidget {
  final bool expanded;
  final Widget header;
  final Widget body;
  final VoidCallback onToggle;

  const AccordionGlide({
    super.key,
    required this.expanded,
    required this.header,
    required this.body,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.effective(context, AppMotion.enter);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(12),
          child: Row(
            children: [
              Expanded(child: header),
              AnimatedRotation(
                turns: expanded ? 0.5 : 0.0,
                duration: duration,
                curve: AppMotion.easeMove,
                child: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: AppMotion.easeMove,
          alignment: Alignment.topCenter,
          child: expanded
              ? AnimatedOpacity(
                  opacity: 1,
                  duration: AppMotion.effective(context, AppMotion.quick),
                  child: body,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Subtle pop animation for badges and status counters ("Badge Pop").
class BadgePop extends StatelessWidget {
  final Widget child;
  final Object? valueKey;

  const BadgePop({super.key, required this.child, this.valueKey});

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.effective(context, AppMotion.quick);
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: AppMotion.easePop,
      switchOutCurve: AppMotion.easeExit,
      transitionBuilder: (widget, anim) => ScaleTransition(
        scale: Tween<double>(begin: 0.88, end: 1.0).animate(anim),
        child: FadeTransition(opacity: anim, child: widget),
      ),
      child: KeyedSubtree(
        key: ValueKey<Object?>(valueKey ?? child.hashCode),
        child: child,
      ),
    );
  }
}

/// Confirmation pulse when a key state becomes ready or tapped ("Pulse to Confirm").
class PulseToConfirm extends StatefulWidget {
  final Widget child;
  final bool trigger;

  const PulseToConfirm({super.key, required this.child, required this.trigger});

  @override
  State<PulseToConfirm> createState() => _PulseToConfirmState();
}

class _PulseToConfirmState extends State<PulseToConfirm>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.pulse);
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.035,
        ).chain(CurveTween(curve: AppMotion.easeEnter)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.035,
          end: 1.0,
        ).chain(CurveTween(curve: AppMotion.easeMove)),
        weight: 50,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant PulseToConfirm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger &&
        !oldWidget.trigger &&
        !AppMotion.isReducedMotion(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

/// Crossfades between two icons with a subtle blur ("Crossfade Icons with Blur").
class CrossfadeIconWithBlur extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double size;

  const CrossfadeIconWithBlur({
    super.key,
    required this.icon,
    this.color,
    this.size = 20,
  });

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.effective(context, AppMotion.quick);
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: AppMotion.easeEnter,
      switchOutCurve: AppMotion.easeExit,
      transitionBuilder: (child, anim) {
        return AnimatedBuilder(
          animation: anim,
          builder: (_, __) {
            final sigma = (1.0 - anim.value) * 2.5;
            return ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: FadeTransition(opacity: anim, child: child),
            );
          },
        );
      },
      child: Icon(
        icon,
        key: ValueKey<int>(icon.codePoint),
        color: color,
        size: size,
      ),
    );
  }
}

/// Animated underline sweep indicator ("Underline Sweep").
class UnderlineSweep extends StatelessWidget {
  final bool active;
  final Color? color;
  final double height;

  const UnderlineSweep({
    super.key,
    required this.active,
    this.color,
    this.height = 2.5,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? Theme.of(context).colorScheme.primary;
    return LayoutBuilder(
      builder: (_, constraints) {
        return Align(
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: AppMotion.effective(context, AppMotion.quick),
            curve: AppMotion.easeMove,
            width: active ? constraints.maxWidth : 0,
            height: height,
            decoration: BoxDecoration(
              color: activeColor,
              borderRadius: BorderRadius.circular(height),
            ),
          ),
        );
      },
    );
  }
}

/// Smooth filter reflow container ("Filter Reflow").
class FilterReflow extends StatelessWidget {
  final Widget child;
  final Object stateKey;

  const FilterReflow({super.key, required this.child, required this.stateKey});

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.effective(context, AppMotion.enter),
      curve: AppMotion.easeMove,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.effective(context, AppMotion.quick),
        reverseDuration: AppMotion.effective(context, AppMotion.exit),
        switchInCurve: AppMotion.easeEnter,
        switchOutCurve: AppMotion.easeExit,
        child: KeyedSubtree(key: ValueKey<Object>(stateKey), child: child),
      ),
    );
  }
}

/// Reveals a section using a clip mask ("Reveal with Masks").
class RevealWithMask extends StatelessWidget {
  final bool visible;
  final Widget child;

  const RevealWithMask({super.key, required this.visible, required this.child});

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.effective(
      context,
      visible ? AppMotion.enter : AppMotion.exit,
    );
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: AppMotion.easeEnter,
      switchOutCurve: AppMotion.easeExit,
      transitionBuilder: (widget, anim) => ClipRect(
        child: SizeTransition(
          sizeFactor: anim,
          axisAlignment: -1.0,
          child: FadeTransition(opacity: anim, child: widget),
        ),
      ),
      child: visible ? child : const SizedBox.shrink(),
    );
  }
}

/// Sticky header delegate that smoothly shrinks on scroll ("Sticky Header Shrink").
class StickyHeaderShrinkDelegate extends SliverPersistentHeaderDelegate {
  final double minExtentHeight;
  final double maxExtentHeight;
  final Widget Function(BuildContext context, double shrinkRatio) builder;

  StickyHeaderShrinkDelegate({
    required this.minExtentHeight,
    required this.maxExtentHeight,
    required this.builder,
  });

  @override
  double get minExtent => minExtentHeight;

  @override
  double get maxExtent => maxExtentHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final range = (maxExtent - minExtent).clamp(1.0, double.infinity);
    final ratio = (shrinkOffset / range).clamp(0.0, 1.0);
    return builder(context, ratio);
  }

  @override
  bool shouldRebuild(covariant StickyHeaderShrinkDelegate oldDelegate) {
    return oldDelegate.minExtentHeight != minExtentHeight ||
        oldDelegate.maxExtentHeight != maxExtentHeight ||
        oldDelegate.builder != builder;
  }
}
