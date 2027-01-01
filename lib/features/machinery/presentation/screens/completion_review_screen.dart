import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_booking_action_sheets.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';
import 'package:uuid/uuid.dart';

/// Shared Before/After evidence inspection, requester completion review,
/// dispute resolution, and closure verification screen.
class CompletionReviewScreen extends StatefulWidget {
  final String allocationId;
  final String siteId;
  final bool isReviewer;
  final bool allowDisputeResolve;

  const CompletionReviewScreen({
    super.key,
    required this.allocationId,
    required this.siteId,
    this.isReviewer = false,
    this.allowDisputeResolve = false,
  });

  @override
  State<CompletionReviewScreen> createState() => _CompletionReviewScreenState();
}

class _CompletionReviewScreenState extends State<CompletionReviewScreen>
    with SingleTickerProviderStateMixin {
  final _bookingRepo = ServiceLocator.instance.get<MachineryBookingRepository>();
  final _onboardingRepo =
      ServiceLocator.instance.get<MachineryOnboardingRepository>();
  final _df = DateFormat('dd/MM/yyyy, hh:mm a');
  late final TabController _tabController;

  bool _loading = true;
  bool _acting = false;
  String? _activeAction;
  String? _error;

  MachineryAllocationRecord? _allocation;
  Map<String, dynamic>? _preWorkReport;
  Map<String, dynamic>? _completionReport;
  CompletionReviewSummary? _reviewSummary;
  List<MachineryBookingHistoryEvent> _history = const [];

  final Map<String, Map<String, dynamic>> _siteDocsByDocId = {};
  final Map<String, Uint8List> _downloadedBytes = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String get _effectiveSiteId =>
      widget.siteId.isNotEmpty ? widget.siteId : (_allocation?.siteId ?? '');

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final allocRes = await _bookingRepo.getAllocationDetail(widget.allocationId);
    MachineryAllocationRecord? alloc;
    String? err;
    allocRes.fold(
      (f) => err = f.message,
      (a) => alloc = a,
    );
    final effectiveSiteId =
        widget.siteId.isNotEmpty ? widget.siteId : (alloc?.siteId ?? '');

    final preRes = await _bookingRepo.getEvidenceReport(
      widget.allocationId,
      reportKind: 'pre-work-report',
    );
    final compRes = await _bookingRepo.getEvidenceReport(
      widget.allocationId,
      reportKind: 'completion-report',
    );
    final reviewRes = await _bookingRepo.getCompletionReview(widget.allocationId);
    final histRes = await _bookingRepo.getAllocationHistory(widget.allocationId);
    final docsRes = effectiveSiteId.isNotEmpty
        ? await _onboardingRepo.listSiteDocuments(effectiveSiteId)
        : null;

    if (!mounted) return;

    Map<String, dynamic>? preReport;
    preRes.fold((_) {}, (d) {
      if (d['report'] is Map<String, dynamic>) {
        preReport = d['report'] as Map<String, dynamic>;
      }
    });

    Map<String, dynamic>? compReport;
    compRes.fold((_) {}, (d) {
      if (d['report'] is Map<String, dynamic>) {
        compReport = d['report'] as Map<String, dynamic>;
      }
    });

    CompletionReviewSummary? summary;
    reviewRes.fold((_) {}, (s) {
      summary = s;
    });

    List<MachineryBookingHistoryEvent> history = const [];
    histRes.fold((_) {}, (h) {
      history = h;
    });

    _siteDocsByDocId.clear();
    docsRes?.fold((_) {}, (docs) {
      for (final doc in docs) {
        final docId = doc['documentId']?.toString() ?? '';
        if (docId.isNotEmpty) {
          _siteDocsByDocId[docId] = doc;
        }
      }
    });

    setState(() {
      _allocation = alloc;
      _preWorkReport = preReport;
      _completionReport = compReport;
      _reviewSummary = summary;
      _history = history;
      _error = alloc == null ? err : null;
      _loading = false;
    });

    await Future.wait([
      _prefetchImagesForReport(_preWorkReport),
      _prefetchImagesForReport(_completionReport),
    ]);
  }

  Map<String, dynamic>? _latestRevision(Map<String, dynamic>? report) {
    if (report == null) return null;
    final revs = report['revisions'];
    if (revs is List && revs.isNotEmpty && revs.last is Map<String, dynamic>) {
      return revs.last as Map<String, dynamic>;
    }
    final draft = report['draft'];
    if (draft is Map<String, dynamic>) return draft;
    return null;
  }

  Future<void> _prefetchImagesForReport(Map<String, dynamic>? report) async {
    final rev = _latestRevision(report);
    final siteId = _effectiveSiteId;
    if (rev == null || siteId.isEmpty) return;

    final docIds = <String>{};
    for (final key in const ['sitePhotos', 'conditionPhotos']) {
      if (rev[key] is List) {
        for (final item in rev[key] as List) {
          if (item is Map && item['documentId'] != null) {
            docIds.add(item['documentId'].toString());
          }
        }
      }
    }
    for (final key in const [
      'hourMeterPhotoDocumentId',
      'odometerPhotoDocumentId',
    ]) {
      final v = rev[key]?.toString();
      if (v != null && v.isNotEmpty) docIds.add(v);
    }

    final toFetch = docIds.where(
      (id) => !_downloadedBytes.containsKey(id) && _siteDocsByDocId[id] != null,
    );
    await Future.wait(
      toFetch.map((docId) async {
        final linkId = _siteDocsByDocId[docId]?['id']?.toString();
        if (linkId == null || linkId.isEmpty) return;
        final res = await _onboardingRepo.downloadSiteDocumentBytes(
          siteId: _effectiveSiteId,
          linkId: linkId,
          disposition: 'inline',
        );
        res.fold((_) {}, (bytes) {
          _downloadedBytes[docId] = bytes;
        });
      }),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openDocPreview(String docId, {String? fallbackTitle}) async {
    final meta = _siteDocsByDocId[docId];
    final linkId = meta?['id']?.toString();
    final fileName = meta?['fileName']?.toString() ??
        meta?['title']?.toString() ??
        fallbackTitle ??
        'Document';
    final contentType = meta?['contentType']?.toString() ?? '';
    final isPdf = contentType.toLowerCase().contains('pdf') ||
        fileName.toLowerCase().endsWith('.pdf');

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: fileName,
          fileName: fileName,
          isPdf: isPdf,
          isImage: !isPdf,
          fetchBytes: () async {
            final cached = _downloadedBytes[docId];
            if (cached != null) return cached;
            if (linkId == null || linkId.isEmpty) {
              throw Exception('Document link not found for preview.');
            }
            final res = await _onboardingRepo.downloadSiteDocumentBytes(
              siteId: _effectiveSiteId,
              linkId: linkId,
              disposition: 'inline',
            );
            return res.fold(
              (f) => throw Exception(f.message),
              (bytes) {
                _downloadedBytes[docId] = bytes;
                return bytes;
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _submitReviewDecision(String decision) async {
    final report = _completionReport;
    final rev = _latestRevision(report);
    final reportId = report?['id']?.toString() ?? '';
    final revisionNum = (rev?['revision'] as num?)?.toInt() ??
        (report?['currentRevision'] as num?)?.toInt() ??
        0;
    final contentHash = rev?['contentHash']?.toString() ?? '';

    if (reportId.isEmpty || revisionNum < 1 || contentHash.length != 64) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Completion report revision/hash is not available yet. Please refresh.',
          ),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    String? remarks;
    if (decision == 'ACCEPT_AND_CLOSE') {
      final (confirmed, text) = await showOptionalRemarksSheet(
        context,
        title: 'Accept & Close Work',
        label: 'Acceptance Remarks (optional)',
        confirmLabel: 'Accept & Close',
      );
      if (!confirmed || !mounted) return;
      remarks = text;
    } else {
      final title = decision == 'RETURN_FOR_CORRECTION'
          ? 'Return Report for Correction'
          : 'Open Completion Dispute';
      final confirmLabel =
          decision == 'RETURN_FOR_CORRECTION' ? 'Return Report' : 'Open Dispute';
      final color = decision == 'RETURN_FOR_CORRECTION'
          ? Colors.orange
          : AppPalette.danger;
      remarks = await showMinLengthReasonSheet(
        context,
        title: title,
        label: 'Remarks (min 10 chars) *',
        hint: decision == 'RETURN_FOR_CORRECTION'
            ? 'Explain what needs to be corrected...'
            : 'Describe the discrepancy observed at the site...',
        confirmLabel: confirmLabel,
        confirmColor: color,
      );
      if (remarks == null || !mounted) return;
    }

    setState(() {
      _acting = true;
      _activeAction = decision;
    });

    final res = await _bookingRepo.submitCompletionReview(
      widget.allocationId,
      reportId: reportId,
      revision: revisionNum,
      contentHash: contentHash,
      decision: decision,
      remarks: remarks,
      idempotencyKey: const Uuid().v4(),
    );

    if (!mounted) return;
    setState(() {
      _acting = false;
      _activeAction = null;
    });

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
            content: Text('Review submitted: ${_formatLabel(decision)}'),
            backgroundColor: AppPalette.success,
          ),
        );
        await _loadAll();
      },
    );
  }

  Future<void> _resolveDispute() async {
    final result = await showResolveDisputeSheet(context);
    if (result == null || !mounted) return;

    setState(() {
      _acting = true;
      _activeAction = 'DISPUTE_RESOLVE';
    });

    final res = await _bookingRepo.resolveCompletionDispute(
      widget.allocationId,
      decision: result.decision,
      remarks: result.remarks,
      idempotencyKey: const Uuid().v4(),
    );

    if (!mounted) return;
    setState(() {
      _acting = false;
      _activeAction = null;
    });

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
              result.decision == 'DISPUTE_ACCEPT'
                  ? 'Dispute resolved — work accepted.'
                  : 'Dispute resolved — correction requested.',
            ),
            backgroundColor: AppPalette.success,
          ),
        );
        await _loadAll();
      },
    );
  }

  String _formatLabel(String raw) {
    return raw
        .replaceAll('_', ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    final dt = DateTime.tryParse(raw)?.toLocal();
    return dt == null ? raw : _df.format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final reviewStatus = (_reviewSummary?.completionReviewStatus ??
            _allocation?.completionReviewStatus ??
            'NONE')
        .toUpperCase();
    final closureComplete =
        _reviewSummary?.closureComplete ?? _allocation?.isClosureComplete ?? false;
    final isWorkAccepted = reviewStatus == 'ACCEPTED' ||
        (_reviewSummary?.workAcceptedAt?.isNotEmpty == true) ||
        (_allocation?.isWorkAccepted == true);
    final canReview = widget.isReviewer &&
        (reviewStatus == 'PENDING_REVIEW' ||
            (_allocation?.awaitingRequesterReview == true &&
                reviewStatus != 'ACCEPTED' &&
                reviewStatus != 'RETURNED' &&
                reviewStatus != 'DISPUTED'));
    final canResolveDispute =
        widget.allowDisputeResolve && reviewStatus == 'DISPUTED';

    return Scaffold(
      appBar: AppCommonAppBar(
        title: _allocation?.code.isNotEmpty == true
            ? _allocation!.code
            : 'Completion Review',
        subtitle: 'Evidence & Closure Verification',
        badgeText: closureComplete
            ? 'Closed'
            : isWorkAccepted
                ? 'Work Accepted'
                : _formatLabel(reviewStatus),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadAll,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      bottomNavigationBar: (canReview || canResolveDispute)
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: canReview
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppButton(
                            text: 'Accept & Close',
                            icon: Icons.check_circle_outline_rounded,
                            backgroundColor: AppPalette.success,
                            isLoading:
                                _acting && _activeAction == 'ACCEPT_AND_CLOSE',
                            onPressed: _acting
                                ? null
                                : () =>
                                    _submitReviewDecision('ACCEPT_AND_CLOSE'),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  text: 'Return',
                                  icon: Icons.replay_outlined,
                                  isOutlined: true,
                                  backgroundColor: Colors.orange,
                                  isLoading: _acting &&
                                      _activeAction == 'RETURN_FOR_CORRECTION',
                                  onPressed: _acting
                                      ? null
                                      : () => _submitReviewDecision(
                                            'RETURN_FOR_CORRECTION',
                                          ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppButton(
                                  text: 'Dispute',
                                  icon: Icons.gavel_outlined,
                                  isOutlined: true,
                                  backgroundColor: AppPalette.danger,
                                  isLoading: _acting &&
                                      _activeAction == 'DISPUTE_OPENED',
                                  onPressed: _acting
                                      ? null
                                      : () => _submitReviewDecision(
                                            'DISPUTE_OPENED',
                                          ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : AppButton(
                        text: 'Resolve Dispute',
                        icon: Icons.gavel_rounded,
                        backgroundColor: Colors.indigo,
                        isLoading:
                            _acting && _activeAction == 'DISPUTE_RESOLVE',
                        onPressed: _acting ? null : _resolveDispute,
                      ),
              ),
            )
          : null,
      body: _loading && _allocation == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _allocation == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: _loadAll,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    if (_loading) const LinearProgressIndicator(minHeight: 2),
                    if (widget.isReviewer && reviewStatus == 'RETURNED')
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Text(
                          'Returned for correction — waiting for Machinery to submit a revised report.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: _buildClosureHeader(reviewStatus, closureComplete),
                    ),
                    TabBar(
                      controller: _tabController,
                      tabs: const [
                        Tab(text: 'Before (Pre-Work)'),
                        Tab(text: 'After (Completion)'),
                        Tab(text: 'Reviews & History'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildReportTab(_preWorkReport, isCompletion: false),
                          _buildReportTab(_completionReport, isCompletion: true),
                          _buildReviewsAndHistoryTab(),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildClosureHeader(String reviewStatus, bool closureComplete) {
    final pre = _latestRevision(_preWorkReport);
    final comp = _latestRevision(_completionReport);
    final preHm = pre?['hourMeterReading']?.toString();
    final compHm = comp?['hourMeterReading']?.toString();
    final preOdo = pre?['odometerReading']?.toString();
    final compOdo = comp?['odometerReading']?.toString();

    final isAcceptedOrClosed = closureComplete ||
        reviewStatus == 'ACCEPTED' ||
        (_reviewSummary?.workAcceptedAt?.isNotEmpty == true) ||
        (_allocation?.isWorkAccepted == true);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isAcceptedOrClosed
            ? AppPalette.success.withValues(alpha: 0.08)
            : Colors.blueGrey.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isAcceptedOrClosed
              ? AppPalette.success.withValues(alpha: 0.4)
              : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _chip(
                closureComplete
                    ? 'Closed'
                    : isAcceptedOrClosed
                        ? 'Work Accepted'
                        : 'Closure Pending',
                isAcceptedOrClosed ? AppPalette.success : Colors.orange,
              ),
              _chip(
                'Review: ${_formatLabel(reviewStatus)}',
                reviewStatus == 'ACCEPTED'
                    ? AppPalette.success
                    : reviewStatus == 'DISPUTED'
                        ? AppPalette.danger
                        : Colors.indigo,
              ),
              if (_reviewSummary?.rebookingBlocked == true)
                _chip('Rebooking Blocked', AppPalette.danger),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Work Accepted: ${_formatDate(_reviewSummary?.workAcceptedAt ?? _allocation?.workAcceptedAt)}',
                  style: const TextStyle(fontSize: 11.5),
                ),
              ),
            ],
          ),
          // Temporarily hidden: physical return flow is disabled for now.
          // Text(
          //   'Return Confirmed: ${_formatDate(_reviewSummary?.returnConfirmedAt ?? _allocation?.returnConfirmedAt)}',
          //   style: const TextStyle(fontSize: 11.5),
          // ),
          if (preHm != null || compHm != null || preOdo != null || compOdo != null) ...[
            const Divider(height: 14),
            Row(
              children: [
                if (preHm != null || compHm != null)
                  Expanded(
                    child: Text(
                      'Hour Meter: ${preHm ?? '—'} → ${compHm ?? '—'}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (preOdo != null || compOdo != null)
                  Expanded(
                    child: Text(
                      'Odometer: ${preOdo ?? '—'} → ${compOdo ?? '—'}',
                      style: const TextStyle(
                        fontSize: 12,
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

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildReportTab(
    Map<String, dynamic>? report, {
    required bool isCompletion,
  }) {
    final rev = _latestRevision(report);
    if (report == null || rev == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            isCompletion
                ? 'No completion report submitted yet.'
                : 'No pre-work report submitted yet.',
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final sitePhotos = (rev['sitePhotos'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final condPhotos = (rev['conditionPhotos'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final damages = (rev['damageObservations'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final issues = (rev['issues'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final supportingIds = (rev['supportingDocumentIds'] as List? ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _detailCard('Report Info', [
          _kv('Status', _formatLabel(report['status']?.toString() ?? '')),
          _kv('Revision', '${rev['revision'] ?? report['currentRevision'] ?? 'Draft'}'),
          _kv('Observed At', _formatDate(rev['observedAt']?.toString())),
          if (rev['workLocationText'] != null)
            _kv('Location', rev['workLocationText'].toString()),
          if (rev['gpsLat'] != null && rev['gpsLng'] != null)
            _kv('GPS', '${rev['gpsLat']}, ${rev['gpsLng']}'),
          if (isCompletion && rev['completionState'] != null)
            _kv('Completion State', _formatLabel(rev['completionState'].toString())),
          if (isCompletion && rev['workDescription'] != null)
            _kv('Work Description', rev['workDescription'].toString()),
          if (isCompletion && rev['completedQuantity'] != null)
            _kv(
              'Completed Qty',
              '${rev['completedQuantity']} ${rev['completedQuantityUnit'] ?? ''}'
                  .trim(),
            ),
          if (rev['remarks'] != null && rev['remarks'].toString().isNotEmpty)
            _kv('Remarks', rev['remarks'].toString()),
        ]),
        _detailCard('Meters & Fluids', [
          if (rev['hourMeterReading'] != null)
            _kv(
              'Hour Meter',
              '${rev['hourMeterReading']} ${rev['hourMeterUnit'] ?? 'HOURS'}',
            ),
          if (rev['odometerReading'] != null)
            _kv(
              'Odometer',
              '${rev['odometerReading']} ${rev['odometerUnit'] ?? 'KM'}',
            ),
          if (rev['fuelObservation'] is Map)
            _kv(
              'Fuel',
              '${rev['fuelObservation']['level'] ?? '—'} ${rev['fuelObservation']['unit'] ?? ''} (${_formatLabel((rev['fuelObservation']['method'] ?? '').toString())})',
            ),
          if (rev['engineOilObservation'] is Map)
            _kv(
              'Engine Oil',
              _formatFluid(rev['engineOilObservation'] as Map),
            ),
          if (rev['hydraulicOilObservation'] is Map)
            _kv(
              'Hydraulic Oil',
              _formatFluid(rev['hydraulicOilObservation'] as Map),
            ),
          if (rev['coolantObservation'] is Map)
            _kv(
              'Coolant',
              _formatFluid(rev['coolantObservation'] as Map),
            ),
        ]),
        if (sitePhotos.isNotEmpty)
          _photoCard(
            isCompletion ? 'Finished-Site Photos' : 'Site Photos',
            sitePhotos,
          ),
        if (condPhotos.isNotEmpty) _photoCard('Condition Photos', condPhotos),
        if (rev['hourMeterPhotoDocumentId'] != null ||
            rev['odometerPhotoDocumentId'] != null)
          _detailCard('Meter Photos', [
            if (rev['hourMeterPhotoDocumentId'] != null)
              _docTile(
                rev['hourMeterPhotoDocumentId'].toString(),
                'Hour Meter Photo',
              ),
            if (rev['odometerPhotoDocumentId'] != null)
              _docTile(
                rev['odometerPhotoDocumentId'].toString(),
                'Odometer Photo',
              ),
          ]),
        if (damages.isNotEmpty)
          _detailCard(
            'Damage Observations',
            damages
                .map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '[${_formatLabel((d['severity'] ?? '').toString())}] ${d['description'] ?? ''}',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                )
                .toList(),
          ),
        if (issues.isNotEmpty)
          _detailCard(
            'Reported Issues',
            issues
                .map(
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${i['unresolved'] == true ? '• [Unresolved]' : '• [Resolved]'} ${i['description'] ?? ''}',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                )
                .toList(),
          ),
        if (supportingIds.isNotEmpty)
          _detailCard(
            'Supporting Documents',
            supportingIds
                .map((id) => _docTile(id, 'Supporting Document'))
                .toList(),
          ),
      ],
    );
  }

  String _formatFluid(Map<dynamic, dynamic> raw) {
    final parts = <String>[
      if (raw['level'] != null) _formatLabel(raw['level'].toString()),
      if (raw['condition'] != null && raw['condition'].toString().isNotEmpty)
        raw['condition'].toString(),
      if (raw['notes'] != null && raw['notes'].toString().isNotEmpty)
        raw['notes'].toString(),
    ];
    return parts.isEmpty ? '—' : parts.join(' • ');
  }

  Widget _photoCard(String title, List<Map<String, dynamic>> photos) {
    return _detailCard(
      '$title (${photos.length})',
      [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: photos.map((p) {
            final docId = p['documentId']?.toString() ?? '';
            final caption = p['caption']?.toString();
            final bytes = _downloadedBytes[docId];
            return GestureDetector(
              onTap: docId.isEmpty
                  ? null
                  : () => _openDocPreview(docId, fallbackTitle: caption),
              child: SizedBox(
                width: 96,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: bytes != null
                          ? Image.memory(
                              bytes,
                              width: 96,
                              height: 80,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 96,
                              height: 80,
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.image_outlined,
                                color: Colors.grey,
                              ),
                            ),
                    ),
                    if (caption != null && caption.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          caption,
                          style: const TextStyle(fontSize: 10.5),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _docTile(String docId, String fallbackTitle) {
    final meta = _siteDocsByDocId[docId];
    final label =
        meta?['fileName']?.toString() ?? meta?['title']?.toString() ?? fallbackTitle;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.insert_drive_file_outlined, size: 20),
      title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.visibility_outlined, size: 19),
      onTap: () => _openDocPreview(docId, fallbackTitle: fallbackTitle),
    );
  }

  Widget _buildReviewsAndHistoryTab() {
    final reviews = _reviewSummary?.reviews ?? const [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _detailCard(
          'Completion Reviews (${reviews.length})',
          reviews.isEmpty
              ? [
                  const Text(
                    'No review decisions recorded yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ]
              : reviews
                  .map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rev ${r.revision} • ${_formatLabel(r.decision)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          if (r.remarks != null && r.remarks!.isNotEmpty)
                            Text(r.remarks!, style: const TextStyle(fontSize: 12)),
                          Text(
                            '${r.reviewerBasis ?? 'Reviewer'} • ${_formatDate(r.createdAt)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
        ),
        _detailCard(
          'Allocation History (${_history.length})',
          _history.isEmpty
              ? [
                  const Text(
                    'No allocation events recorded yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ]
              : _history
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatLabel(e.eventType),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                          ),
                          if (e.message != null && e.message!.isNotEmpty)
                            Text(e.message!, style: const TextStyle(fontSize: 12)),
                          Text(
                            [
                              if (e.actorName != null) e.actorName!,
                              _formatDate(e.createdAt),
                            ].join(' • '),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
        ),
      ],
    );
  }

  Widget _detailCard(String title, List<Widget> children) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
          ),
          const Divider(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _kv(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
