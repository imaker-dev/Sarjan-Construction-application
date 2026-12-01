import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_exception_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';

class AutoCheckoutMonitoringScreen extends StatefulWidget {
  const AutoCheckoutMonitoringScreen({super.key});

  @override
  State<AutoCheckoutMonitoringScreen> createState() =>
      _AutoCheckoutMonitoringScreenState();
}

class _AutoCheckoutMonitoringScreenState
    extends State<AutoCheckoutMonitoringScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
                    AppStrings.autoCheckoutMonitoringTitle,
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
                    AppStrings.screenIdSafety011,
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
            const Text(
              WorkforceStrings.automatedShiftCloseExceptionDetection,
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: WorkforceStrings.runBatchCheckout,
            onPressed: () {
              context
                  .read<WorkforceBloc>()
                  .add(const TriggerAutoCheckoutEvent());
            },
          ),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<WorkforceBloc, WorkforceState>(
          listener: (context, state) {
            if (state.successMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.successMessage!),
                  backgroundColor: AppPalette.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              context
                  .read<WorkforceBloc>()
                  .add(const ClearWorkforceMessagesEvent());
            }
          },
          builder: (context, state) {
            final allRecords = state.autoCheckoutRecords;
            final filtered = allRecords.where((r) {
              if (_selectedFilter == 'Pending') {
                return r.status == AutoCheckoutStatus.pending;
              }
              if (_selectedFilter == 'Checked-Out') {
                return r.status == AutoCheckoutStatus.checkedOut;
              }
              if (_selectedFilter == 'Exceptions') {
                return r.status == AutoCheckoutStatus.exception;
              }
              return true;
            }).toList();

            final checkedOutCount = allRecords
                .where((r) => r.status == AutoCheckoutStatus.checkedOut)
                .length;
            final pendingCount = allRecords
                .where((r) => r.status == AutoCheckoutStatus.pending)
                .length;
            final exceptionCount = allRecords
                .where((r) => r.status == AutoCheckoutStatus.exception)
                .length;

            return ListView(
              padding: context.pAll(4.0),
              children: [

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: isDark ? 0.2 : 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.schedule_send_rounded,
                              size: 18, color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          const Text(
                            WorkforceStrings.automaticCheckoutScheduleRules,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        WorkforceStrings.systemAutomaticallyRecordsCheckoutWhenSi,
                        style: TextStyle(fontSize: 11.5, color: Colors.grey),
                      ),
                      const SizedBox(height: 10),
                      _ruleRow('Morning Session', 'Auto-checkout at 05:00 PM'),
                      _ruleRow('After 05:00 PM Session', 'Auto-checkout at 09:00 PM'),
                      _ruleRow('After 09:00 PM Session', 'Auto-checkout at 12:00 AM (Midnight)'),
                      _ruleRow('After 12:00 AM Session', 'Auto-checkout at 06:00 AM (Dawn)'),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    _metricChip('All (${allRecords.length})', 'All',
                        theme.colorScheme.primary),
                    const SizedBox(width: 6),
                    _metricChip('Checked-out ($checkedOutCount)', 'Checked-Out',
                        AppPalette.success),
                    const SizedBox(width: 6),
                    _metricChip('Pending ($pendingCount)', 'Pending',
                        AppPalette.warning),
                    const SizedBox(width: 6),
                    _metricChip('Exceptions ($exceptionCount)', 'Exceptions',
                        AppPalette.danger),
                  ],
                ),

                const SizedBox(height: 14),

                if (filtered.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.departure_board_rounded,
                              size: 48,
                              color: Colors.grey.withValues(alpha: 0.4)),
                          const SizedBox(height: 10),
                          const Text(WorkforceStrings.noRecordsMatchFilter,
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey)),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map((record) {
                    final statusColor =
                        record.status == AutoCheckoutStatus.checkedOut
                            ? AppPalette.success
                            : (record.status == AutoCheckoutStatus.exception
                                ? AppPalette.danger
                                : AppPalette.warning);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color:
                            isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.25),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withValues(alpha: isDark ? 0.2 : 0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor:
                                    theme.colorScheme.primary.withValues(alpha: 0.1),
                                child: Text(
                                  record.labourName[0],
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      record.labourName,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${record.labourId} • ${record.contractor}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.65),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  record.status.label.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),
                          const Divider(height: 1),
                          const SizedBox(height: 8),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Check-in: ${record.checkInTime}',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500)),
                              Text(
                                'Scheduled Closes: ${record.expectedCheckoutTime}',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary),
                              ),
                            ],
                          ),
                          if (record.actualCheckoutTime != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              'Auto-checkout executed: ${record.actualCheckoutTime}',
                              style: const TextStyle(
                                  fontSize: 11, color: AppPalette.success),
                            ),
                          ],
                          if (record.exceptionReason != null) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppPalette.danger.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      size: 14, color: AppPalette.danger),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      record.exceptionReason!,
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: AppPalette.danger),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),

                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: () {
                    context
                        .read<WorkforceBloc>()
                        .add(const TriggerAutoCheckoutEvent());
                  },
                  icon: const Icon(Icons.bolt_rounded, size: 16),
                  label: const Text(WorkforceStrings.simulateAutoCheckout),
                ),

                const SizedBox(height: 30),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _ruleRow(String session, String rule) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        children: [
          const Icon(Icons.arrow_right_rounded, size: 16, color: Colors.grey),
          Text('$session: ',
              style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(rule,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Widget _metricChip(String label, String value, Color color) {
    final isSelected = _selectedFilter == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedFilter = value),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}
