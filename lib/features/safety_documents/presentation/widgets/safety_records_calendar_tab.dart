import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_record_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_bloc.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_event.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_state.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/constants/safety_documents_strings.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/safety_record_detail_screen.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/safety_record_form_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';

class SafetyRecordsCalendarTab extends StatefulWidget {
  final String? siteId;
  final String? employeeId;
  final bool canUpload;
  final bool canEditMetadata;

  const SafetyRecordsCalendarTab({
    super.key,
    this.siteId,
    this.employeeId,
    this.canUpload = true,
    this.canEditMetadata = false,
  });

  @override
  State<SafetyRecordsCalendarTab> createState() =>
      _SafetyRecordsCalendarTabState();
}

class _SafetyRecordsCalendarTabState extends State<SafetyRecordsCalendarTab> {
  late DateTime _currentMonth;
  String? _selectedEmployeeId;
  final Map<String, int> _fetchedRecordDocCounts = <String, int>{};
  final Set<String> _fetchingRecordIds = <String>{};

  int _ownDocCount(SafetyRecordCalendarDay? day) {
    if (day == null || day.recordCount == 0) return 0;
    final recId = day.latestRecordId;
    if (recId != null &&
        recId.isNotEmpty &&
        _fetchedRecordDocCounts.containsKey(recId)) {
      return _fetchedRecordDocCounts[recId]!;
    }
    if (day.siteDocumentCount > 0 &&
        day.documentCount >= day.siteDocumentCount) {
      return day.documentCount - day.siteDocumentCount;
    }
    return day.documentCount;
  }

