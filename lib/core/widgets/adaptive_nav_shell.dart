import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/router/app_navigation.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/theme/app_spacing.dart';

List<AppNavSection> visibleNavSections(AccessController access) {
  return kAdminNavSections
      .map(
        (section) => AppNavSection(
          sectionTitle: section.sectionTitle,
          items: section.items.where((item) => item.isVisible(access)).toList(),
        ),
      )
      .where((section) => section.items.isNotEmpty)
      .toList();
}

List<AppNavItem> priorityBottomNavItems(List<AppNavSection> sections) {
  final candidates = sections
      .expand((s) => s.items)
      .where((item) => item.bottomPriority != null)
      .toList()
    ..sort((a, b) => a.bottomPriority!.compareTo(b.bottomPriority!));

  // Keep top 3 priority items alongside center Quick-Action (+) and "More".
  return candidates.take(3).toList();
}

class AdminStyleMobileShell extends StatefulWidget {
  final AccessController access;
  final String currentRoute;
  final ValueChanged<String> onNavigate;
  final VoidCallback? onSignOut;
  final String? userName;
  final String? userRole;
  final String? companyName;
  final Widget child;

  const AdminStyleMobileShell({
    super.key,
    required this.access,
    required this.currentRoute,
    required this.onNavigate,
    this.onSignOut,
    this.userName,
    this.userRole,
    this.companyName,
    required this.child,
  });

  @override
  State<AdminStyleMobileShell> createState() => _AdminStyleMobileShellState();
}

class _AdminStyleMobileShellState extends State<AdminStyleMobileShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openQuickActionsSheet(BuildContext context) {
    final theme = Theme.of(context);
    final access = widget.access;

    final actions = <({String title, String subtitle, IconData icon, String route})>[
      if (access.hasPermission('ATTENDANCE_RECORD') ||
          access.hasOperation(OperationKeys.selfAttendancePunch))
        (
          title: 'Attendance',
          subtitle: 'Punch in, break, or punch out',
          icon: Icons.access_time_rounded,
          route: '/attendance',
        ),
      if (access.hasPermission('ATTENDANCE_READ') ||
          access.hasOperation(OperationKeys.dailySiteReportSubmit) ||
          access.hasOperation(OperationKeys.dailySiteReportView))
        (
          title: 'Daily Report',
          subtitle: 'View or submit site report',
          icon: Icons.assessment_outlined,
          route: '/daily-reports',
        ),
      if (access.hasPermission('LEAVE_READ') ||
          access.hasPermission('LEAVE_APPLY'))
        (
          title: 'Leave',
          subtitle: 'Apply or check leave',
          icon: Icons.event_note_outlined,
          route: '/leave',
        ),
      if (access.hasPermission('SITE_WALLET_VIEW'))
        (
          title: 'Site Wallet',
          subtitle: 'View site expenses',
          icon: Icons.account_balance_wallet_outlined,
          route: '/wallet/site',
        ),
    ];

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Actions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (actions.isEmpty)
                ListTile(
                  leading: const Icon(Icons.dashboard_outlined),
                  title: const Text('Go to Dashboard'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    widget.onNavigate('/home');
                  },
                )
              else
                for (final action in actions)
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    leading: CircleAvatar(
                      backgroundColor:
                          theme.colorScheme.primary.withValues(alpha: 0.12),
                      child: Icon(action.icon, color: theme.colorScheme.primary),
                    ),
                    title: Text(
                      action.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(action.subtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      widget.onNavigate(action.route);
                    },
                  ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visibleSections = visibleNavSections(widget.access);
    final bottomItems = priorityBottomNavItems(visibleSections);

    final leftItems = bottomItems.take(2).toList();
    final rightItems = bottomItems.skip(2).take(1).toList();
    final isDrawerRoute =
        !bottomItems.any((item) => item.route == widget.currentRoute);

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(
          _resolveTitle(visibleSections, widget.currentRoute),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: IconButton(
              tooltip: 'Notifications',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All caught up')),
                );
              },
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    color: theme.colorScheme.onSurface,
                  ),
                  Positioned(
                    right: 1,
                    top: 1,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: context.semanticColors.danger,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      drawer: _buildAdminDrawer(context, visibleSections),
      body: widget.child,
      bottomNavigationBar: _ModernBottomBar(
        leftItems: leftItems,
        rightItems: rightItems,
        currentRoute: widget.currentRoute,
        isMoreSelected: isDrawerRoute,
        onNavigate: widget.onNavigate,
        onCenterTap: () => _openQuickActionsSheet(context),
        onMoreTap: () => _scaffoldKey.currentState?.openDrawer(),
      ),
    );
  }

  String _initials(String? name) {
    final parts = (name ?? '').trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Widget _buildAdminDrawer(
    BuildContext context,
    List<AppNavSection> sections,
  ) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final opCount = widget.access.context?.operations.length ?? 0;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.xs,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        child: Icon(Icons.apartment_rounded, color: primary),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.companyName ?? 'Sarjan Construction',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$opCount tools',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                children: [
                  for (final section in sections) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.sm,
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.xs,
                      ),
                      child: Text(
                        section.sectionTitle,
                        style: theme.textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ),
                    for (final item in section.items)
                      _DrawerNavTile(
                        icon: item.icon,
                        title: item.title,
                        selected: item.route == widget.currentRoute,
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onNavigate(item.route);
                        },
                      ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  _DrawerNavTile(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    selected: widget.currentRoute == '/settings',
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate('/settings');
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              leading: CircleAvatar(
                backgroundColor: primary.withValues(alpha: 0.14),
                child: Text(
                  _initials(widget.userName),
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text(
                widget.userName ?? 'User',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: widget.userRole != null && widget.userRole!.isNotEmpty
                  ? Text(
                      widget.userRole!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    )
                  : null,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).pop();
                widget.onNavigate('/settings');
              },
            ),
          ],
        ),
      ),
    );
  }

  String _resolveTitle(List<AppNavSection> sections, String route) {
    if (route == '/settings') return 'Settings';
    for (final s in sections) {
      for (final item in s.items) {
        if (item.route == route) return item.title;
      }
    }
    return 'Dashboard';
  }
}

