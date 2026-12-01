import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/core/router/app_navigation.dart';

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

  // Keep top 4 priority items so the 5th slot is always "More".
  return candidates.take(4).toList();
}

class AdminStyleMobileShell extends StatefulWidget {
  final AccessController access;
  final String currentRoute;
  final ValueChanged<String> onNavigate;
  final VoidCallback? onSignOut;
  final String? userName;
  final String? companyName;
  final Widget child;

  const AdminStyleMobileShell({
    super.key,
    required this.access,
    required this.currentRoute,
    required this.onNavigate,
    this.onSignOut,
    this.userName,
    this.companyName,
    required this.child,
  });

  @override
  State<AdminStyleMobileShell> createState() => _AdminStyleMobileShellState();
}

class _AdminStyleMobileShellState extends State<AdminStyleMobileShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final visibleSections = visibleNavSections(widget.access);
    final bottomItems = priorityBottomNavItems(visibleSections);

    final matchedIndex =
        bottomItems.indexWhere((item) => item.route == widget.currentRoute);
    final selectedIndex =
        matchedIndex >= 0 ? matchedIndex : bottomItems.length;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(_resolveTitle(visibleSections, widget.currentRoute)),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
      ),
      drawer: _buildAdminDrawer(context, visibleSections),
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          if (index == bottomItems.length) {
            _scaffoldKey.currentState?.openDrawer();
            return;
          }
          widget.onNavigate(bottomItems[index].route);
        },
        destinations: [
          ...bottomItems.map(
            (item) => NavigationDestination(
              icon: Icon(item.icon),
              label: item.title,
            ),
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'More',
          ),
        ],
      ),
    );
  }

  Widget _buildAdminDrawer(
    BuildContext context,
    List<AppNavSection> sections,
  ) {
    final theme = Theme.of(context);
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.companyName ?? 'Sarjan Construction',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (widget.userName != null && widget.userName!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        widget.userName!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            for (final section in sections) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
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
                ListTile(
                  leading: Icon(item.icon),
                  title: Text(item.title),
                  selected: item.route == widget.currentRoute,
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onNavigate(item.route);
                  },
                ),
            ],
            const Divider(height: 24),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              selected: widget.currentRoute == '/settings',
              onTap: () {
                Navigator.of(context).pop();
                widget.onNavigate('/settings');
              },
            ),
            if (widget.onSignOut != null)
              ListTile(
                leading: Icon(
                  Icons.logout_rounded,
                  color: theme.colorScheme.error,
                ),
                title: Text(
                  'Sign Out',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onSignOut?.call();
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
    return 'Sarjan Construction';
  }
}
