import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/labour_re_onboarding_screen.dart';

class SevenDayAbsenceScreen extends StatelessWidget {
  const SevenDayAbsenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.sevenDayAbsenceWatch),
        centerTitle: true,
      ),
      body: SafeArea(
        child: BlocBuilder<WorkforceBloc, WorkforceState>(
          builder: (context, state) {
            final list = state.sevenDayAbsenceList;

            return ListView(
              padding: context.pAll(4.0),
              children: [

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppPalette.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppPalette.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppPalette.danger, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              WorkforceStrings.automatic7DayTvtAbsenceRule,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppPalette.danger,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              WorkforceStrings.labourMissingTvtAttendanceFor7Consecutiv,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.75),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Workers Requiring Review (${list.length})',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),

                if (list.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 48,
                            color: AppPalette.success.withValues(alpha: 0.7),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            WorkforceStrings.noWorkersCurrentlyExceeding7DayAbsenceTh,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...list.map((labour) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppPalette.danger.withValues(alpha: 0.3),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withValues(alpha: isDark ? 0.2 : 0.04),
                            blurRadius: 8,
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
                                backgroundColor: AppPalette.danger
                                    .withValues(alpha: 0.15),
                                child: Text(
                                  labour.name[0],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppPalette.danger,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      labour.name,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'ID: ${labour.id} • ${labour.skillCategory}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color:
                                      AppPalette.danger.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${labour.consecutiveAbsences} Days Absent',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppPalette.danger,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 10),

                          _infoRow(WorkforceStrings.contractor, labour.contractor),
                          const SizedBox(height: 4),
                          _infoRow(WorkforceStrings.lastRecordedTvt, labour.lastTvTDate),
                          const SizedBox(height: 4),
                          _infoRow(WorkforceStrings.assignedSite, labour.site),
                          const SizedBox(height: 4),
                          _infoRow(
                              'Responsible PI', 'P. K. Verma (Project In-charge)'),

                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Alert sent to PI & Safety Manager for ${labour.name}',
                                        ),
                                        backgroundColor: AppPalette.info,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.notifications_active_outlined,
                                      size: 14),
                                  label: const Text(WorkforceStrings.btnNotifyPi,
                                      style: TextStyle(fontSize: 11.5)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) => LabourReonboardingScreen(
                                            labour: labour),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.replay_rounded,
                                      size: 14),
                                  label: const Text(WorkforceStrings.btnReOnboard,
                                      style: TextStyle(fontSize: 11.5)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
