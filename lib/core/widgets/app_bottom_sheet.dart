import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/animations/app_motion.dart';

/// Unified modal bottom sheet design used across the entire app
/// (Machinery, Safety, Workforce, Auth, Leave, Tasks, Attendance, etc.).
class AppBottomSheet extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;
  final Widget child;
  final Widget? footer;
  final bool showCloseButton;
  final bool showDragHandle;
  final bool scrollable;
  final EdgeInsetsGeometry contentPadding;
  final VoidCallback? onClose;

  const AppBottomSheet({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.trailing,
    required this.child,
    this.footer,
    this.showCloseButton = true,
    this.showDragHandle = true,
    this.scrollable = true,
    this.contentPadding = const EdgeInsets.fromLTRB(20, 14, 20, 20),
    this.onClose,
  });

  /// Unfocuses any active text field before popping to avoid
  /// `InputConnection` / `EditableTextState` assertions during sheet exit.
  static void pop<T>(BuildContext context, [T? result]) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop<T>(result);
  }

  /// Displays a modal bottom sheet using the single app-wide container style
  /// and crisp spring motion curve.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool isScrollControlled = true,
    bool useSafeArea = true,
    bool isDismissible = true,
    bool enableDrag = true,
    Color? backgroundColor,
  }) {
    final theme = Theme.of(context);
    final bg = backgroundColor ??
        theme.bottomSheetTheme.modalBackgroundColor ??
        theme.bottomSheetTheme.backgroundColor ??
        theme.colorScheme.surface;

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: bg,
      barrierColor: theme.colorScheme.scrim.withValues(alpha: 0.45),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      sheetAnimationStyle: AnimationStyle(
        duration: AppMotion.effective(
          context,
          const Duration(milliseconds: 300),
        ),
        reverseDuration: AppMotion.effective(context, AppMotion.exit),
        curve: Curves.easeOutCubic,
        reverseCurve: AppMotion.easeExit,
      ),
      builder: builder,
    );
  }

  /// Convenience method to show a styled content sheet with the shared header.
  static Future<T?> showContent<T>(
    BuildContext context, {
    required String title,
    String? subtitle,
    IconData? icon,
    Color? iconColor,
    Widget? trailing,
    required WidgetBuilder builder,
    Widget? footer,
    bool showCloseButton = true,
    bool showDragHandle = true,
    bool scrollable = true,
    bool isDismissible = true,
    bool enableDrag = true,
    EdgeInsetsGeometry contentPadding =
        const EdgeInsets.fromLTRB(20, 14, 20, 20),
  }) {
    return show<T>(
      context,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      builder: (sheetCtx) => AppBottomSheet(
        title: title,
        subtitle: subtitle,
        icon: icon,
        iconColor: iconColor,
        trailing: trailing,
        footer: footer,
        showCloseButton: showCloseButton,
        showDragHandle: showDragHandle,
        scrollable: scrollable,
        contentPadding: contentPadding,
        child: builder(sheetCtx),
      ),
    );
  }

  /// Displays a clean, consistent list of selectable actions/options.
  static Future<T?> showOptions<T>(
    BuildContext context, {
    required String title,
    String? subtitle,
    IconData? icon,
    required List<AppBottomSheetOption<T>> options,
  }) {
    return showContent<T>(
      context,
      title: title,
      subtitle: subtitle,
      icon: icon,
      contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      builder: (sheetCtx) {
        final theme = Theme.of(sheetCtx);
        final isDark = theme.brightness == Brightness.dark;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _OptionTile<T>(
                option: options[i],
                isDark: isDark,
                onTap: () => AppBottomSheet.pop<T>(sheetCtx, options[i].value),
              ),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final accent = iconColor ?? theme.colorScheme.primary;
    final dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.07);
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    final bodyContent = Padding(
      padding: contentPadding,
      child: child,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDragHandle)
                Center(
                  child: Container(
                    width: 42,
                    height: 4.5,
                    margin: const EdgeInsets.only(top: 10, bottom: 4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.24)
                          : Colors.black.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 12),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: accent, size: 21),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 16.5,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (subtitle != null &&
                              subtitle!.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (trailing != null) trailing!,
                    if (showCloseButton)
                      IconButton(
                        tooltip: 'Close',
                        onPressed:
                            onClose ?? () => AppBottomSheet.pop<void>(context),
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : Colors.black.withValues(alpha: 0.05),
                          minimumSize: const Size(34, 34),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              if (scrollable)
                Flexible(
                  fit: FlexFit.loose,
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: bodyContent,
                  ),
                )
              else
                Flexible(fit: FlexFit.loose, child: bodyContent),
              if (footer != null) ...[
                Divider(height: 1, thickness: 1, color: dividerColor),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: footer!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AppBottomSheetOption<T> {
  final T value;
  final String label;
  final String? subtitle;
  final IconData icon;
  final Color? color;
  final bool isDestructive;
  final bool isSelected;

  const AppBottomSheetOption({
    required this.value,
    required this.label,
    this.subtitle,
    required this.icon,
    this.color,
    this.isDestructive = false,
    this.isSelected = false,
  });
}

class _OptionTile<T> extends StatelessWidget {
  final AppBottomSheetOption<T> option;
  final bool isDark;
  final VoidCallback onTap;

  const _OptionTile({
    required this.option,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = option.isDestructive
        ? theme.colorScheme.error
        : (option.color ?? theme.colorScheme.primary);

    return Material(
      color: option.isSelected
          ? accent.withValues(alpha: isDark ? 0.16 : 0.08)
          : theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: option.isSelected
                  ? accent.withValues(alpha: 0.45)
                  : theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.45 : 0.75),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(option.icon, color: accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      option.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: option.isDestructive
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    if (option.subtitle != null &&
                        option.subtitle!.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        option.subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (option.isSelected)
                Icon(Icons.check_circle_rounded, color: accent, size: 20)
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.6),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
