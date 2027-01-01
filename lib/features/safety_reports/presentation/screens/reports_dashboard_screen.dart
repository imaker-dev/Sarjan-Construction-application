import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety_reports/presentation/screens/report_filters_screen.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';

class ReportsDashboardScreen extends StatelessWidget {
  const ReportsDashboardScreen({super.key});

  final List<Map<String, dynamic>> _reportCategories = const [
    {
      'title': 'Labour Attendance & TVT Compliance',
      'icon': Icons.fingerprint_rounded,
      'stats': '96.2% Present • 281 Active Workers',
      'trend': '+1.4% vs last week',
      'color': AppPalette.success,
    },
    {
      'title': 'Safety Induction & Training Records',
      'icon': Icons.school_rounded,
      'stats': '100% Onboarding Certified • 3 TBTs Today',
      'trend': 'Zero non-inducted site entries',
      'color': AppPalette.info,
    },
    {
      'title': 'Hazard Identification & Resolution (CAPA)',
      'icon': Icons.warning_amber_rounded,
      'stats': '14 Resolved • 2 Pending Final Verification',
      'trend': '92% 24h turnaround',
      'color': AppPalette.warning,
    },
    {
      'title': 'Safety Incident & Near-Miss Log',
      'icon': Icons.healing_rounded,
      'stats': '0 LTI (Lost Time Injury) • 1 First-Aid Logged',
      'trend': '145 Safe Days Achieved',
      'color': Color(0xFF8B5CF6),
    },
    {
      'title': 'Site Safety Inspections & Audits',
      'icon': Icons.fact_check_rounded,
      'stats': '12 Completed this month • 94.8% Score',
      'trend': '2 Audits Scheduled',
      'color': Color(0xFF06B6D4),
    },
    {
      'title': 'Permit to Work (PTW) Compliance',
      'icon': Icons.assignment_turned_in_rounded,
      'stats': '8 Active Permits • 2 Closed Today',
      'trend': '100% Authorized before work',
      'color': Color(0xFFEC4899),
    },
    {
      'title': 'Equipment Safety & Calibration',
      'icon': Icons.precision_manufacturing_rounded,
      'stats': '3 Assets Certified • 1 Inspection Due',
      'trend': 'Third-party certs unexpired',
      'color': Color(0xFF6366F1),
    },
    {
      'title': 'Contractor Safety Scorecards',
      'icon': Icons.handshake_rounded,
      'stats': '3 Contractors Tracked • 94% Avg Compliance',
      'trend': 'ESI/WC policies valid',
      'color': Color(0xFF14B8A6),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.safetyReportsAndAnalytics),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            tooltip: AppStrings.filter,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ReportFiltersScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ReportFiltersScreen()),
          );
        },
        icon: const Icon(Icons.download_rounded),
        label: const Text(AppStrings.exportPdfExcel),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          AppStrings.safetyAnalyticsCode,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 28),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.safetyPerformanceHeading,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.safetyPerformanceDesc,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Text(
            AppStrings.officialDepartmentReports,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          ..._reportCategories.map((cat) {
            final color = cat['color'] as Color;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Icon(cat['icon'] as IconData, color: color),
                ),
                title: Text(
                  cat['title'] as String,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Text(
                      cat['stats'] as String,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    Text(
                      cat['trend'] as String,
                      style: theme.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReportFiltersScreen(initialCategory: cat['title'] as String),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}
