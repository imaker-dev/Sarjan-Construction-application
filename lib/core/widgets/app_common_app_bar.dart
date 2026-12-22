import 'package:flutter/material.dart';

class AppCommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final String? badgeText;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final Widget? leading;
  final bool centerTitle;
  final bool automaticallyImplyLeading;
  final bool isMonospaceTitle;

  const AppCommonAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.badgeText,
    this.actions,
    this.bottom,
    this.leading,
    this.centerTitle = false,
    this.automaticallyImplyLeading = true,
    this.isMonospaceTitle = false,
  });

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0) + 1,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;
    final hasBadge = badgeText != null && badgeText!.trim().isNotEmpty;
    final canPop = Navigator.canPop(context);
    final borderColor =
        theme.colorScheme.outline.withValues(alpha: isDark ? 0.16 : 0.12);

    final effectiveLeading = leading ??
        (automaticallyImplyLeading && canPop
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : null);

    return AppBar(
      automaticallyImplyLeading: false,
      leading: effectiveLeading,
      centerTitle: centerTitle,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: isDark ? theme.colorScheme.surface : Colors.white,
      foregroundColor: theme.colorScheme.onSurface,
      titleSpacing: effectiveLeading != null ? 4 : 16,
      iconTheme: IconThemeData(
        color: theme.colorScheme.onSurface,
        size: 21,
      ),
      title: Column(
        crossAxisAlignment:
            centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: hasSubtitle ? 16 : 17.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    fontFamily: isMonospaceTitle ? 'monospace' : null,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (hasBadge) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    badgeText!,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                      fontFamily: 'monospace',
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (hasSubtitle) ...[
            const SizedBox(height: 1),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
      actions: actions != null && actions!.isNotEmpty
          ? [...actions!, const SizedBox(width: 4)]
          : null,
      bottom: PreferredSize(
        preferredSize: Size.fromHeight((bottom?.preferredSize.height ?? 0) + 1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (bottom != null) bottom!,
            Divider(height: 1, thickness: 1, color: borderColor),
          ],
        ),
      ),
    );
  }
}
