import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:sarjan_construction/features/leave/presentation/screens/leave_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_inspection_home_screen.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/constants/safety_dashboard_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_filter.dart';
// Temporarily hidden: SOS alert button is disabled for now.
// import 'package:sarjan_construction/features/safety_dashboard/presentation/widgets/emergency_alert_dialog.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/widgets/quick_action_dialogs.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_register_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/report_hazard_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/create_contractor_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/new_labour_registration_screen.dart';

class QuickActionsSection extends StatelessWidget {
  final AuthUser user;
  final SafetyFilterState filter;

  const QuickActionsSection({
    super.key,
    required this.user,
    required this.filter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final access = AccessController(user.toAccessContext());
    bool canDo(List<String> opKeys, [List<String> permKeys = const []]) {
      if (!access.isLoaded) return true;
      for (final k in opKeys) {
        if (access.hasOperation(k)) return true;
      }
      for (final p in permKeys) {
        if (user.hasPermission(p)) return true;
      }
      return false;
    }

    final actions = <_ActionItem>[
      if (canDo([OperationKeys.labourRecordCreate]))
        _ActionItem(
          title: SafetyDashboardStrings.registerLabour,
          icon: Icons.person_add_alt_1_rounded,
          color: const Color(0xFF2563EB),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NewLabourRegistrationScreen(),
              ),
            );
          },
        ),
      if (canDo(
        [OperationKeys.selfAttendancePunch, OperationKeys.labourAttendanceMark],
        ['ATTENDANCE_RECORD'],
      ))
        _ActionItem(
          title: SafetyDashboardStrings.markAttendance,
          icon: Icons.fingerprint_rounded,
          color: AppPalette.success,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AttendanceScreen(),
              ),
            );
          },
        ),
      if (canDo([OperationKeys.selfLeaveRequest], ['LEAVE_APPLY']))
        _ActionItem(
          title: SafetyDashboardStrings.applyLeave,
          icon: Icons.event_busy_rounded,
          color: const Color(0xFF0284C7),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LeaveScreen(),
              ),
            );
          },
        ),
      if (canDo(
        [OperationKeys.documentUpload, OperationKeys.documentRead],
        ['DOCUMENT_UPLOAD', 'DOCUMENT_READ'],
      ))
        _ActionItem(
          title: SafetyDashboardStrings.uploadDocument,
          icon: Icons.upload_file_rounded,
          color: const Color(0xFF059669),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const DocumentRegisterScreen(),
              ),
            );
          },
        ),
      if (canDo([OperationKeys.labourQrScan]))
        _ActionItem(
          title: SafetyDashboardStrings.scanLabourQr,
          icon: Icons.qr_code_scanner_rounded,
          color: const Color(0xFF7C3AED),
          onTap: () {
            QuickActionDialogs.showQrScanSimulator(context);
          },
        ),
      if (canDo(
        [OperationKeys.safetyHazardReport],
        ['SAFETY_HAZARD_READ'],
      ))
        _ActionItem(
          title: SafetyDashboardStrings.reportHazard,
          icon: Icons.warning_amber_rounded,
          color: Colors.deepOrange,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ReportHazardScreen(),
              ),
            );
          },
        ),
      if (canDo([
        OperationKeys.labourContractorManage,
        OperationKeys.labourContractorLink,
      ]))
        _ActionItem(
          title: SafetyDashboardStrings.createContractor,
          icon: Icons.business_center_rounded,
          color: const Color(0xFFB45309),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CreateContractorScreen(),
              ),
            );
          },
        ),
      _ActionItem(
        title: SafetyDashboardStrings.machineryInspection,
        icon: Icons.precision_manufacturing_rounded,
        color: const Color(0xFF4F46E5),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const MachineryInspectionHomeScreen(),
            ),
          );
        },
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                SafetyDashboardStrings.quickActions,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              // Temporarily hidden: SOS alert button is disabled for now.
              // InkWell(
              //   onTap: () {
              //     showDialog<void>(
              //       context: context,
              //       builder: (_) => EmergencyAlertDialog(
              //         projectName: filter.project,
              //         siteName: filter.site,
              //       ),
              //     );
              //   },
              //   borderRadius: BorderRadius.circular(20),
              //   child: Container(
              //     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              //     decoration: BoxDecoration(
              //       color: AppPalette.danger.withValues(alpha: 0.15),
              //       borderRadius: BorderRadius.circular(20),
              //       border: Border.all(
              //         color: AppPalette.danger.withValues(alpha: 0.4),
              //       ),
              //     ),
              //     child: const Row(
              //       mainAxisSize: MainAxisSize.min,
              //       children: [
              //         Icon(Icons.warning_rounded, color: AppPalette.danger, size: 14),
              //         SizedBox(width: 4),
              //         Text(
              //           SafetyDashboardStrings.raiseSosAlert,
              //           style: TextStyle(
              //             fontSize: 11,
              //             fontWeight: FontWeight.w800,
              //             color: AppPalette.danger,
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 5,
              mainAxisSpacing: 5,
              childAspectRatio: 1.0,
            ),
            itemBuilder: (context, index) {
              final item = actions[index];

              return InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: item.color.withValues(alpha: 0.25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: isDark ? 0.15 : 0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.icon,
                          size: 20,
                          color: item.color,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ActionItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
