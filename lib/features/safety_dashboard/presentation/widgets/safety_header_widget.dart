import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/notifications/presentation/widgets/notification_bell_button.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_dashboard_api_models.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_filter.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/constants/safety_dashboard_strings.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/widgets/quick_action_dialogs.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/widgets/user_details_bottom_sheet.dart';

class SafetyHeaderWidget extends StatelessWidget {
  final AuthUser user;
  final SafetyFilterState filter;
  final VoidCallback onOpenFilter;
  final List<DashboardSiteOption> sites;
  final DashboardSiteOption? selectedSite;
  final ValueChanged<String>? onSiteSelected;

  const SafetyHeaderWidget({
    super.key,
    required this.user,
    required this.filter,
    required this.onOpenFilter,
    this.sites = const [],
    this.selectedSite,
    this.onSiteSelected,
  });

  void _openSitePicker(BuildContext context) {
    if (sites.isEmpty || onSiteSelected == null) return;
    AppBottomSheet.show<void>(
      context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Select Site',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(ctx).height * 0.5,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: sites.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final site = sites[index];
                      final isSelected = selectedSite?.id == site.id;
                      return Material(
                        color: isSelected
                            ? theme.colorScheme.primary.withValues(alpha: 0.1)
                            : theme.colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outlineVariant
                                      .withValues(alpha: 0.5),
                            ),
                          ),
                          leading: Icon(
                            Icons.location_on_rounded,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          title: Text(
                            site.name.isNotEmpty ? site.name : site.code,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          subtitle: site.code.isNotEmpty
                              ? Text(
                                  site.projectName?.isNotEmpty == true
                                      ? '${site.code} • ${site.projectName}'
                                      : site.code,
                                  style: const TextStyle(fontSize: 11.5),
                                )
                              : null,
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: theme.colorScheme.primary,
                                )
                              : null,
                          onTap: () {
                            AppBottomSheet.pop<void>(ctx);
                            onSiteSelected?.call(site.id);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showUserDetails(BuildContext context) {
    if (MainNavScreen.openUserDrawer(context)) return;
    AppBottomSheet.show<void>(
      context,
      builder: (_) => UserDetailsBottomSheet(user: user),
    );
  }

  String _greetingForHour(int hour) {
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final secondary = theme.colorScheme.secondary;
    final now = DateTime.now();
    final greeting = _greetingForHour(now.hour);
    final dateFormatted = DateFormat('EEE, d MMM').format(now);

    final heroBase = isDark
        ? theme.cardColor
        : Color.lerp(theme.cardColor, primary, 0.06)!;

    final siteTitle = selectedSite?.code.isNotEmpty == true
        ? selectedSite!.code
        : filter.project;
    final siteSubtitle = selectedSite?.name.isNotEmpty == true
        ? selectedSite!.name
        : filter.site;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top compact bar matching the reference dashboard layout.
          Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                tooltip: 'Open menu',
                onPressed: () => _showUserDetails(context),
                icon: Icon(
                  Icons.menu_rounded,
                  color: theme.colorScheme.onSurface,
                  size: 25,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.construction_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () => _showUserDetails(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Safety Department',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        'Site Safety Management',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.qr_code_scanner_rounded,
                  color: primary,
                  size: 23,
                ),
                tooltip: SafetyDashboardStrings.scanLabourQr,
                onPressed: () {
                  QuickActionDialogs.showQrScanSimulator(context);
                },
              ),
              const NotificationBellButton(),
            ],
          ),
          const SizedBox(height: 12),

          // Hero greeting banner with uploaded construction safety image & theme-colored waves.
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 158),
            decoration: BoxDecoration(
              color: heroBase,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: primary.withValues(alpha: isDark ? 0.22 : 0.14),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.26 : 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                children: [
                  // Background safety helmet/goggles/crane image positioned on the right.
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: 0,
                    width: 248,
                    child: Opacity(
                      opacity: isDark ? 0.56 : 0.96,
                      child: Image.asset(
                        'assets/images/safety_hero_banner.jpg',
                        fit: BoxFit.cover,
                        alignment: const Alignment(0.95, 0.0),
                      ),
                    ),
                  ),
                  // Horizontal fade into theme card color so left text is always crisp.
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            heroBase,
                            heroBase.withValues(alpha: isDark ? 0.94 : 0.96),
                            heroBase.withValues(alpha: isDark ? 0.58 : 0.35),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.36, 0.58, 0.80],
                        ),
                      ),
                    ),
                  ),
                  // Theme-colored curved wave ribbons (replaces baked green wave for all themes).
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _HeroWavePainter(
                        primary: primary,
                        secondary: secondary,
                        isDark: isDark,
                      ),
                    ),
                  ),
                  // Foreground greeting, user info, and site pill.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 150, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$greeting 👋',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.name.isNotEmpty ? user.name : 'Welcome',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: isDark
                                ? Colors.white
                                : (Color.lerp(
                                        primary,
                                        theme.colorScheme.onSurface,
                                        0.55,
                                      ) ??
                                    theme.colorScheme.onSurface),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: sites.length > 1
                              ? () => _openSitePicker(context)
                              : null,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? theme.colorScheme.surfaceContainerHighest
                                      .withValues(alpha: 0.88)
                                  : Colors.white.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: primary.withValues(
                                  alpha: isDark ? 0.30 : 0.16,
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: isDark ? 0.2 : 0.05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 15,
                                  color: primary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        siteTitle.isNotEmpty
                                            ? siteTitle
                                            : 'Loading site…',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      Text(
                                        siteSubtitle.isNotEmpty
                                            ? '$siteSubtitle • $dateFormatted'
                                            : dateFormatted,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (sites.length > 1) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 16,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroWavePainter extends CustomPainter {
  final Color primary;
  final Color secondary;
  final bool isDark;

  const _HeroWavePainter({
    required this.primary,
    required this.secondary,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back soft secondary wave — covers baked green edge on all themes.
    final backPath = Path()
      ..moveTo(0, h * 0.68)
      ..quadraticBezierTo(w * 0.28, h * 1.02, w * 0.60, h * 0.78)
      ..quadraticBezierTo(w * 0.80, h * 0.68, w, h * 0.72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backPath,
      Paint()..color = secondary.withValues(alpha: isDark ? 0.55 : 0.86),
    );

    // Front rich primary wave covering the bottom edge cleanly.
    final frontPath = Path()
      ..moveTo(0, h * 0.79)
      ..quadraticBezierTo(w * 0.25, h * 1.06, w * 0.58, h * 0.86)
      ..quadraticBezierTo(w * 0.80, h * 0.74, w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontPath,
      Paint()..color = primary.withValues(alpha: isDark ? 0.92 : 0.98),
    );

    // Subtle top-left diagonal accent ribbon for visual polish.
    final cornerPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.26, 0)
      ..quadraticBezierTo(w * 0.12, h * 0.18, 0, h * 0.30)
      ..close();
    canvas.drawPath(
      cornerPath,
      Paint()..color = secondary.withValues(alpha: isDark ? 0.14 : 0.16),
    );
  }

  @override
  bool shouldRepaint(covariant _HeroWavePainter oldDelegate) {
    return oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary ||
        oldDelegate.isDark != isDark;
  }
}
