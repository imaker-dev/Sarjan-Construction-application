import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart'
    as mach_booking;
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/completion_review_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_booking_action_sheets.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_booking_form_screen.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';

class MachineryRequestDetailScreen extends StatefulWidget {
  final String requestId;
  final MachineryRequestItem? initialRequest;

  const MachineryRequestDetailScreen({
    super.key,
    required this.requestId,
    this.initialRequest,
  });

  @override
  State<MachineryRequestDetailScreen> createState() =>
      _MachineryRequestDetailScreenState();
}

class _MachineryRequestDetailScreenState
    extends State<MachineryRequestDetailScreen> {
  final _repo = ServiceLocator.instance.get<MachineryInspectionRepository>();
  final _machBookingRepo =
      ServiceLocator.instance.get<MachineryBookingRepository>();
  final _docsRepo = ServiceLocator.instance.get<SafetyDocumentsRepository>();
  final _df = DateFormat('dd MMM yyyy, hh:mm a');

  bool _loading = true;
  bool _submitting = false;
  String? _error;
  MachineryRequestItem? _request;
  mach_booking.MachineryAllocationRecord? _allocation;
  List<MachineryRequestHistoryEvent> _history = const [];
  final Map<String, SafetyDocument> _resolvedDocs = {};
  final Map<String, Future<Uint8List?>> _thumbFutures = {};

  @override
  void initState() {
    super.initState();
    _request = widget.initialRequest;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _repo.getMachineryRequestDetail(widget.requestId),
        _repo.getMachineryRequestHistory(widget.requestId),
      ]);
      final detail = results[0] as MachineryRequestItem;
      final hist = results[1] as List<MachineryRequestHistoryEvent>;
      if (detail.attachmentDocumentIds.isNotEmpty && detail.siteId.isNotEmpty) {
        try {
          final siteDocs = await _docsRepo.listRegisterDocuments(
            scopeType: RegisterScopeType.site,
            scopeId: detail.siteId,
          );
          for (final d in siteDocs) {
            final docId = d.documentId.isNotEmpty ? d.documentId : d.id;
            if (detail.attachmentDocumentIds.contains(docId)) {
              _resolvedDocs[docId] = d;
            }
          }
        } catch (_) {}
      }
      if (!mounted) return;
      mach_booking.MachineryAllocationRecord? alloc;
      final allocIdFromReq = detail.allocation?['id']?.toString();
      String? allocId =
          allocIdFromReq != null && allocIdFromReq.isNotEmpty
              ? allocIdFromReq
              : null;
      if (allocId == null) {
        for (final ev in hist.reversed) {
          final payload = ev.raw['payload'];
          if (payload is Map && payload['allocationId'] != null) {
            allocId = payload['allocationId'].toString();
            break;
          }
        }
      }
      if (allocId != null && allocId.isNotEmpty) {
        final allocRes = await _machBookingRepo.getAllocationDetail(allocId);
        allocRes.fold((_) {}, (a) => alloc = a);
      }
      if (!mounted) return;
      setState(() {
        _request = detail;
        _allocation = alloc;
        _history = hist;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _editDraft() async {
    final req = _request;
    if (req == null || !req.isDraft) return;
    final updated = await Navigator.of(context).push<MachineryRequestItem>(
      MaterialPageRoute<MachineryRequestItem>(
        builder: (_) => MachineryBookingFormScreen(existingRequest: req),
      ),
    );
    if (updated != null && mounted) {
      await _loadData();
    }
  }

  Future<void> _submitRequest() async {
    final req = _request;
    if (req == null || !req.isDraft || _submitting) return;
    setState(() => _submitting = true);
    try {
      final submitted = await _repo.submitMachineryRequest(
        req.id,
        expectedVersion: req.version,
      );
      if (!mounted) return;
      setState(() {
        _request = submitted;
        _submitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Request ${submitted.code} submitted to Machinery queue.',
          ),
          backgroundColor: AppPalette.success,
        ),
      );
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Submit failed: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'DRAFT':
        return AppPalette.info;
      case 'SUBMITTED':
      case 'UNDER_REVIEW':
        return AppPalette.warning;
      case 'ACCEPTED':
        return AppPalette.success;
      case 'REJECTED':
      case 'CANCELLED':
        return AppPalette.danger;
      default:
        return AppPalette.info;
    }
  }

  String _formatNamed(NamedEntityRef? ref) {
    if (ref == null || ref.name.isEmpty) return '';
    return ref.code != null && ref.code!.isNotEmpty
        ? '${ref.name} (${ref.code})'
        : ref.name;
  }

  String? _formatAttachmentReq(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map) {
      final items = raw['items'];
      if (items is List) {
        final formatted = items
            .map((e) {
              if (e is Map) {
                final key =
                    (e['attachmentTypeKey'] ??
                            e['name'] ??
                            e['type'] ??
                            e['label'] ??
                            e.values.firstOrNull ??
                            '')
                        .toString();
                final count = e['count'];
                return count != null && key.isNotEmpty ? '$key (×$count)' : key;
              }
              return e.toString();
            })
            .where((s) => s.isNotEmpty)
            .join(', ');
        return formatted.isNotEmpty ? formatted : null;
      }
      final fallback =
          (raw['notes'] ??
                  raw['description'] ??
                  raw['name'] ??
                  raw.values.join(', '))
              .toString();
      return fallback.isNotEmpty ? fallback : null;
    }
    final s = raw.toString();
    return s.isNotEmpty ? s : null;
  }

  Widget _buildSectionCard({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    final nonEmpty = children.where((w) => w is! SizedBox).toList();
    if (nonEmpty.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(ThemeData theme, String label, String? value) {
    if (value == null || value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  MachineryRequestHistoryEvent? get _latestClarificationQuestion {
    for (final ev in _history.reversed) {
      if (ev.eventType.toUpperCase() == 'CLARIFICATION_REQUIRED') {
        return ev;
      }
    }
    return null;
  }

  Future<void> _answerClarification() async {
    final req = _request;
    if (req == null) return;
    final questionEv = _latestClarificationQuestion;
    final questionText = questionEv?.note ??
        questionEv?.raw['payload']?['question']?.toString();

    final answer = await AppBottomSheet.show<String>(
      context,
      builder: (_) => _ClarificationAnswerSheet(question: questionText),
    );
    if (answer == null || !mounted) return;

    setState(() => _submitting = true);
    try {
      await _repo.respondClarification(
        req.id,
        expectedVersion: req.version,
        answer: answer,
        idempotencyKey: const Uuid().v4(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Clarification answer submitted'),
          backgroundColor: AppPalette.success,
        ),
      );
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit answer: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _decideAlternative(String decision) async {
    final req = _request;
    if (req == null) return;
    final altId = req.activeAlternative?['id']?.toString() ?? '';
    if (altId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alternative proposal ID not available.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    final (confirmed, note) = await showOptionalRemarksSheet(
      context,
      title: decision == 'ACCEPTED'
          ? 'Accept Proposed Alternative'
          : 'Decline Proposed Alternative',
      label: 'Note (optional)',
      confirmLabel: decision == 'ACCEPTED' ? 'Accept' : 'Decline',
    );
    if (!confirmed || !mounted) return;

    setState(() => _submitting = true);
    final res = await _machBookingRepo.decideAlternative(
      req.id,
      expectedVersion: req.version,
      alternativeId: altId,
      decision: decision,
      note: note,
      idempotencyKey: const Uuid().v4(),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    res.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(f.message),
          backgroundColor: AppPalette.danger,
        ),
      ),
      (_) async {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              decision == 'ACCEPTED'
                  ? 'Alternative accepted.'
                  : 'Alternative declined.',
            ),
            backgroundColor: AppPalette.success,
          ),
        );
        await _loadData();
      },
    );
  }

  Future<void> _requestExtension() async {
    final alloc = _allocation;
    if (alloc == null) return;
    final result = await showRequestExtensionSheet(
      context,
      currentEndAt: alloc.reservedEndAt,
    );
    if (result == null || !mounted) return;

    setState(() => _submitting = true);
    final res = await _machBookingRepo.requestAllocationExtension(
      alloc.id,
      expectedVersion: alloc.version,
      requestedEndAt: result.requestedEndAt,
      reason: result.reason,
      idempotencyKey: const Uuid().v4(),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    res.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(f.message),
          backgroundColor: AppPalette.danger,
        ),
      ),
      (_) async {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Extension request sent to Machinery.'),
            backgroundColor: AppPalette.success,
          ),
        );
        await _loadData();
      },
    );
  }

  Widget _buildAlternativeCard(ThemeData theme, MachineryRequestItem req) {
    final alt = req.activeAlternative;
    final start = DateTime.tryParse(
      alt?['proposedStartAt']?.toString() ?? '',
    )?.toLocal();
    final end = DateTime.tryParse(
      alt?['proposedEndAt']?.toString() ?? '',
    )?.toLocal();
    final note = alt?['note']?.toString();
    return _buildSectionCard(
      theme: theme,
      icon: Icons.swap_horiz_rounded,
      title: 'Proposed Alternative',
      children: [
        if (start != null) _infoRow(theme, 'Proposed Start', _df.format(start)),
        if (end != null) _infoRow(theme, 'Proposed End', _df.format(end)),
        if (note != null && note.isNotEmpty) _infoRow(theme, 'Note', note),
      ],
    );
  }

  Widget _buildAllocationStatusCard(
    ThemeData theme,
    mach_booking.MachineryAllocationRecord alloc,
  ) {
    final start = DateTime.tryParse(alloc.reservedStartAt ?? '')?.toLocal();
    final end = DateTime.tryParse(alloc.reservedEndAt ?? '')?.toLocal();
    final ext =
        DateTime.tryParse(alloc.requestedEndAtExtension ?? '')?.toLocal();
    final reviewStatus = (alloc.completionReviewStatus ?? 'NONE').toUpperCase();
    String? bannerText;
    Color? bannerColor;
    if (alloc.isClosureComplete) {
      bannerText = 'Work accepted — booking closed.';
      bannerColor = AppPalette.success;
    } else if (reviewStatus == 'PENDING_REVIEW') {
      bannerText =
          'Completion report submitted — tap Review Completion to Accept & Close or Return for Correction.';
      bannerColor = AppPalette.success;
    } else if (reviewStatus == 'RETURNED') {
      bannerText =
          'Returned for correction — waiting for Machinery to resubmit a revised report.';
      bannerColor = AppPalette.warning;
    } else if (reviewStatus == 'DISPUTED') {
      bannerText = 'Dispute opened — waiting for independent resolution.';
      bannerColor = AppPalette.danger;
    } else if (reviewStatus == 'ACCEPTED') {
      bannerText = 'Work accepted.';
      bannerColor = AppPalette.success;
    }

    return _buildSectionCard(
      theme: theme,
      icon: Icons.engineering_outlined,
      title: 'Allocation & Work Progress',
      children: [
        if (bannerText != null && bannerColor != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bannerColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: bannerColor.withValues(alpha: 0.35)),
            ),
            child: Text(
              bannerText,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: bannerColor,
              ),
            ),
          ),
        _infoRow(theme, 'Allocation Code', alloc.code),
        _infoRow(theme, 'Status', alloc.status.label),
        if (alloc.operatorName != null && alloc.operatorName!.isNotEmpty)
          _infoRow(
            theme,
            'Operator',
            alloc.operatorCode != null && alloc.operatorCode!.isNotEmpty
                ? '${alloc.operatorName} (${alloc.operatorCode})'
                : alloc.operatorName!,
          ),
        _infoRow(theme, 'Custody', alloc.custodyOpen ? 'Open' : 'Closed'),
        if (start != null) _infoRow(theme, 'Reserved Start', _df.format(start)),
        if (end != null) _infoRow(theme, 'Reserved End', _df.format(end)),
        if (ext != null)
          _infoRow(theme, 'Extension Pending', _df.format(ext)),
        if (alloc.overdue) _infoRow(theme, 'Schedule', 'Overdue'),
        if (alloc.completionReviewStatus != null &&
            alloc.completionReviewStatus!.isNotEmpty &&
            alloc.completionReviewStatus != 'NONE')
          _infoRow(
            theme,
            'Completion Review',
            formatApiLabel(alloc.completionReviewStatus),
          ),
        _infoRow(
          theme,
          'Closure',
          alloc.isClosureComplete
              ? 'Closed'
              : alloc.isWorkAccepted
                  ? 'Work Accepted'
                  : 'Pending',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final req = _request;
    final alloc = _allocation;
    final isClarificationRequired =
        req != null && req.status.toUpperCase() == 'CLARIFICATION_REQUIRED';
    final isAlternativeProposed =
        req != null && req.status.toUpperCase() == 'ALTERNATIVE_PROPOSED';
    final canRequestExtension = alloc != null &&
        (alloc.status == mach_booking.MachineryAllocationStatus.reserved ||
            alloc.status == mach_booking.MachineryAllocationStatus.handedOver ||
            alloc.status == mach_booking.MachineryAllocationStatus.inUse) &&
        !alloc.workFinishedPendingReturn &&
        (alloc.requestedEndAtExtension == null ||
            alloc.requestedEndAtExtension!.isEmpty);
    final isPendingReview =
        alloc?.completionReviewStatus == 'PENDING_REVIEW';

    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;
    final badgeLabel = alloc != null && alloc.isClosureComplete
        ? 'Closed'
        : alloc != null && alloc.isWorkAccepted
        ? 'Work Accepted'
        : req != null
        ? formatApiLabel(req.status)
        : null;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(topPad + 54),
        child: Container(
          decoration: BoxDecoration(
            color: primary,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(18),
            ),
          ),
          padding: EdgeInsets.fromLTRB(14, topPad + 6, 14, 10),
          child: Row(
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      req?.code.isNotEmpty == true
                          ? req!.code
                          : 'Booking Request',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      req?.workTitle ?? 'Request Details',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              if (badgeLabel != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badgeLabel,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: req != null && req.isDraft
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _submitting ? null : _editDraft,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Draft'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _submitting ? null : _submitRequest,
                        icon: _submitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Submit'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : isClarificationRequired
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: _submitting ? null : _answerClarification,
                  icon: _submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.question_answer_outlined, size: 18),
                  label: const Text('Answer Clarification'),
                ),
              ),
            )
          : isAlternativeProposed
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _submitting
                            ? null
                            : () => _decideAlternative('DECLINED'),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('Decline'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppPalette.success,
                        ),
                        onPressed: _submitting
                            ? null
                            : () => _decideAlternative('ACCEPTED'),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Accept Alternative'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : alloc != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    if (canRequestExtension) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _submitting ? null : _requestExtension,
                          icon: const Icon(Icons.more_time_rounded, size: 18),
                          label: const Text('Request Extension'),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        style: isPendingReview
                            ? FilledButton.styleFrom(
                                backgroundColor: AppPalette.success,
                              )
                            : null,
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CompletionReviewScreen(
                                allocationId: alloc.id,
                                siteId: req!.siteId,
                                isReviewer: true,
                              ),
                            ),
                          );
                          if (mounted) await _loadData();
                        },
                        icon: const Icon(Icons.fact_check_outlined, size: 18),
                        label: Text(
                          isPendingReview
                              ? 'Review Completion'
                              : 'Evidence & Closure',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _loading && req == null
            ? const Center(child: CircularProgressIndicator())
            : _error != null && req == null
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 48),
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: AppPalette.danger,
                  ),
                  const SizedBox(height: 12),
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  Center(
                    child: FilledButton.tonal(
                      onPressed: _loadData,
                      child: const Text('Retry'),
                    ),
                  ),
                ],
              )
            : req == null
            ? const SizedBox.shrink()
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  if (_loading) ...[
                    const LinearProgressIndicator(minHeight: 3),
                    const SizedBox(height: 10),
                  ],
                  _buildSummaryCard(theme, req),
                  if (isClarificationRequired) ...[
                    const SizedBox(height: 12),
                    _buildClarificationCard(theme),
                  ],
                  if (isAlternativeProposed) ...[
                    const SizedBox(height: 12),
                    _buildAlternativeCard(theme, req),
                  ],
                  if (alloc != null) ...[
                    const SizedBox(height: 12),
                    _buildAllocationStatusCard(theme, alloc),
                  ],
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    theme: theme,
                    icon: Icons.schedule_rounded,
                    title: 'Schedule & Work Location',
                    children: [
                      _infoRow(
                        theme,
                        'Requested Start',
                        req.requestedStartAt != null
                            ? _df.format(req.requestedStartAt!.toLocal())
                            : null,
                      ),
                      _infoRow(
                        theme,
                        'Requested End',
                        req.requestedEndAt != null
                            ? _df.format(req.requestedEndAt!.toLocal())
                            : null,
                      ),
                      _infoRow(
                        theme,
                        'Productive Minutes',
                        req.estimatedProductiveMinutes != null
                            ? '${req.estimatedProductiveMinutes} min'
                            : null,
                      ),
                      _infoRow(theme, 'Work Zone', req.workZone),
                      _infoRow(theme, 'Work Block', req.workBlock),
                      _infoRow(theme, 'Work Floor', req.workFloor),
                      _infoRow(theme, 'Work Landmark', req.workLandmark),
                      _infoRow(
                        theme,
                        'GPS',
                        req.gpsLat != null && req.gpsLng != null
                            ? '${req.gpsLat}, ${req.gpsLng}${req.gpsAccuracyM != null ? ' (±${req.gpsAccuracyM} m)' : ''}'
                            : null,
                      ),
                    ],
                  ),
                  _buildSectionCard(
                    theme: theme,
                    icon: Icons.engineering_outlined,
                    title: 'Requirements & Quantity',
                    children: [
                      _infoRow(theme, 'Purpose', formatApiLabel(req.purpose)),
                      _infoRow(theme, 'Purpose Details', req.purposeDetails),
                      _infoRow(
                        theme,
                        'Work Quantity',
                        req.workQuantity != null
                            ? '${req.workQuantity} ${req.workQuantityUnit ?? ''}'
                                  .trim()
                            : null,
                      ),
                      _infoRow(
                        theme,
                        'Capacity Req.',
                        req.capacityRequirement != null
                            ? '${req.capacityRequirement!.capacityValue} ${req.capacityRequirement!.capacityUnit}'
                            : null,
                      ),
                      _infoRow(
                        theme,
                        'Attachment Req.',
                        _formatAttachmentReq(req.attachmentRequirement),
                      ),
                      _infoRow(
                        theme,
                        'Operator Required',
                        req.operatorRequired ? 'Yes' : 'No',
                      ),
                    ],
                  ),
                  _buildSectionCard(
                    theme: theme,
                    icon: Icons.apartment_outlined,
                    title: 'Site, Departments & Personnel',
                    children: [
                      _infoRow(theme, 'Site', _formatNamed(req.site)),
                      _infoRow(
                        theme,
                        'Requesting Dept',
                        _formatNamed(req.requestingDepartment),
                      ),
                      _infoRow(
                        theme,
                        'Machinery Dept',
                        _formatNamed(req.machineryDepartment),
                      ),
                      _infoRow(theme, 'Requester', _formatNamed(req.requester)),
                      _infoRow(
                        theme,
                        'Responsible',
                        _formatNamed(req.responsibleEmployee),
                      ),
                      _infoRow(
                        theme,
                        'Supervisor',
                        _formatNamed(req.supervisorEmployee),
                      ),
                      _infoRow(theme, 'Justification', req.justification),
                      _infoRow(theme, 'Remarks', req.remarks),
                      _infoRow(
                        theme,
                        'Submitted At',
                        req.submittedAt != null
                            ? _df.format(req.submittedAt!.toLocal())
                            : null,
                      ),
                      _infoRow(
                        theme,
                        'Created At',
                        req.createdAt != null
                            ? _df.format(req.createdAt!.toLocal())
                            : null,
                      ),
                      _infoRow(
                        theme,
                        'Updated At',
                        req.updatedAt != null
                            ? _df.format(req.updatedAt!.toLocal())
                            : null,
                      ),
                    ],
                  ),
                  if (req.attachmentDocumentIds.isNotEmpty) ...[
                    _buildAttachmentsCard(theme, req),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Request History (${_history.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_history.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Text('No history events yet.'),
                      ),
                    )
                  else
                    ..._history.map(
                      (h) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor: theme.colorScheme.primary
                                .withValues(alpha: 0.12),
                            child: Icon(
                              Icons.history_rounded,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          title: Text(
                            [
                              formatApiLabel(h.eventType),
                              if (h.toStatus != null && h.toStatus!.isNotEmpty)
                                h.fromStatus != null && h.fromStatus!.isNotEmpty
                                    ? '${formatApiLabel(h.fromStatus)} → ${formatApiLabel(h.toStatus)}'
                                    : formatApiLabel(h.toStatus),
                            ].join(' • '),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (h.actorName != null)
                                Text(
                                  h.actorEmployeeCode != null &&
                                          h.actorEmployeeCode!.isNotEmpty
                                      ? 'By ${h.actorName} (${h.actorEmployeeCode})'
                                      : 'By ${h.actorName}',
                                ),
                              if (h.note != null && h.note!.isNotEmpty)
                                Text(h.note!),
                              if (h.createdAt != null)
                                Text(
                                  _df.format(h.createdAt!.toLocal()),
                                  style: theme.textTheme.labelSmall,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildSummaryCard(ThemeData theme, MachineryRequestItem req) {
    final statusColor = _statusColor(req.status);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    formatApiLabel(req.status),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    formatApiLabel(req.priority),
                    style: const TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  '${req.code} • v${req.version}',
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              req.workTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (req.workDescription != null &&
                req.workDescription!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(req.workDescription!, style: theme.textTheme.bodyMedium),
            ],
            if (req.machine != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.precision_manufacturing_outlined,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _formatNamed(req.machine),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (req.category != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _formatNamed(req.category),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<Uint8List> _fetchAttachmentBytes(
    MachineryRequestItem req,
    String docId,
  ) async {
    var doc = _resolvedDocs[docId];
    if (doc == null && req.siteId.isNotEmpty) {
      final siteDocs = await _docsRepo.listRegisterDocuments(
        scopeType: RegisterScopeType.site,
        scopeId: req.siteId,
      );
      for (final d in siteDocs) {
        final id = d.documentId.isNotEmpty ? d.documentId : d.id;
        if (id == docId) {
          doc = d;
          _resolvedDocs[docId] = d;
          break;
        }
      }
    }
    if (doc == null || req.siteId.isEmpty) {
      throw Exception('Document preview is unavailable');
    }
    return _docsRepo.downloadRegisterDocumentBytes(
      scopeType: RegisterScopeType.site,
      scopeId: req.siteId,
      linkId: doc.id,
      disposition: 'inline',
    );
  }

  Future<Uint8List?> _getThumbFuture(MachineryRequestItem req, String docId) {
    return _thumbFutures.putIfAbsent(docId, () async {
      try {
        return await _fetchAttachmentBytes(req, docId);
      } catch (_) {
        return null;
      }
    });
  }

  Widget _buildThumbLeading(
    ThemeData theme,
    MachineryRequestItem req,
    String docId,
    bool isPdf,
  ) {
    if (isPdf) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.10),
        child: Icon(
          Icons.picture_as_pdf_outlined,
          size: 20,
          color: theme.colorScheme.primary,
        ),
      );
    }
    return FutureBuilder<Uint8List?>(
      future: _getThumbFuture(req, docId),
      builder: (_, snap) {
        final bytes = snap.data;
        if (bytes != null && bytes.isNotEmpty) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.memory(
              bytes,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(
                Icons.image_outlined,
                size: 22,
                color: theme.colorScheme.primary,
              ),
            ),
          );
        }
        return CircleAvatar(
          radius: 20,
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.10),
          child: Icon(
            Icons.image_outlined,
            size: 20,
            color: theme.colorScheme.primary,
          ),
        );
      },
    );
  }

  Future<void> _previewAttachment(
    MachineryRequestItem req,
    String docId,
  ) async {
    final doc = _resolvedDocs[docId];
    final fileName = doc?.fileName ?? '$docId.jpg';
    final title = (doc?.title.isNotEmpty == true) ? doc!.title : fileName;
    final isPdf =
        (doc?.contentType ?? '').toLowerCase().contains('pdf') ||
        fileName.toLowerCase().endsWith('.pdf');
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: title,
          fileName: fileName,
          isPdf: isPdf,
          isImage: !isPdf,
          fetchBytes: () => _fetchAttachmentBytes(req, docId),
        ),
      ),
    );
  }

  Widget _buildClarificationCard(ThemeData theme) {
    final qEvent = _latestClarificationQuestion;
    final question = qEvent?.note ??
        qEvent?.raw['payload']?['question']?.toString() ??
        'Machinery department requested clarification on this booking.';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.warning.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.help_outline_rounded,
            color: AppPalette.warning,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Clarification Required',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
                const SizedBox(height: 4),
                Text(question, style: theme.textTheme.bodyMedium),
                if (qEvent?.actorName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Asked by ${qEvent!.actorName}',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentsCard(ThemeData theme, MachineryRequestItem req) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.attach_file_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Attachments (${req.attachmentDocumentIds.length})',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            ...req.attachmentDocumentIds.map((docId) {
              final doc = _resolvedDocs[docId];
              final fileName = doc?.fileName ?? '';
              final title = (doc?.title.isNotEmpty == true)
                  ? doc!.title
                  : (docId.length > 8
                        ? 'Document (${docId.substring(0, 8)})'
                        : docId);
              final isPdf =
                  (doc?.contentType ?? '').toLowerCase().contains('pdf') ||
                  fileName.toLowerCase().endsWith('.pdf');
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  dense: true,
                  leading: _buildThumbLeading(theme, req, docId, isPdf),
                  title: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: fileName.isNotEmpty
                      ? Text(
                          fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : null,
                  trailing: IconButton(
                    tooltip: 'Preview Document',
                    icon: const Icon(Icons.visibility_outlined, size: 20),
                    onPressed: () => _previewAttachment(req, docId),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ClarificationAnswerSheet extends StatefulWidget {
  final String? question;

  const _ClarificationAnswerSheet({this.question});

  @override
  State<_ClarificationAnswerSheet> createState() =>
      _ClarificationAnswerSheetState();
}

class _ClarificationAnswerSheetState extends State<_ClarificationAnswerSheet> {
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
      padding: EdgeInsets.fromLTRB(16, 10, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'Answer Clarification',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (widget.question != null &&
                  widget.question!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppPalette.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Question: ${widget.question}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Your Answer *',
                  hintText: 'Enter clarification response...',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if ((val?.trim().isEmpty ?? true)) {
                    return 'Please enter your answer';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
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
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          Navigator.pop(context, _controller.text.trim());
                        }
                      },
                      child: const Text('Submit Answer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
