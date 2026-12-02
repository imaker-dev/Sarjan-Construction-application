import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/attendance_correction_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/auto_checkout_monitoring_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/geofence_exception_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/manual_attendance_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/qr_attendance_scanner_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/seven_day_absence_screen.dart';

class AttendanceDashboardScreen extends StatelessWidget {
  const AttendanceDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentUser = context.select((AuthBloc bloc) => bloc.state.user);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Flexible(
                  child: Text(
                    AppStrings.attendanceDashboardTitle,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    AppStrings.screenIdSafety006,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              '${currentUser?.authorizedProjects.firstOrNull ?? "Tower B - Sector 4"} • 08:00 AM - 08:00 AM Cycle',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: WorkforceStrings.scanTvtQr,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const QrAttendanceScannerScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<WorkforceBloc, WorkforceState>(
          builder: (context, state) {
            final total = state.totalLabourCount;
            final present = state.presentLabourCount;
            final absent = state.absentLabourCount;
            final recorded = state.attendanceEntries.length;
            final pendingAttendance = (total - recorded).clamp(0, total);
            final lateCount = state.attendanceEntries
                .where((e) => e.status.toLowerCase().contains('late'))
                .length;
            final pendingCheckout = state.autoCheckoutRecords
                .where((r) => r.status.name == 'pending')
                .length;
            final pendingCorrections = state.corrections
                .where((c) => c.status.name == 'pending')
                .length;
            final pendingGeofence = state.geofenceExceptions
                .where((g) => g.status.name == 'pending')
                .length;

            return ListView(
              padding: context.pAll(4.0),
              children: [

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withValues(alpha: 0.85),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.access_time_filled_rounded,
                                    color: Colors.white, size: 16),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                WorkforceStrings.todaySTvtConfiguration,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              WorkforceStrings.cycleActive,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        WorkforceStrings.tvtBriefing0800AmReminder0745Am,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        WorkforceStrings.businessDayCycle0800AmTo0800AmNextDayNau,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.white70,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  WorkforceStrings.workforceAttendanceIndicators,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 10),

                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.6,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _metricCard(
                      theme: theme,
                      isDark: isDark,
                      label: WorkforceStrings.totalActiveLabour,
                      value: '$total',
                      icon: Icons.people_alt_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    _metricCard(
                      theme: theme,
                      isDark: isDark,
                      label: WorkforceStrings.tvtPresent,
                      value: '$present',
                      icon: Icons.check_circle_rounded,
                      color: AppPalette.success,
                    ),
                    _metricCard(
                      theme: theme,
                      isDark: isDark,
                      label: WorkforceStrings.attendancePending,
                      value: '$pendingAttendance',
                      icon: Icons.hourglass_top_rounded,
                      color: AppPalette.warning,
                    ),
                    _metricCard(
                      theme: theme,
                      isDark: isDark,
                      label: WorkforceStrings.absentUnrecorded,
                      value: '$absent',
                      icon: Icons.cancel_rounded,
                      color: AppPalette.danger,
                    ),
                    _metricCard(
                      theme: theme,
                      isDark: isDark,
                      label: WorkforceStrings.txtLateTvtCheckIn,
                      value: '$lateCount',
                      icon: Icons.schedule_rounded,
                      color: Colors.deepOrange,
                    ),
                    _metricCard(
                      theme: theme,
                      isDark: isDark,
                      label: WorkforceStrings.checkoutPending,
                      value: '$pendingCheckout',
                      icon: Icons.logout_rounded,
                      color: Colors.indigo,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Text(
                  WorkforceStrings.attendanceControlReviewSubModules,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 10),

                _navTile(
                  context: context,
                  theme: theme,
                  isDark: isDark,
                  title: WorkforceStrings.attendanceDetailsCorrections,
                  screenId: AppStrings.screenIdSafety010,
                  subtitle: '$pendingCorrections corrections awaiting supervisor approval',
                  badgeCount: pendingCorrections,
                  icon: Icons.edit_calendar_rounded,
                  color: Colors.teal,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const AttendanceCorrectionScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),

                _navTile(
                  context: context,
                  theme: theme,
                  isDark: isDark,
                  title: WorkforceStrings.automaticCheckoutMonitoring,
                  screenId: AppStrings.screenIdSafety011,
                  subtitle: WorkforceStrings.scheduledShifts5Pm9Pm12Am6AmRules,
                  badgeCount: pendingCheckout,
                  icon: Icons.departure_board_rounded,
                  color: Colors.indigo,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const AutoCheckoutMonitoringScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),

                _navTile(
                  context: context,
                  theme: theme,
                  isDark: isDark,
                  title: WorkforceStrings.txt7DayTvtAbsenceWatch,
                  screenId: 'SAFETY-012',
                  subtitle: '${state.sevenDayAbsenceList.length} workers exceeding consecutive absence limit',
                  badgeCount: state.sevenDayAbsenceList.length,
                  icon: Icons.person_off_rounded,
                  color: AppPalette.danger,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const SevenDayAbsenceScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),

                _navTile(
                  context: context,
                  theme: theme,
                  isDark: isDark,
                  title: WorkforceStrings.geofenceExceptionsRadius,
                  screenId: AppStrings.screenIdSafety013,
                  subtitle: '$pendingGeofence off-site attendance requests awaiting PI',
                  badgeCount: pendingGeofence,
                  icon: Icons.location_off_rounded,
                  color: Colors.deepPurple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const GeofenceExceptionScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const QrAttendanceScannerScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                        label: const Text(WorkforceStrings.btnScanQrTvt),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const ManualAttendanceScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_note_rounded, size: 16),
                        label: const Text(WorkforceStrings.btnManualEntry),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _metricCard({
    required ThemeData theme,
    required bool isDark,
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _navTile({
    required BuildContext context,
    required ThemeData theme,
    required bool isDark,
    required String title,
    required String screenId,
    required String subtitle,
    required int badgeCount,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          screenId,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (badgeCount > 0) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 13, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
