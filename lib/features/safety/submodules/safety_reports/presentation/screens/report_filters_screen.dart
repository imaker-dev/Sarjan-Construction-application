import 'package:sarjan_construction/features/safety/submodules/safety_reports/presentation/constants/safety_reports_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';

class ReportFiltersScreen extends StatefulWidget {
  final String? initialCategory;

  const ReportFiltersScreen({
    super.key,
    this.initialCategory,
  });

  @override
  State<ReportFiltersScreen> createState() => _ReportFiltersScreenState();
}

class _ReportFiltersScreenState extends State<ReportFiltersScreen> {
  late String _category;
  String _project = 'Sarjan Heights Phase 2';
  String _department = 'All Departments';
  String _format = 'Executive Summary PDF';
  String _period = 'Last 30 Days';

  final List<String> _categories = [
    'Labour Attendance & TVT Compliance',
    'Safety Induction & Training Records',
    'Hazard Identification & Resolution (CAPA)',
    'Safety Incident & Near-Miss Log',
    'Site Safety Inspections & Audits',
    'Permit to Work (PTW) Compliance',
    'Equipment Safety & Calibration',
    'Contractor Safety Scorecards',
  ];

  final List<String> _formats = [
    'Executive Summary PDF',
    'Detailed Audit Trail PDF',
    'Raw Excel Spreadsheet (.xlsx)',
    'Standard CSV Export',
  ];

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory ?? _categories[0];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.generateSafetyReport),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppStrings.reportFiltersCode,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: AppStrings.reportCategory, prefixIcon: Icon(Icons.category_rounded)),
            items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: theme.textTheme.bodyMedium))).toList(),
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
          ),

          const SizedBox(height: 12),

          TextFormField(
            initialValue: _project,
            decoration: const InputDecoration(labelText: AppStrings.projectOrSite, prefixIcon: Icon(Icons.business_rounded)),
            onChanged: (v) => _project = v,
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            initialValue: _department,
            decoration: const InputDecoration(labelText: AppStrings.department, prefixIcon: Icon(Icons.corporate_fare_rounded)),
            items: ['All Departments', 'Civil & Structural', 'Safety & Environment', 'Plant & Machinery', 'Electrical & MEP'].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
            onChanged: (v) {
              if (v != null) setState(() => _department = v);
            },
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            initialValue: _period,
            decoration: const InputDecoration(labelText: AppStrings.timePeriod, prefixIcon: Icon(Icons.date_range_rounded)),
            items: ['Today', 'Last 7 Days', 'Last 30 Days', 'Quarter-to-Date', 'Year-to-Date'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
            onChanged: (v) {
              if (v != null) setState(() => _period = v);
            },
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            initialValue: _format,
            decoration: const InputDecoration(labelText: AppStrings.reportFormat, prefixIcon: Icon(Icons.picture_as_pdf_rounded)),
            items: _formats.map((f) => DropdownMenuItem(value: f, child: Text(f, style: theme.textTheme.bodyMedium))).toList(),
            onChanged: (v) {
              if (v != null) setState(() => _format = v);
            },
          ),

          const SizedBox(height: 24),

          AppButton(
            text: AppStrings.generateAndDownload,
            icon: Icons.file_download_outlined,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${AppStrings.reportGeneratedSuccess} ($_category in $_format).'),
                  backgroundColor: AppPalette.success,
                ),
              );
              Navigator.of(context).pop();
            },
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(SafetyReportsStrings.reportLinkSharedWithSiteEngineerAndProje)),
              );
            },
            icon: const Icon(Icons.share_outlined),
            label: const Text(SafetyReportsStrings.shareWithPiSiteManagement),
          ),
        ],
      ),
    );
  }
}
