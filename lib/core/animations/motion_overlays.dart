import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/animations/app_motion.dart';

/// Shows a modal bottom sheet with crisp spring-like enter & shorter exit
/// ("Bottom Sheet Spring" + "Make Exits Shorter").
Future<T?> showSpringModalBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool useSafeArea = true,
}) {
  final theme = Theme.of(context);
  final bg = theme.bottomSheetTheme.modalBackgroundColor ??
      theme.bottomSheetTheme.backgroundColor ??
      theme.colorScheme.surface;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    backgroundColor: bg,
    barrierColor: theme.colorScheme.scrim.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    clipBehavior: Clip.antiAlias,
    sheetAnimationStyle: AnimationStyle(
      duration: AppMotion.effective(context, const Duration(milliseconds: 300)),
      reverseDuration: AppMotion.effective(context, AppMotion.exit),
      curve: Curves.easeOutCubic,
      reverseCurve: AppMotion.easeExit,
    ),
    builder: builder,
  );
}

/// Shows a dialog/popover starting at 0.95 scale (not 0) with a shorter exit
/// ("Start Popovers at 0.95 – Not 0" + "Make Exits Shorter").
Future<T?> showPopoverDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reduced = AppMotion.isReducedMotion(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 220),
    pageBuilder: (ctx, _, __) => builder(ctx),
    transitionBuilder: (ctx, anim, secondaryAnim, child) {
      if (reduced) return child;
      final isReversing = anim.status == AnimationStatus.reverse;
      final curved = CurvedAnimation(
        parent: anim,
        curve: isReversing ? AppMotion.easeExit : AppMotion.easeEnter,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: AppMotion.popoverStartScale,
            end: 1.0,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
