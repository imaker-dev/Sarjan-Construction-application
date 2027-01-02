import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_form_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';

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
  final _onboardingRepo =
      ServiceLocator.instance.get<MachineryOnboardingRepository>();

  bool _isLoading = true;
  bool _isMutating = false;
  String? _error;

  MachineryOperatorRecord? _operator;
  List<MachineryOperatorHistoryEvent> _history = const [];

  bool _isLoadingWork = false;
  String? _workError;
  OperatorWorkSummary? _workSummary;
  List<OperatorWorkHistoryItem> _workHistory = const [];
  late DateTimeRange _workRange;

  @override
  void initState() {
    super.initState();
    _operator = widget.initialOperator;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _workRange = DateTimeRange(
      start: today.subtract(const Duration(days: 6)),
      end: today,
    );
    _loadAll();
  }

  String _formatDateParam(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatMinutes(int minutes) {
    if (minutes <= 0) return '0m';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  String _shortDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(raw.trim())?.toLocal();
    if (dt == null) return raw;
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d $hh:$mm';
  }

  Future<void> _loadAll() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final detailFuture = _repo.getOperatorDetail(widget.employeeId);
    final historyFuture = _repo.getOperatorHistory(widget.employeeId);

    final detailResult = await detailFuture;
    final historyResult = await historyFuture;

    if (!mounted) return;
    detailResult.fold(
      (f) => _error = f.message,
      (op) => _operator = op,
    );
    historyResult.fold(
      (_) {},
      (list) => _history = list,
    );

    setState(() {
      _isLoading = false;
    });

    await _loadWorkData();
  }

  Future<void> _loadWorkData() async {
    setState(() {
      _isLoadingWork = true;
      _workError = null;
    });
    final from = _formatDateParam(_workRange.start);
    final to = _formatDateParam(_workRange.end);

    final summaryFuture = _repo.getWorkSummary(
      widget.employeeId,
      from: from,
      to: to,
    );
    final historyFuture = _repo.getWorkHistory(
      widget.employeeId,
      from: from,
      to: to,
    );

    final summaryResult = await summaryFuture;
    final historyResult = await historyFuture;

    if (!mounted) return;
    summaryResult.fold(
      (f) => _workError = f.message,
      (summary) => _workSummary = summary,
    );
    historyResult.fold(
      (f) => _workError ??= f.message,
      (list) => _workHistory = list,
    );

    setState(() {
      _isLoadingWork = false;
    });
  }

  Future<void> _pickWorkRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDateRange: _workRange,
    );
    if (picked == null || !mounted) return;
    if (picked.duration.inDays > 92) {
      _showSnack(
        'Date range cannot exceed 93 days.',
        isError: true,
      );
      return;
    }
    setState(() {
      _workRange = picked;
    });
    await _loadWorkData();
  }

  Future<void> _openEdit() async {
    final op = _operator;
    if (op == null) return;
    final updated = await Navigator.push<MachineryOperatorRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => MachineryOperatorFormScreen(existingOperator: op),
      ),
    );
    if (updated != null && mounted) {
      await _loadAll();
    }
  }

  Future<void> _toggleEligibility() async {
    final op = _operator;
    if (op == null) return;
    final next = op.eligibility == OperatorEligibilityStatus.active
        ? OperatorEligibilityStatus.inactive
        : OperatorEligibilityStatus.active;
    final isDeactivating = next == OperatorEligibilityStatus.inactive;

    final reason = await AppBottomSheet.show<String>(
      context,
      builder: (_) => _ReasonInputSheet(
        title: isDeactivating ? 'Deactivate Operator' : 'Activate Operator',
        label: 'Reason (minimum 10 characters)',
        hint: 'Explain why eligibility is changing...',
        confirmLabel: isDeactivating ? 'Deactivate' : 'Activate',
        confirmColor: isDeactivating ? Colors.red : Colors.green,
      ),
    );
    if (reason == null || !mounted) return;

    setState(() => _isMutating = true);
    final res = await _repo.setOperatorEligibility(
      op.employeeId,
      eligibility: next.apiValue,
      reason: reason,
      expectedVersion: op.version,
    );
    if (!mounted) return;
    setState(() => _isMutating = false);

    res.fold(
      (f) => _showSnack(f.message, isError: true),
      (updated) {
        setState(() => _operator = updated);
        _showSnack('Eligibility updated to ${updated.eligibility.label}');
        _loadAll();
      },
    );
  }

  Future<void> _openSiteSuspensionSheet({required bool isSuspend}) async {
    final op = _operator;
    if (op == null) return;
    final sitesRes = await _onboardingRepo.listSites();
    if (!mounted) return;

    List<MachineOptionItem> sites = const [];
    String? siteError;
    sitesRes.fold(
      (f) => siteError = f.message,
      (list) => sites = list,
    );
    if (siteError != null) {
      _showSnack(siteError!, isError: true);
      return;
    }
    if (sites.isEmpty) {
      _showSnack('No active sites found.', isError: true);
      return;
    }

    final preferredInitial = !isSuspend && op.suspendedSiteIds.isNotEmpty
        ? op.suspendedSiteIds.first
        : (op.currentEngagement?.siteId ?? sites.first.id);

    final result = await AppBottomSheet.show<({String siteId, String reason})>(
      context,
      builder: (_) => _SiteReasonSheet(
        title: isSuspend ? 'Suspend at Site' : 'Reinstate at Site',
        sites: sites,
        initialSiteId: preferredInitial,
        confirmLabel: isSuspend ? 'Suspend' : 'Reinstate',
        confirmColor: isSuspend ? Colors.deepOrange : Colors.green,
      ),
    );
    if (result == null || !mounted) return;

    setState(() => _isMutating = true);
    if (isSuspend) {
      final res = await _repo.suspendAtSite(
        op.employeeId,
        siteId: result.siteId,
        reason: result.reason,
      );
      if (!mounted) return;
      setState(() => _isMutating = false);
      res.fold(
        (f) => _showSnack(f.message, isError: true),
        (_) {
          _showSnack('Operator suspended at site.');
          _loadAll();
        },
      );
    } else {
      final res = await _repo.reinstateAtSite(
        op.employeeId,
        siteId: result.siteId,
        reason: result.reason,
      );
      if (!mounted) return;
      setState(() => _isMutating = false);
      res.fold(
        (f) => _showSnack(f.message, isError: true),
        (_) {
          _showSnack('Operator reinstated at site.');
          _loadAll();
        },
      );
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final op = _operator;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;
    final subtitle = op == null
        ? null
        : [
            if (op.employeeCode?.isNotEmpty ?? false) op.employeeCode!,
            op.eligibility.label,
          ].join(' • ');

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(
          children: [
            // Cohesive curved primary header matching Machine Details & Booking Detail.
            Container(
              decoration: BoxDecoration(
                color: primary,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(22),
                ),
              ),
              padding: EdgeInsets.fromLTRB(14, topPad + 8, 14, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              op?.displayName ?? 'Operator Details',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            if (subtitle != null && subtitle.isNotEmpty)
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: _isLoading ? null : _loadAll,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.refresh_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 38,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TabBar(
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      labelColor: primary,
                      unselectedLabelColor: Colors.white,
                      labelPadding: EdgeInsets.zero,
                      labelStyle: const TextStyle(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w800,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                      tabs: const [
                        Tab(text: 'Profile'),
                        Tab(text: 'History'),
                        Tab(text: 'Work Summary'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading && op == null
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null && op == null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_error!, textAlign: TextAlign.center),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _loadAll,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : TabBarView(
                          children: [
                            _buildProfileTab(theme, op!),
                            _buildHistoryTab(theme),
                            _buildWorkSummaryTab(theme),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab(ThemeData theme, MachineryOperatorRecord op) {
    final isActive = op.eligibility == OperatorEligibilityStatus.active;

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeaderCard(theme, op, isActive),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'Edit Profile',
                  onPressed: _isMutating ? null : _openEdit,
                  isOutlined: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: isActive ? 'Deactivate' : 'Activate',
                  onPressed: _isMutating ? null : _toggleEligibility,
                  isLoading: _isMutating,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildProfileDetailsCard(theme, op),
          if (op.documents.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildDocumentsCard(theme, op),
          ],
          const SizedBox(height: 16),
          _buildSuspensionsCard(theme, op),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
    ThemeData theme,
    MachineryOperatorRecord op,
    bool isActive,
  ) {
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primary.withValues(alpha: isDark ? 0.35 : 0.2),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MachineryImageThumbnail(
            imagePath: op.profilePhotoUrl ?? '',
            width: 68,
            height: 68,
            borderRadius: BorderRadius.circular(16),
            fallbackIcon: Icons.engineering,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  op.displayName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (op.employeeCode != null || op.designation != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    [
                      if (op.employeeCode != null) op.employeeCode!,
                      if (op.designation != null) op.designation!,
                    ].join(' • '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _badge(
                      op.eligibility.label,
                      isActive ? Colors.green : Colors.red,
                    ),
                    if (op.managedWorker) _badge('MANAGED WORKER', primary),
                    if (op.tier != null && op.tier!.isNotEmpty)
                      _badge('Tier: ${op.tier}', Colors.indigo),
                    if (op.sourceKind != null && op.sourceKind!.isNotEmpty)
                      _badge(
                        OperatorSourceKind.fromApi(op.sourceKind).label,
                        Colors.teal,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetailsCard(
    ThemeData theme,
    MachineryOperatorRecord op,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final rows = <(IconData, String, String?)>[
      (
        Icons.work_outline,
        'Engagement Type',
        op.engagementType != null
            ? OperatorEngagementType.fromApi(op.engagementType).label
            : null,
      ),
      (Icons.category_outlined, 'Trade Category', op.tradeCategory),
      (Icons.event_available_outlined, 'Joining Date', op.joiningDate),
      (Icons.history_outlined, 'Experience Start', op.experienceStartDate),
      (Icons.cake_outlined, 'Date of Birth', op.dateOfBirth),
      (Icons.phone_outlined, 'Contact Phone', op.contactPhone),
      (Icons.email_outlined, 'Contact Email', op.contactEmail),
      (
        Icons.contact_emergency_outlined,
        'Emergency Contact',
        (op.emergencyContactName != null || op.emergencyContactPhone != null)
            ? [
                if (op.emergencyContactName != null) op.emergencyContactName!,
                if (op.emergencyContactPhone != null) op.emergencyContactPhone!,
              ].join(' • ')
            : null,
      ),
      (Icons.location_on_outlined, 'Current Address', op.currentAddress),
      (Icons.home_outlined, 'Permanent Address', op.permanentAddress),
      (Icons.notes_outlined, 'Notes', op.notes),
      (Icons.tag_outlined, 'Version', 'v${op.version}'),
    ].where((r) => r.$3 != null && r.$3!.trim().isNotEmpty).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, size: 18, color: primary),
              const SizedBox(width: 8),
              Text(
                'Operator Profile Details',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 16,
                thickness: 0.6,
                color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  rows[i].$1,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 118,
                  child: Text(
                    rows[i].$2,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    rows[i].$3!,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _previewDocument(OperatorDocumentItem doc) async {
    final url = doc.url;
    if (url == null || url.isEmpty) {
      _showSnack('Document preview URL is not available.', isError: true);
      return;
    }
    final isPdf = (doc.contentType?.toLowerCase().contains('pdf') ?? false) ||
        (doc.originalFileName ?? doc.title ?? '').toLowerCase().endsWith('.pdf');
    final isImage =
        (doc.contentType?.toLowerCase().startsWith('image/') ?? false) ||
            !isPdf;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => DocumentViewerScreen(
          title: doc.title ?? doc.documentType,
          fileName: doc.originalFileName ?? doc.title ?? 'document',
          isPdf: isPdf,
          isImage: isImage,
          downloadUrl: url,
          fetchBytes: () async {
            final res = await http.get(Uri.parse(url));
            if (res.statusCode < 200 || res.statusCode >= 300) {
              throw Exception('Failed to load document (${res.statusCode})');
            }
            return res.bodyBytes;
          },
        ),
      ),
    );
  }

  Widget _buildDocumentsCard(ThemeData theme, MachineryOperatorRecord op) {
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.folder_shared_outlined, size: 18, color: primary),
              const SizedBox(width: 8),
              Text(
                'Documents (${op.documents.length})',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < op.documents.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Builder(
              builder: (context) {
                final doc = op.documents[i];
                final isPdf =
                    (doc.contentType?.toLowerCase().contains('pdf') ?? false) ||
                        (doc.originalFileName ?? '')
                            .toLowerCase()
                            .endsWith('.pdf');
                final statusColor =
                    switch ((doc.verificationStatus ?? '').toUpperCase()) {
                  'VERIFIED' => Colors.green,
                  'REJECTED' => Colors.red,
                  _ => Colors.orange,
                };
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isPdf && doc.url != null && doc.url!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: MachineryImageThumbnail(
                            imagePath: doc.url!,
                            width: 46,
                            height: 46,
                            borderRadius: BorderRadius.circular(8),
                            fallbackIcon: Icons.insert_drive_file_outlined,
                          ),
                        )
                      else
                        Container(
                          width: 46,
                          height: 46,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: (isPdf ? Colors.red : primary)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            isPdf
                                ? Icons.picture_as_pdf_outlined
                                : Icons.description_outlined,
                            color: isPdf ? Colors.red : primary,
                          ),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.title ?? doc.documentType,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              doc.documentType,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (doc.documentNumber != null &&
                                doc.documentNumber!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'No: ${doc.documentNumber}'
                                '${doc.issuingAuthority != null ? ' • ${doc.issuingAuthority}' : ''}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            if (doc.issueDate != null ||
                                doc.expiryDate != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Issue: ${doc.issueDate ?? '—'} • Expiry: ${doc.expiryDate ?? '—'}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            if (doc.verificationStatus != null &&
                                doc.verificationStatus!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              _badge(doc.verificationStatus!, statusColor),
                            ],
                          ],
                        ),
                      ),
                      if (doc.url != null && doc.url!.isNotEmpty)
                        IconButton(
                          onPressed: () => _previewDocument(doc),
                          icon: Icon(Icons.visibility_outlined, color: primary),
                          tooltip: 'Preview document',
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSuspensionsCard(
    ThemeData theme,
    MachineryOperatorRecord op,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final hasSuspendedSites =
        op.suspendedSiteIds.isNotEmpty || op.suspensions.any((s) => s.isActive);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.gavel_outlined, size: 18, color: primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Site Suspensions',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _isMutating
                    ? null
                    : () => _openSiteSuspensionSheet(isSuspend: true),
                icon: const Icon(Icons.block, size: 16),
                label: const Text('Suspend'),
              ),
              if (hasSuspendedSites)
                TextButton.icon(
                  onPressed: _isMutating
                      ? null
                      : () => _openSiteSuspensionSheet(isSuspend: false),
                  icon: const Icon(Icons.check_circle_outline, size: 16),
                  label: const Text('Reinstate'),
                ),
            ],
          ),
          if (op.suspensions.isEmpty && op.suspendedSiteIds.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'No site suspensions recorded.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else ...[
            if (op.suspensions.isNotEmpty)
              ...op.suspensions.map(
                (s) => Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: s.isActive
                        ? Colors.deepOrange.withValues(alpha: 0.08)
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : Colors.grey.shade50),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: s.isActive
                          ? Colors.deepOrange.withValues(alpha: 0.3)
                          : (Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7)),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.siteName ?? s.siteId ?? 'Site',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _badge(
                            s.isActive ? 'OPEN' : 'LIFTED',
                            s.isActive ? Colors.deepOrange : Colors.green,
                          ),
                        ],
                      ),
                      if (s.reason != null && s.reason!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(s.reason!, style: theme.textTheme.bodySmall),
                      ],
                      if (s.liftReason != null &&
                          s.liftReason!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Lift reason: ${s.liftReason}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.green,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        'Suspended: ${_shortDateTime(s.suspendedAt)}'
                        '${s.liftedAt != null ? ' • Lifted: ${_shortDateTime(s.liftedAt)}' : ''}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: op.suspendedSiteIds
                      .map((id) =>
                          _badge('Suspended Site: $id', Colors.deepOrange))
                      .toList(),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildHistoryTab(ThemeData theme) {
    final primary = theme.colorScheme.primary;
    if (_history.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView(
          children: [
            const SizedBox(height: 80),
            Center(
              child: Text(
                'No assignment or suspension history yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _history.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = _history[index];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.allocationCode ?? item.eventType,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (item.status != null) _badge(item.status!, primary),
                  ],
                ),
                if (item.machineCode != null || item.machineName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (item.machineCode != null) item.machineCode!,
                      if (item.machineName != null) item.machineName!,
                    ].join(' • '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (item.reservedStartAt != null ||
                    item.reservedEndAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Reserved: ${_shortDateTime(item.reservedStartAt)} → ${_shortDateTime(item.reservedEndAt)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
                if (item.workStartedAt != null ||
                    item.workFinishedAt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Work: ${_shortDateTime(item.workStartedAt)} → ${_shortDateTime(item.workFinishedAt)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
                if (item.returnedAt != null ||
                    item.returnConfirmedAt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Returned: ${_shortDateTime(item.returnedAt)}'
                    '${item.returnConfirmedAt != null ? ' • Confirmed: ${_shortDateTime(item.returnConfirmedAt)}' : ''}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
                if (item.message != null && item.message!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(item.message!, style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: 4),
                Text(
                  '${item.actorName != null ? '${item.actorName} • ' : ''}${_shortDateTime(item.createdAt)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWorkSummaryTab(ThemeData theme) {
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    final fromLabel = _formatDateParam(_workRange.start);
    final toLabel = _formatDateParam(_workRange.end);
    final summary = _workSummary;

    return RefreshIndicator(
      onRefresh: _loadWorkData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: primary.withValues(alpha: isDark ? 0.35 : 0.22),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.date_range, size: 18, color: primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date Range',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$fromLabel → $toLabel',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: _isLoadingWork ? null : _pickWorkRange,
                  icon: const Icon(Icons.edit_calendar_outlined, size: 16),
                  label: const Text('Change'),
                ),
              ],
            ),
          ),
          if (_isLoadingWork) ...[
            const SizedBox(height: 32),
            const Center(child: CircularProgressIndicator()),
          ] else ...[
            if (_workError != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Text(
                  _workError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12.5),
                ),
              ),
            ],
            if (summary != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.analytics_outlined, size: 18, color: primary),
                        const SizedBox(width: 8),
                        Text(
                          'Work Totals',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _metricTile(
                            theme,
                            'Recorded',
                            _formatMinutes(summary.totalRecordedMinutes),
                            Icons.timer_outlined,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _metricTile(
                            theme,
                            'Provisional',
                            _formatMinutes(summary.totalProvisionalMinutes),
                            Icons.pending_actions_outlined,
                            Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _metricTile(
                            theme,
                            'Days Worked',
                            '${summary.daysWorked}',
                            Icons.event_available_outlined,
                            primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _metricTile(
                            theme,
                            'No Work Days',
                            '${summary.daysNoRecordedWork}',
                            Icons.event_busy_outlined,
                            Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _metricTile(
                            theme,
                            'Allocations',
                            '${summary.allocationCount}',
                            Icons.assignment_outlined,
                            Colors.teal,
                          ),
                        ),
                      ],
                    ),
                    if (summary.notAttendanceNote != null &&
                        summary.notAttendanceNote!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.amber.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline,
                              size: 16,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                summary.notAttendanceNote!,
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (summary.conflicts.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.deepOrange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.deepOrange.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              size: 16,
                              color: Colors.deepOrange,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Conflicts: ${summary.conflicts.join(', ')}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.deepOrange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (summary.basis != null &&
                        summary.basis!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        summary.basis!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (summary.items.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Daily Breakdown',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...summary.items.map((day) {
                  final color = switch (day.status.toUpperCase()) {
                    'WORKED' => Colors.green,
                    'ONGOING' => Colors.blue,
                    _ => Colors.grey,
                  };
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${day.date}${day.siteCode != null ? ' • ${day.siteCode}' : ''}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Recorded: ${_formatMinutes(day.recordedMinutes)}'
                                '${day.provisionalMinutes > 0 ? ' • Provisional: ${_formatMinutes(day.provisionalMinutes)}' : ''}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (day.evidenceIncomplete)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: _badge('Incomplete', Colors.orange),
                          ),
                        _badge(day.status, color),
                      ],
                    ),
                  );
                }),
              ],
            ],
            const SizedBox(height: 16),
            Text(
              'Allocation Work History',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (_workHistory.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.work_history_outlined,
                      size: 32,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No work allocations in selected range.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else
              ..._workHistory.map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.allocationCode,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _badge(item.allocationStatus, primary),
                        ],
                      ),
                      if (item.machineCode != null ||
                          item.machineName != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          [
                            if (item.machineCode != null) item.machineCode!,
                            if (item.machineName != null) item.machineName!,
                            if (item.siteCode != null) item.siteCode!,
                          ].join(' • '),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        '${_shortDateTime(item.workStartedAt)} → ${_shortDateTime(item.workFinishedAt)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Recorded: ${_formatMinutes(item.recordedMinutes)} • '
                        'Provisional: ${_formatMinutes(item.provisionalMinutes)} • '
                        'Planned: ${_formatMinutes(item.plannedMinutes)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (item.engineHoursPreWork != null ||
                          item.engineHoursCompletion != null ||
                          item.engineHoursDelta != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Engine Hour Meter: '
                          '${item.engineHoursPreWork ?? '—'} → ${item.engineHoursCompletion ?? '—'}'
                          '${item.engineHoursDelta != null ? ' (Δ ${item.engineHoursDelta}h)' : ''}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.teal,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (item.workSegments.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: item.workSegments
                              .map(
                                (seg) => _badge(
                                  '${_formatMinutes(seg.minutes)}${seg.provisional ? ' (Provisional)' : ''}',
                                  seg.provisional ? Colors.blue : Colors.teal,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (item.conflicts.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: item.conflicts
                              .map((c) => _badge(c, Colors.deepOrange))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _metricTile(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ReasonInputSheet extends StatefulWidget {
  final String title;
  final String label;
  final String hint;
  final String confirmLabel;
  final Color confirmColor;

  const _ReasonInputSheet({
    required this.title,
    required this.label,
    required this.hint,
    required this.confirmLabel,
    required this.confirmColor,
  });

  @override
  State<_ReasonInputSheet> createState() => _ReasonInputSheetState();
}

class _ReasonInputSheetState extends State<_ReasonInputSheet> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + bottomInset),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _controller,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: widget.label,
                hintText: widget.hint,
                border: const OutlineInputBorder(),
              ),
              validator: (v) {
                final val = v?.trim() ?? '';
                if (val.length < 10) {
                  return 'Please enter at least 10 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.confirmColor,
                    ),
                    onPressed: () {
                      if (_formKey.currentState?.validate() != true) return;
                      Navigator.pop(context, _controller.text.trim());
                    },
                    child: Text(widget.confirmLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SiteReasonSheet extends StatefulWidget {
  final String title;
  final List<MachineOptionItem> sites;
  final String initialSiteId;
  final String confirmLabel;
  final Color confirmColor;

  const _SiteReasonSheet({
    required this.title,
    required this.sites,
    required this.initialSiteId,
    required this.confirmLabel,
    required this.confirmColor,
  });

  @override
  State<_SiteReasonSheet> createState() => _SiteReasonSheetState();
}

class _SiteReasonSheetState extends State<_SiteReasonSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  late String _siteId;

  @override
  void initState() {
    super.initState();
    _siteId = widget.sites.any((s) => s.id == widget.initialSiteId)
        ? widget.initialSiteId
        : widget.sites.first.id;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + bottomInset),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _siteId,
              decoration: const InputDecoration(
                labelText: 'Site',
                border: OutlineInputBorder(),
              ),
              items: widget.sites
                  .map(
                    (s) => DropdownMenuItem(
                      value: s.id,
                      child: Text(
                        s.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _siteId = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason (minimum 10 characters)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final val = v?.trim() ?? '';
                if (val.length < 10) {
                  return 'Please enter at least 10 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.confirmColor,
                    ),
                    onPressed: () {
                      if (_formKey.currentState?.validate() != true) return;
                      Navigator.pop(
                        context,
                        (
                          siteId: _siteId,
                          reason: _reasonController.text.trim(),
                        ),
                      );
                    },
                    child: Text(widget.confirmLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