class _ModernBottomBar extends StatelessWidget {
  final List<AppNavItem> leftItems;
  final List<AppNavItem> rightItems;
  final String currentRoute;
  final bool isMoreSelected;
  final ValueChanged<String> onNavigate;
  final VoidCallback onCenterTap;
  final VoidCallback onMoreTap;

  const _ModernBottomBar({
    required this.leftItems,
    required this.rightItems,
    required this.currentRoute,
    required this.isMoreSelected,
    required this.onNavigate,
    required this.onCenterTap,
    required this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.bottomNavigationBarTheme.backgroundColor ??
        theme.colorScheme.surface;

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            for (final item in leftItems)
              Expanded(
                child: _BottomNavButton(
                  icon: item.icon,
                  label: item.title,
                  selected: item.route == currentRoute,
                  onTap: () => onNavigate(item.route),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('bottom_nav_quick_action'),
                  onTap: onCenterTap,
                  customBorder: const CircleBorder(),
                  child: Ink(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.secondary,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ),
            for (final item in rightItems)
              Expanded(
                child: _BottomNavButton(
                  icon: item.icon,
                  label: item.title,
                  selected: item.route == currentRoute,
                  onTap: () => onNavigate(item.route),
                ),
              ),
            Expanded(
              child: _BottomNavButton(
                icon: Icons.grid_view_rounded,
                label: 'More',
                selected: isMoreSelected,
                onTap: onMoreTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BottomNavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = theme.colorScheme.primary;
    final inactiveColor =
        theme.colorScheme.onSurface.withValues(alpha: 0.58);

    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerNavTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected ? primary.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: ListTile(
          dense: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          leading: Icon(
            icon,
            size: 20,
            color: selected
                ? primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.75),
          ),
          title: Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? primary : theme.colorScheme.onSurface,
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
