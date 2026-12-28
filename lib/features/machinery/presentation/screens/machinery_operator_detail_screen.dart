import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/errors/failures.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_form_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_booking_action_sheets.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class MachineryOperatorDetailScreen extends StatefulWidget {
  final String employeeId;
  final MachineryOperatorRecord? initialOperator;

  const MachineryOperatorDetailScreen({
    super.key,
    required this.employeeId,
    this.initialOperator,
  });

  @override
  State<MachineryOperatorDetailScreen> createState() =>
      _MachineryOperatorDetailScreenState();
}

class _MachineryOperatorDetailScreenState
    extends State<MachineryOperatorDetailScreen> {
  final _repo = ServiceLocator.instance.get<MachineryOperatorRepository>();

  bool _loading = true;
  bool _acting = false;
  String? _error;
  MachineryOperatorRecord? _operator;
  List<MachineryOperatorHistoryEvent> _history = const [];

  @override
  void initState() {
    super.initState();
    _operator = widget.initialOperator;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final results = await Future.wait([
      _repo.getOperatorDetail(widget.employeeId),
      _repo.getOperatorHistory(widget.employeeId),
    ]);
    if (!mounted) return;
    final detailRes = results[0] as dynamic;
    final historyRes = results[1] as dynamic;

    setState(() {
      detailRes.fold(
        (Failure failure) => _error = failure.message,
        (MachineryOperatorRecord op) => _operator = op,
      );
      historyRes.fold(
        (_) {},
        (List<MachineryOperatorHistoryEvent> events) => _history = events,
      );
      _loading = false;
    });
  }

  Future<void> _editOperator() async {
    final op = _operator;
    if (op == null) return;
    final updated = await Navigator.push<MachineryOperatorRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => MachineryOperatorFormScreen(existingOperator: op),
      ),
    );
    if (updated != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Operator profile updated'),
          backgroundColor: AppPalette.success,
        ),
      );
      await _loadData();
    }
  }

  Future<void> _toggleEligibility() async {
    final op = _operator;
    if (op == null) return;
    final target = op.eligibility == OperatorEligibilityStatus.active
        ? 'INACTIVE'
        : 'ACTIVE';
    final reason = await showMinLengthReasonSheet(
      context,
      title: target == 'INACTIVE' ? 'Deactivate Operator' : 'Activate Operator',
      label: 'Reason (min 10 chars)',
      hint: 'Provide reason for changing operator eligibility...',
      confirmLabel: target == 'INACTIVE' ? 'Deactivate' : 'Activate',
      confirmColor:
          target == 'INACTIVE' ? AppPalette.danger : AppPalette.success,
    );
    if (reason == null || !mounted) return;

    setState(() => _acting = true);
    final res = await _repo.setOperatorEligibility(
      op.employeeId,
      eligibility: target,
      reason: reason,
      expectedVersion: op.version,
    );
    if (!mounted) return;
    setState(() => _acting = false);
    res.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.message),
          backgroundColor: AppPalette.danger,
        ),
      ),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Operator marked $target'),
            backgroundColor: AppPalette.success,
          ),
        );
        _loadData();
      },
    );
  }

  String _formatLabel(String raw) {
    final words = raw
        .trim()
        .replaceAll('_', ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty);
    return words
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final op = _operator;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          op?.displayName ?? 'Operator Details',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _loadData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading && op == null
          ? const Center(child: CircularProgressIndicator())
          : op == null
              ? Center(
                  child: CommonEmptyState(
                    icon: Icons.badge_outlined,
                    title: 'Operator Not Found',
                    message: _error ?? 'Unable to load operator details.',
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w(4),
                      vertical: 12,
                    ),
                    children: [
                      if (_loading || _acting)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 10),
                          child: LinearProgressIndicator(minHeight: 2),
                        ),
                      _buildHeaderCard(context, op, isDark),
                      const SizedBox(height: 16),
                      const AppSectionHeader(
                        title: 'Operator Profile',
                        badge: 'Details',
                      ),
                      const SizedBox(height: 8),
                      _buildInfoCard(
                        context,
                        children: [
                          if (op.employeeCode != null &&
                              op.employeeCode!.isNotEmpty)
                            _buildInfoRow('Employee Code', op.employeeCode!,
                                isBold: true),
                          _buildInfoRow('Eligibility', op.eligibility.label,
                              isBold: true),
                          if (op.designation != null &&
                              op.designation!.isNotEmpty)
                            _buildInfoRow('Designation', op.designation!),
                          if (op.contactPhone != null &&
                              op.contactPhone!.isNotEmpty)
                            _buildInfoRow('Phone', op.contactPhone!),
                          if (op.contactEmail != null &&
                              op.contactEmail!.isNotEmpty)
                            _buildInfoRow('Email', op.contactEmail!),
                          if (op.dateOfBirth != null &&
                              op.dateOfBirth!.isNotEmpty)
                            _buildInfoRow(
                              'Date of Birth',
                              op.dateOfBirth!.split('T').first,
                            ),
                          if (op.experienceStartDate != null &&
                              op.experienceStartDate!.isNotEmpty)
                            _buildInfoRow(
                              'Experience Since',
                              op.experienceStartDate!.split('T').first,
                            ),
                          if (op.currentAddress != null &&
                              op.currentAddress!.isNotEmpty)
                            _buildInfoRow('Current Address', op.currentAddress!),
                          if (op.permanentAddress != null &&
                              op.permanentAddress!.isNotEmpty)
                            _buildInfoRow(
                                'Permanent Address', op.permanentAddress!),
                          if (op.notes != null && op.notes!.isNotEmpty)
                            _buildInfoRow('Notes', op.notes!),
                        ],
                      ),
                      if (op.suspensions.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        AppSectionHeader(
                          title: 'Site Suspensions',
                          badge: '${op.suspensions.length}',
                        ),
                        const SizedBox(height: 8),
                        ...op.suspensions.map(
                          (s) => _buildInfoCard(
                            context,
                            children: [
                              _buildInfoRow(
                                'Site',
                                s.siteName ?? s.siteId ?? 'Unknown',
                                isBold: true,
                              ),
                              _buildInfoRow(
                                'Status',
                                s.isActive ? 'Suspended' : 'Lifted',
                              ),
                              if (s.reason != null && s.reason!.isNotEmpty)
                                _buildInfoRow('Reason', s.reason!),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text: 'Edit Profile',
                              icon: Icons.edit_outlined,
                              isOutlined: true,
                              onPressed: _acting ? null : _editOperator,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppButton(
                              text: op.eligibility ==
                                      OperatorEligibilityStatus.active
                                  ? 'Deactivate'
                                  : 'Activate',
                              icon: op.eligibility ==
                                      OperatorEligibilityStatus.active
                                  ? Icons.block_outlined
                                  : Icons.check_circle_outline,
                              backgroundColor: op.eligibility ==
                                      OperatorEligibilityStatus.active
                                  ? AppPalette.danger
                                  : AppPalette.success,
                              isLoading: _acting,
                              onPressed: _acting ? null : _toggleEligibility,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AppSectionHeader(
                        title: 'Assignment & History',
                        badge: '${_history.length}',
                      ),
                      const SizedBox(height: 8),
                      if (_history.isEmpty)
                        _buildInfoCard(
                          context,
                          children: const [
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                'No operator history recorded.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        ..._history.map(
                          (ev) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color:
                                  isDark ? const Color(0xFF1E293B) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark
                                    ? Colors.white12
                                    : Colors.grey.withValues(alpha: 0.15),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.history_rounded,
                                  size: 18,
                                  color: Colors.blueGrey,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _formatLabel(ev.eventType),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (ev.message != null &&
                                          ev.message!.isNotEmpty)
                                        Text(
                                          ev.message!,
                                          style: const TextStyle(fontSize: 11.5),
                                        ),
                                      Text(
                                        [
                                          if (ev.actorName != null)
                                            ev.actorName!,
                                          if (ev.createdAt.isNotEmpty)
                                            ev.createdAt.split('T').first,
                                        ].join(' • '),
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderCard(
    BuildContext context,
    MachineryOperatorRecord op,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final isActive = op.eligibility == OperatorEligibilityStatus.active;
    final badgeColor = isActive ? AppPalette.success : AppPalette.danger;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary
              .withValues(alpha: isDark ? 0.35 : 0.25),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          MachineryImageThumbnail(
            imagePath: op.profilePhotoUrl ?? '',
            width: 64,
            height: 64,
            borderRadius: BorderRadius.circular(14),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    op.eligibility.label,
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  op.displayName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (op.employeeCode != null || op.designation != null)
                  Text(
                    [
                      if (op.employeeCode != null) op.employeeCode!,
                      if (op.designation != null) op.designation!,
                    ].join(' • '),
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
