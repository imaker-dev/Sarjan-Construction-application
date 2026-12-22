import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/profile_screen.dart';
import 'package:sarjan_construction/features/home/presentation/constants/home_strings.dart';
import 'package:sarjan_construction/features/leave/domain/repositories/leave_repository.dart';
import 'package:sarjan_construction/features/leave/presentation/screens/leave_screen.dart';

class AppUserDrawer extends StatelessWidget {
  const AppUserDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.select((AuthBloc b) => b.state.user) ??
        const AuthUser.empty();

    AttendanceRepository? attendanceRepo;
    try {
      attendanceRepo = context.read<AttendanceRepository>();
    } catch (_) {
      attendanceRepo = null;
    }

    LeaveRepository? leaveRepo;
    try {
      leaveRepo = context.read<LeaveRepository>();
    } catch (_) {
      leaveRepo = null;
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                border: Border(
                  bottom: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.16),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: theme.colorScheme.primary,
                        child: Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (user.functionalRoleKey != null &&
                          user.functionalRoleKey!.isNotEmpty)
                        AppStatusChip(
                          label: user.functionalRoleKey!,
                          color: theme.colorScheme.primary,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.designation ?? user.roleName ?? user.role,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (user.employeeCode != null &&
                      user.employeeCode!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      user.employeeCode!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(
                Icons.person_outline_rounded,
                color: theme.colorScheme.primary,
              ),
              title: const Text(
                HomeStrings.drawerProfile,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(HomeStrings.drawerProfileSubtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ProfileScreen(),
                  ),
                );
              },
            ),
            if (attendanceRepo != null)
              ListTile(
                leading: Icon(
                  Icons.access_time_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: const Text(
                  HomeStrings.drawerAttendance,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(HomeStrings.drawerAttendanceSubtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AttendanceScreen(),
                    ),
                  );
                },
              ),
            if (leaveRepo != null)
              ListTile(
                leading: Icon(
                  Icons.event_note_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: const Text(
                  HomeStrings.drawerLeave,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(HomeStrings.drawerLeaveSubtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LeaveScreen(),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
