import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/leave/domain/repositories/leave_repository.dart';
import 'package:sarjan_construction/features/leave/presentation/screens/leave_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/completion_review_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_inbox_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_details_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_register_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_report_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_task_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machine_health_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_availability_home_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_inspection_home_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_request_detail_screen.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_register_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_details_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_register_screen.dart';
import 'package:sarjan_construction/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:sarjan_construction/features/tvt/domain/models/tvt_models.dart';
import 'package:sarjan_construction/features/tvt/presentation/screens/tvt_session_detail_screen.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/contractor_details_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/contractors_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/labour_details_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/workforce_screen.dart';

class NotificationNavigator {
  const NotificationNavigator._();

  static void openFromNotification(BuildContext context, AppNotification item) {
    final navigator = Navigator.of(context);
    openFromPayload(
      navigator: navigator,
      eventType: item.eventType,
      resourceType: item.resourceType,
      resourceId: item.resourceId,
      title: item.title,
      body: item.body,
    );
  }

  static void openFromPayload({
    required NavigatorState navigator,
    required String eventType,
    String? resourceType,
    String? resourceId,
    String? title,
    String? body,
    bool hasLeaveRepository = true,
  }) {
    final rType = (resourceType ?? '').trim().toUpperCase();
    final eType = eventType.trim().toUpperCase();
    final rId = (resourceId ?? '').trim();

    // 1. Safety Hazards
    if (rType == 'SAFETY_HAZARD' || eType.startsWith('SAFETY_HAZARD_')) {
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => rId.isNotEmpty
              ? HazardDetailsScreen(hazardId: rId)
              : const HazardRegisterScreen(),
        ),
      );
      return;
    }

    // 2. Scheduled TVT Session
    if (rType == 'SAFETY_TVT_SESSION' || eType == 'TVT_SESSION_REMINDER') {
      if (rId.isNotEmpty) {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => TvtSessionDetailScreen(
              initialSession: ScheduledTvtSession(
                id: rId,
                title: (title != null && title.isNotEmpty)
                    ? title
                    : 'TVT Session',
              ),
            ),
          ),
        );
      } else {
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const WorkforceScreen()),
        );
      }
      return;
    }

    // 3. TVT Reminder
    if (rType == 'TVT_REMINDER' || eType == 'TVT_REMINDER_DUE') {
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const WorkforceScreen()),
      );
      return;
    }

    // 4. Labour Onboarding Reminder (EMPLOYEE)
    if (rType == 'EMPLOYEE' || eType == 'LABOUR_ONBOARDING_REMINDER') {
      if (rId.isNotEmpty) {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => LabourDetailsScreen(
              labour: Labour(
                id: rId,
                name: (title != null && title.isNotEmpty) ? title : 'Worker',
                contractor: '',
                project: '',
                site: '',
                department: '',
                skillCategory: '',
                skillLevel: '',
                jobRole: '',
                mobileNumber: '',
                joiningDate: '',
                assignedSupervisor: '',
              ),
            ),
          ),
        );
      } else {
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const WorkforceScreen()),
        );
      }
      return;
    }

    // 5. Contractor Onboarding Reminder (CONTRACTOR)
    if (rType == 'CONTRACTOR' || eType == 'CONTRACTOR_ONBOARDING_REMINDER') {
      if (rId.isNotEmpty) {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => ContractorDetailsScreen(
              contractor: LabourContractor(
                id: rId,
                code: '',
                name: (title != null && title.isNotEmpty)
                    ? title
                    : 'Contractor',
                type: 'CONTRACTOR',
              ),
            ),
          ),
        );
      } else {
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const ContractorsScreen()),
        );
      }
      return;
    }

    // 6. Onboarding Daily Digest (SITE)
    if (rType == 'SITE' || eType == 'ONBOARDING_DAILY_DIGEST') {
      try {
        navigator.context.read<WorkforceBloc>().add(
          const FilterLabourEvent(onlyIncomplete: true),
        );
      } catch (_) {}
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const WorkforceScreen()),
      );
      return;
    }

    // 7. Leave Requests
    if (rType == 'LEAVE_REQUEST' || eType.startsWith('LEAVE_REQUEST_')) {
      var canOpenLeave = hasLeaveRepository;
      if (canOpenLeave) {
        try {
          navigator.context.read<LeaveRepository>();
        } catch (_) {
          canOpenLeave = false;
        }
      }
      if (canOpenLeave) {
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const LeaveScreen()),
        );
        return;
      }
    }

    // 8. Documents
    if (rType == 'DOCUMENT' ||
        eType == 'DOCUMENT_APPROVED' ||
        eType == 'DOCUMENT_REJECTED') {
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const DocumentRegisterScreen()),
      );
      return;
    }

    // 9. Machinery Inspections, Damage & Holds
    if (rType == 'MACHINE_INSPECTION_TASK' ||
        eType.startsWith('MACHINE_INSPECTION_TASK_') ||
        eType == 'MACHINE_INSPECTION_ESCALATED' ||
        eType == 'MACHINE_INSPECTION_DUE_SOON' ||
        eType == 'MACHINE_INSPECTION_OVERDUE') {
      if (rId.isNotEmpty) {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => InspectionTaskDetailScreen(taskId: rId),
          ),
        );
      } else {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const MachineryInspectionHomeScreen(),
          ),
        );
      }
      return;
    }

    if (rType == 'MACHINE_HEALTH_REPORT' ||
        eType.startsWith('MACHINE_INSPECTION_REPORT_')) {
      if (rId.isNotEmpty) {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => InspectionReportDetailScreen(reportId: rId),
          ),
        );
      } else {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const MachineryInspectionHomeScreen(initialTab: 1),
          ),
        );
      }
      return;
    }

    if (eType.startsWith('MACHINE_DAMAGE_') ||
        eType == 'MACHINE_SAFETY_HOLD_APPLIED' ||
        eType == 'MACHINE_SAFETY_HOLD_RELEASED' ||
        eType.startsWith('MACHINE_EXTERNAL_EXAM_') ||
        eType == 'MACHINE_OPERATIONAL_DOCUMENT_EXPIRED') {
      if (rId.isNotEmpty) {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) =>
                MachineHealthDetailScreen(machineId: rId, initialTitle: title),
          ),
        );
      } else {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const MachineryInspectionHomeScreen(initialTab: 2),
          ),
        );
      }
      return;
    }

    if (rType == 'MACHINE_REQUEST' ||
        rType == 'MACHINERY_REQUEST' ||
        eType.startsWith('MACHINE_REQUEST_') ||
        eType.startsWith('MACHINERY_REQUEST_')) {
      final isRequesterSide = eType.contains('CLARIFICATION_REQUIRED') ||
          eType.contains('ALTERNATIVE_PROPOSED') ||
          eType.contains('ACCEPTED') ||
          eType.contains('REJECTED') ||
          eType.contains('ON_HOLD') ||
          eType.contains('RESUMED');
      if (isRequesterSide) {
        if (rId.isNotEmpty) {
          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => MachineryRequestDetailScreen(requestId: rId),
            ),
          );
        } else {
          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => const MachineryAvailabilityHomeScreen(),
            ),
          );
        }
      } else {
        if (rId.isNotEmpty) {
          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => MachineBookingDetailScreen(requestId: rId),
            ),
          );
        } else {
          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => const MachineBookingInboxScreen(),
            ),
          );
        }
      }
      return;
    }

    if (rType == 'MACHINE_ALLOCATION' ||
        rType == 'MACHINERY_ALLOCATION' ||
        rType == 'ALLOCATION' ||
        eType.startsWith('MACHINE_ALLOCATION_') ||
        eType.startsWith('MACHINERY_ALLOCATION_') ||
        eType.startsWith('MACHINERY_COMPLETION_') ||
        eType.startsWith('COMPLETION_REVIEW_') ||
        eType.contains('WORK_REPORT') ||
        eType.contains('COMPLETION_REPORT')) {
      if (rId.isNotEmpty) {
        final isReviewerSide =
            eType.contains('COMPLETION_REPORT_SUBMITTED') ||
            eType.contains('COMPLETION_REVIEW') ||
            eType.contains('EXTENSION_APPROVED') ||
            eType.contains('EXTENSION_REJECTED') ||
            eType.contains('EXTENSION_DECIDED') ||
            eType.contains('WORK_STARTED') ||
            eType.contains('WORK_FINISHED');
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => CompletionReviewScreen(
              allocationId: rId,
              siteId: '',
              isReviewer: isReviewerSide,
              allowDisputeResolve: !isReviewerSide,
            ),
          ),
        );
      } else {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const MachineryAvailabilityHomeScreen(
              initialTab: 2,
            ),
          ),
        );
      }
      return;
    }

    if (rType == 'MACHINE' ||
        rType == 'MACHINERY' ||
        rType.startsWith('MACHINE_') ||
        eType.startsWith('MACHINE_') ||
        eType.startsWith('MACHINERY_')) {
      if (rId.isNotEmpty) {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => MachineDetailsScreen(machineId: rId),
          ),
        );
      } else {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const MachineryRegisterScreen(),
          ),
        );
      }
      return;
    }

    // 10. Approval Tasks
    if (rType == 'APPROVAL_TASK' || eType.startsWith('APPROVAL_TASK_')) {
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const TasksScreen()),
      );
      return;
    }

    // 10. Wallet / Finance / Workflow / Fallback info dialog
    _showNotificationSummaryDialog(
      navigator.context,
      eventType: eventType,
      resourceType: resourceType,
      resourceId: resourceId,
      title: title,
      body: body,
    );
  }

  static void _showNotificationSummaryDialog(
    BuildContext context, {
    required String eventType,
    String? resourceType,
    String? resourceId,
    String? title,
    String? body,
  }) {
    final theme = Theme.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          (title != null && title.isNotEmpty)
              ? title
              : eventType.replaceAll('_', ' '),
          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (body != null && body.isNotEmpty) ...[
              Text(body, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
            ],
            if (resourceType != null && resourceType.isNotEmpty)
              Text(
                'Type: $resourceType',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (resourceId != null && resourceId.isNotEmpty)
              Text(
                'Reference ID: $resourceId',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