  void _prefetchRecordDocCounts(SafetyRecordCalendarEmployee? employee) {
    if (employee == null) return;
    final repo = ServiceLocator.instance.get<SafetyDocumentsRepository>();
    for (final day in employee.days.values) {
      if (day == null || day.recordCount == 0) continue;
      final recId = day.latestRecordId;
      if (recId == null || recId.isEmpty) continue;
      if (_fetchedRecordDocCounts.containsKey(recId) ||
          _fetchingRecordIds.contains(recId)) {
        continue;
      }
      _fetchingRecordIds.add(recId);
      repo.getSafetyRecordDocuments(recId).then((docs) {
        if (!mounted) return;
        setState(() {
          _fetchedRecordDocCounts[recId] = docs.length;
          _fetchingRecordIds.remove(recId);
        });
      }).catchError((_) {
        _fetchingRecordIds.remove(recId);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
    _selectedEmployeeId = widget.employeeId;
  }

  String get _monthParam => DateFormat('yyyy-MM').format(_currentMonth);

  void _fetchMonth({bool refreshSiteDocs = false}) {
    final siteId = widget.siteId;
    if (siteId == null || siteId.isEmpty) return;
    final bloc = context.read<SafetyDocumentsBloc>();
    bloc.add(
      LoadSafetyRecordsCalendarEvent(
        siteId: siteId,
        month: _monthParam,
        employeeId: widget.employeeId,
      ),
    );
    if (refreshSiteDocs || bloc.state.documents.isEmpty) {
      bloc.add(
        LoadRegisterDocumentsEvent(
          scopeType: RegisterScopeType.site,
          scopeId: siteId,
        ),
      );
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _currentMonth =
          DateTime(_currentMonth.year, _currentMonth.month + delta, 1);
    });
    _fetchMonth();
  }

  Future<void> _pickMonthYear() async {
    final now = DateTime.now();
    var selectedYear = _currentMonth.year;
    final selectedMonth = _currentMonth.month;
    final years = [for (var y = 2020; y <= now.year + 1; y++) y];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final picked = await showDialog<DateTime>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final theme = Theme.of(dialogCtx);
          return AlertDialog(
            title: const Text(SafetyDocumentsStrings.selectMonthYear),
            content: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: years.contains(selectedYear)
                        ? selectedYear
                        : now.year,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: years
                        .map(
                          (y) => DropdownMenuItem<int>(
                            value: y,
                            child: Text('$y'),
                          ),
                        )
                        .toList(),
                    onChanged: (y) {
                      if (y != null) setDialogState(() => selectedYear = y);
                    },
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 12,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.2,
                    ),
                    itemBuilder: (_, idx) {
                      final m = idx + 1;
                      final isSelected = m == selectedMonth;
                      return InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => Navigator.of(dialogCtx).pop(
                          DateTime(selectedYear, m, 1),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            months[idx],
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text('Cancel'),
              ),
            ],
          );
        },
      ),
    );

    if (picked != null && mounted) {
      setState(() => _currentMonth = picked);
      _fetchMonth();
    }
  }

  Color _statusColor(SafetyRecordCalendarDayStatus? status, ThemeData theme) {
    switch (status) {
      case SafetyRecordCalendarDayStatus.accepted:
        return const Color(0xFF16A34A);
      case SafetyRecordCalendarDayStatus.underReview:
        return const Color(0xFF0284C7);
      case SafetyRecordCalendarDayStatus.submitted:
        return const Color(0xFF4F46E5);
      case SafetyRecordCalendarDayStatus.returned:
        return const Color(0xFFEA580C);
      case SafetyRecordCalendarDayStatus.draft:
        return theme.colorScheme.onSurfaceVariant;
      case SafetyRecordCalendarDayStatus.missing:
        return const Color(0xFFF43F5E);
      case null:
        return theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5);
    }
  }

  void _openDocumentViewer(
    BuildContext context,
    SafetyDocument doc,
  ) {
    final repo = ServiceLocator.instance.get<SafetyDocumentsRepository>();
    final recordId = (doc.safetyRecordId ?? '').trim();
    if (recordId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Safety record ID not available for this document.'),
        ),
      );
      return;
    }
    final safeName = (doc.fileName != null && doc.fileName!.trim().isNotEmpty)
        ? doc.fileName!.trim()
        : 'doc_${doc.documentId.substring(0, doc.documentId.length.clamp(0, 8))}.${doc.isPdf ? 'pdf' : 'jpg'}';

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: doc.fileName ?? doc.title,
          fileName: safeName,
          isPdf: doc.isPdf,
          isImage: doc.isImage,
          fetchBytes: () => repo.downloadSafetyRecordDocumentBytes(
            recordId: recordId,
            documentId: doc.documentId,
          ),
        ),
      ),
    );
  }

  void _showDocumentsBottomSheet(
    BuildContext context,
    SafetyDocumentsState state,
    String dateLabel,
    List<SafetyDocument> docs,
  ) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    AppBottomSheet.show<void>(
      context,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.folder_open_rounded, size: 20, color: primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$dateLabel • Documents (${docs.length})',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.5,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final doc = docs[idx];
                    final isPdf = doc.isPdf;
                    final iconColor = isPdf ? const Color(0xFFDC2626) : primary;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        _openDocumentViewer(context, doc);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: iconColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                isPdf
                                    ? Icons.picture_as_pdf_outlined
                                    : Icons.image_outlined,
                                color: iconColor,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doc.fileName ?? doc.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    (doc.safetyRecordId ?? '').isNotEmpty
                                        ? 'Safety Record Evidence • Tap to view'
                                        : 'Site Document • Tap to view',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, size: 20),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openUploadForDate(
    BuildContext context,
    SafetyDocumentsBloc bloc,
    SafetyDocumentsState state,
    DateTime cellDate,
  ) async {
    final scopeId = state.activeScopeId ?? widget.siteId ?? '';
    if (scopeId.isEmpty) return;
    final created = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute<dynamic>(
        builder: (_) => BlocProvider<SafetyDocumentsBloc>.value(
          value: bloc,
          child: SafetyRecordFormScreen(
            siteId: scopeId,
            initialWorkDate: cellDate,
          ),
        ),
      ),
    );
    if (created != null && mounted) {
      _fetchMonth();
    }
  }

  void _showRecordsBottomSheet(
    BuildContext context,
    SafetyDocumentsBloc bloc,
    String dateLabel,
    List<SafetyRecord> records,
  ) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    AppBottomSheet.show<void>(
      context,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.assignment_outlined, size: 20, color: primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$dateLabel • Records (${records.length})',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: records.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final rec = records[idx];
                    final typeLabel = rec.recordTypeName?.isNotEmpty == true
                        ? rec.recordTypeName!
                        : (rec.recordTypeKey?.isNotEmpty == true
                            ? rec.recordTypeKey!
                            : 'Safety Record');
                    final meta = [
                      if (rec.shiftKey?.isNotEmpty == true) rec.shiftKey!,
                      if (rec.zone?.isNotEmpty == true) rec.zone!,
                      if (rec.floor?.isNotEmpty == true) rec.floor!,
                      if (rec.workActivity?.isNotEmpty == true)
                        rec.workActivity!,
                    ].join(' • ');
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                BlocProvider<SafetyDocumentsBloc>.value(
                              value: bloc,
                              child: SafetyRecordDetailScreen(record: rec),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant
                                .withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.description_outlined,
                                color: primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    typeLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    meta.isNotEmpty
                                        ? '${rec.status.label} • $meta'
                                        : rec.status.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, size: 20),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openRecordsAction(
    BuildContext context,
    SafetyDocumentsBloc bloc,
    SafetyDocumentsState state,
    String dateStr,
    String dateLabel,
    SafetyRecordCalendarDay? day,
  ) async {
    final records = <SafetyRecord>[];
    final scopeId = state.activeScopeId ?? widget.siteId ?? '';
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      ),
    );
    try {
      final repo = ServiceLocator.instance.get<SafetyDocumentsRepository>();
      if (scopeId.isNotEmpty) {
        final res = await repo.listSafetyRecords(
          siteId: scopeId,
          workDateFrom: dateStr,
          workDateTo: dateStr,
          limit: 50,
        );
        records.addAll(res.items);
      }
      if (records.isEmpty && (day?.latestRecordId ?? '').isNotEmpty) {
        final detail = await repo.getSafetyRecordDetail(day!.latestRecordId!);
        records.add(detail);
      }
    } catch (_) {
      // Leave records empty so user sees feedback snackbar.
    } finally {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    if (!context.mounted) return;
    if (records.isNotEmpty) {
      _showRecordsBottomSheet(context, bloc, dateLabel, records);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No safety records found for this date.')),
      );
    }
  }

  Future<void> _openDocumentsAction(
    BuildContext context,
    SafetyDocumentsBloc bloc,
    SafetyDocumentsState state,
    DateTime cellDate,
    String dateStr,
    String dateLabel,
    SafetyRecordCalendarDay? day,
  ) async {
    final combined = <SafetyDocument>[];
    final recordId = day?.latestRecordId;
    final needsRecordFetch = recordId != null &&
        recordId.isNotEmpty &&
        (day?.recordCount ?? 0) > 0;

    if (needsRecordFetch) {
      unawaited(
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        ),
      );
      try {
        final repo = ServiceLocator.instance.get<SafetyDocumentsRepository>();
        final recordDocs = await repo.getSafetyRecordDocuments(recordId);
        final seenDocIds = <String>{};
        for (final rd in recordDocs) {
          if (seenDocIds.add(rd.documentId)) {
            combined.add(rd);
          }
        }
        if (mounted) {
          setState(() => _fetchedRecordDocCounts[recordId] = combined.length);
        }
      } catch (_) {
        // Leave combined empty so user sees the empty snackbar.
      } finally {
        if (context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
      }
    }

    if (!context.mounted) return;
    if (combined.isNotEmpty) {
      _showDocumentsBottomSheet(context, state, dateLabel, combined);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(SafetyDocumentsStrings.noDocumentsFound),
        ),
      );
    }
  }

  void _showDayDetails(
    BuildContext context,
    DateTime cellDate,
    String dateStr,
    String dateLabel,
    SafetyRecordCalendarDay? day,
    SafetyRecordCalendarEmployee employee,
    SafetyDocumentsState state,
  ) {
    final theme = Theme.of(context);
    final bloc = context.read<SafetyDocumentsBloc>();
    final statusColor = _statusColor(day?.status, theme);
    final statusText = day?.status?.label ??
        (day?.rawStatus.isNotEmpty == true ? day!.rawStatus : 'No Record');
    final displayRecordCount = day?.recordCount ?? 0;
    final hasAnyRecords = displayRecordCount > 0;
    final displayDocCount = _ownDocCount(day);
    final hasAnyDocs = displayDocCount > 0;
    final scopeId = state.activeScopeId ?? widget.siteId ?? '';

    AppBottomSheet.show<void>(
      context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${employee.displayName} (${employee.employeeCode})',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    statusText,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: hasAnyRecords
                        ? () {
                            Navigator.pop(ctx);
                            _openRecordsAction(
                              context,
                              bloc,
                              state,
                              dateStr,
                              dateLabel,
                              day,
                            );
                          }
                        : null,
                    child: _SummaryPill(
                      label: SafetyDocumentsStrings.recordsCountLabel,
                      value: '$displayRecordCount',
                      color: theme.colorScheme.primary,
                      subtitle: hasAnyRecords
                          ? SafetyDocumentsStrings.tapToView
                          : '',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: hasAnyDocs
                        ? () {
                            Navigator.pop(ctx);
                            _openDocumentsAction(
                              context,
                              bloc,
                              state,
                              cellDate,
                              dateStr,
                              dateLabel,
                              day,
                            );
                          }
                        : null,
                    child: _SummaryPill(
                      label: SafetyDocumentsStrings.documentsCountLabel,
                      value: '$displayDocCount',
                      color: const Color(0xFF059669),
                      subtitle: hasAnyDocs
                          ? SafetyDocumentsStrings.tapToView
                          : '',
                    ),
                  ),
                ),
              ],
            ),
            if (hasAnyRecords ||
                hasAnyDocs ||
                (widget.canUpload && scopeId.isNotEmpty)) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  if (hasAnyRecords)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openRecordsAction(
                            context,
                            bloc,
                            state,
                            dateStr,
                            dateLabel,
                            day,
                          );
                        },
                        icon: const Icon(Icons.assignment_outlined, size: 18),
                        label: Text(
                          displayRecordCount == 1
                              ? 'View Record'
                              : 'View Records ($displayRecordCount)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                  else if (hasAnyDocs)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openDocumentsAction(
                            context,
                            bloc,
                            state,
                            cellDate,
                            dateStr,
                            dateLabel,
                            day,
                          );
                        },
                        icon: const Icon(Icons.description_outlined, size: 18),
                        label: Text(
                          displayDocCount == 1
                              ? SafetyDocumentsStrings.viewDocument
                              : 'View Docs ($displayDocCount)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  if ((hasAnyRecords || hasAnyDocs) &&
                      widget.canUpload &&
                      scopeId.isNotEmpty)
                    const SizedBox(width: 10),
                  if (widget.canUpload && scopeId.isNotEmpty)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openUploadForDate(context, bloc, state, cellDate);
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('New Record'),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gridBorderColor = theme.colorScheme.outline.withValues(alpha: 0.22);
    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return BlocBuilder<SafetyDocumentsBloc, SafetyDocumentsState>(
      builder: (context, state) {
        final calendar = state.calendarData;
        final items = calendar?.items ?? const <SafetyRecordCalendarEmployee>[];

        SafetyRecordCalendarEmployee? activeEmployee;
        if (items.isNotEmpty) {
          activeEmployee = items.firstWhere(
            (e) => e.employeeId == _selectedEmployeeId,
            orElse: () => items.first,
          );
          _prefetchRecordDocCounts(activeEmployee);
        }

        final daysInMonth =
            DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
        final firstWeekday = _currentMonth.weekday % 7;
        final totalCells = ((firstWeekday + daysInMonth + 6) ~/ 7) * 7;
        final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

        return RefreshIndicator(
          onRefresh: () async {
            final bloc = context.read<SafetyDocumentsBloc>();
            _fetchMonth(refreshSiteDocs: true);
            await bloc.stream.firstWhere((s) => !s.isLoadingCalendar);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                SafetyDocumentsStrings.uploadCalendarTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (items.length > 1) ...[
                DropdownButtonFormField<String>(
                  initialValue: activeEmployee?.employeeId,
                  decoration: const InputDecoration(
                    labelText: 'Employee',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items: items
                      .map(
                        (e) => DropdownMenuItem<String>(
                          value: e.employeeId,
                          child: Text(
                            '${e.displayName} (${e.employeeCode})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedEmployeeId = val);
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
              Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: gridBorderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            onPressed: () => _changeMonth(-1),
                            icon: const Icon(
                              Icons.chevron_left_rounded,
                              size: 18,
                            ),
                            label:
                                const Text(SafetyDocumentsStrings.prevMonth),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: _pickMonthYear,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    DateFormat('MMMM yyyy')
                                        .format(_currentMonth),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 18,
                                    color: theme.colorScheme.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _changeMonth(1),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(SafetyDocumentsStrings.nextMonth),
                                SizedBox(width: 2),
                                Icon(Icons.chevron_right_rounded, size: 18),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (state.isLoadingCalendar)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 6),
                          child: LinearProgressIndicator(minHeight: 2),
                        ),
                      if (state.calendarError != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            state.calendarError!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: gridBorderColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.35),
                                border: Border(
                                  bottom: BorderSide(color: gridBorderColor),
                                ),
                              ),
                              child: Row(
                                children: [
                                  for (var i = 0; i < weekdays.length; i++)
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          border: i > 0
                                              ? Border(
                                                  left: BorderSide(
                                                    color: gridBorderColor,
                                                  ),
                                                )
                                              : null,
                                        ),
                                        child: Center(
                                          child: Text(
                                            weekdays[i],
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: theme.colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            for (var week = 0; week < totalCells ~/ 7; week++)
                              Container(
                                decoration: BoxDecoration(
                                  border: week > 0
                                      ? Border(
                                          top: BorderSide(
                                            color: gridBorderColor,
                                          ),
                                        )
                                      : null,
                                ),
                                child: Row(
                                  children: [
                                    for (var col = 0; col < 7; col++)
                                      Expanded(
                                        child: Builder(
                                          builder: (context) {
                                            final cellIndex = week * 7 + col;
                                            final dayOffset =
                                                cellIndex - firstWeekday + 1;
                                            final cellDate = DateTime(
                                              _currentMonth.year,
                                              _currentMonth.month,
                                              dayOffset,
                                            );
                                            final isCurrentMonth =
                                                cellDate.month ==
                                                        _currentMonth.month &&
                                                    cellDate.year ==
                                                        _currentMonth.year;
                                            final dayNum = cellDate.day
                                                .toString()
                                                .padLeft(2, '0');
                                            final dateStr =
                                                DateFormat('yyyy-MM-dd')
                                                    .format(cellDate);
                                            final isToday = isCurrentMonth &&
                                                dateStr == todayStr;
                                            final isFuture = isCurrentMonth &&
                                                dateStr.compareTo(todayStr) > 0;

                                            final dayInfo = isCurrentMonth
                                                ? activeEmployee?.days[dayNum]
                                                : null;
                                            final status = dayInfo?.status;
                                            final code = !isCurrentMonth
                                                ? ''
                                                : (status?.shortCode ?? '—');
                                            final codeColor =
                                                _statusColor(status, theme);
                                            final docCount =
                                                dayInfo?.recordCount ?? 0;

                                            return InkWell(
                                              onTap: isCurrentMonth &&
                                                      !isFuture &&
                                                      activeEmployee != null
                                                  ? () => _showDayDetails(
                                                        context,
                                                        cellDate,
                                                        dateStr,
                                                        DateFormat(
                                                          'dd MMM yyyy',
                                                        ).format(cellDate),
                                                        dayInfo,
                                                        activeEmployee!,
                                                        state,
                                                      )
                                                  : null,
                                              child: Container(
                                                height: 52,
                                                decoration: BoxDecoration(
                                                  color: isToday
                                                      ? theme
                                                          .colorScheme.primary
                                                          .withValues(
                                                          alpha: 0.08,
                                                        )
                                                      : null,
                                                  border: col > 0
                                                      ? Border(
                                                          left: BorderSide(
                                                            color:
                                                                gridBorderColor,
                                                          ),
                                                        )
                                                      : null,
                                                ),
                                                child: Stack(
                                                  children: [
                                                    Positioned(
                                                      top: 3,
                                                      left: 4,
                                                      child: Text(
                                                        dayNum,
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              isCurrentMonth
                                                                  ? FontWeight
                                                                      .w700
                                                                  : FontWeight
                                                                      .w400,
                                                          color: isCurrentMonth
                                                              ? (isToday
                                                                  ? theme
                                                                      .colorScheme
                                                                      .primary
                                                                  : theme
                                                                      .colorScheme
                                                                      .onSurface)
                                                              : theme
                                                                  .colorScheme
                                                                  .onSurfaceVariant
                                                                  .withValues(
                                                                    alpha: 0.4,
                                                                  ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (isCurrentMonth &&
                                                        docCount > 0)
                                                      Positioned(
                                                        top: 3,
                                                        right: 4,
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 4,
                                                            vertical: 1,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: codeColor
                                                                .withValues(
                                                              alpha: 0.14,
                                                            ),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              6,
                                                            ),
                                                          ),
                                                          child: Text(
                                                            '$docCount',
                                                            style: TextStyle(
                                                              fontSize: 8.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: codeColor,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    if (code.isNotEmpty)
                                                      Center(
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                            top: 8,
                                                          ),
                                                          child: Text(
                                                            code,
                                                            style: TextStyle(
                                                              fontSize: 11.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: codeColor,
                                                            ),
                                                          ),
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
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: SafetyRecordCalendarDayStatus.values.map((s) {
                          final color = _statusColor(s, theme);
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${s.shortCode}: ${s.label}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10.5,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              if (activeEmployee != null) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _TotalChip(
                      label: 'Accepted',
                      count: activeEmployee.totals.accepted,
                      color: const Color(0xFF16A34A),
                    ),
                    _TotalChip(
                      label: 'Submitted',
                      count: activeEmployee.totals.submitted,
                      color: const Color(0xFF4F46E5),
                    ),
                    _TotalChip(
                      label: 'Under Review',
                      count: activeEmployee.totals.underReview,
                      color: const Color(0xFF0284C7),
                    ),
                    _TotalChip(
                      label: 'Returned',
                      count: activeEmployee.totals.returned,
                      color: const Color(0xFFEA580C),
                    ),
                    _TotalChip(
                      label: 'Draft',
                      count: activeEmployee.totals.draft,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    _TotalChip(
                      label: 'Missing',
                      count: activeEmployee.totals.missing,
                      color: const Color(0xFFF43F5E),
                    ),
                    _TotalChip(
                      label: 'Total Records',
                      count: activeEmployee.days.values
                          .whereType<SafetyRecordCalendarDay>()
                          .fold<int>(0, (sum, d) => sum + d.recordCount),
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ] else if (!state.isLoadingCalendar &&
                  state.calendarError == null) ...[
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    SafetyDocumentsStrings.noCalendarData,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String? subtitle;

  const _SummaryPill({
    required this.label,
    required this.value,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAction = subtitle != null && subtitle!.isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              if (hasAction) ...[
                const SizedBox(width: 6),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            subtitle!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontSize: 10.5,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 15,
                            color: color,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TotalChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _TotalChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        '$label: $count',
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
