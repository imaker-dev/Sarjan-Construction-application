import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_inspection_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';

class InspectionReportDetailScreen extends StatefulWidget {
  final String reportId;

  const InspectionReportDetailScreen({super.key, required this.reportId});

  @override
  State<InspectionReportDetailScreen> createState() =>
      _InspectionReportDetailScreenState();
}

class _InspectionReportDetailScreenState
    extends State<InspectionReportDetailScreen> {
  final _repo = ServiceLocator.instance.get<MachineryInspectionRepository>();
  bool _loading = true;
  String? _error;
  InspectionReportDetail? _detail;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _repo.getReportDetail(widget.reportId);
      if (mounted) setState(() => _detail = res);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final df = DateFormat('dd MMM yyyy, hh:mm a');

    return Scaffold(
      appBar: AppCommonAppBar(
        title: _detail?.code.isNotEmpty == true
            ? _detail!.code
            : 'Inspection Report',
        subtitle: _detail?.purpose,
        badgeText: _detail?.status,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            )
          : _detail == null
          ? const SizedBox.shrink()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Report Summary',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _metaRow('Code', _detail!.code),
                          _metaRow('Purpose', _detail!.purpose),
                          _metaRow('Status', _detail!.status),
                          _metaRow(
                            'Checklist Items',
                            '${_detail!.checklistItems.length}',
                          ),
                          _metaRow('Revisions', '${_detail!.revisions.length}'),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    'Reviews (${_detail!.reviews.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_detail!.reviews.isEmpty)
                    const Text(
                      'No reviewer decisions yet.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    ..._detail!.reviews.map((r) {
                      final decision = (r['decision'] ?? r['status'] ?? '')
                          .toString();
                      final notes = (r['notes'] ?? r['reason'] ?? '')
                          .toString();
                      final reviewer = r['reviewer'] is Map
                          ? (r['reviewer']['displayName'] ?? '').toString()
                          : (r['reviewedByName'] ?? '').toString();
                      final createdAt = r['createdAt'] != null
                          ? DateTime.tryParse(r['createdAt'].toString())
                          : null;
                      final isAccepted = decision == 'ACCEPTED';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(
                            isAccepted
                                ? Icons.check_circle_rounded
                                : Icons.reply_rounded,
                            color: isAccepted
                                ? AppPalette.success
                                : AppPalette.warning,
                          ),
                          title: Text(
                            decision,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (reviewer.isNotEmpty)
                                Text('Reviewer: $reviewer'),
                              if (notes.isNotEmpty) Text(notes),
                              if (createdAt != null)
                                Text(
                                  df.format(createdAt.toLocal()),
                                  style: const TextStyle(fontSize: 11),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 18),
                  Text(
                    'Submitted Revisions (${_detail!.revisions.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_detail!.revisions.isEmpty)
                    const Text(
                      'No submitted revisions yet.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    ..._detail!.revisions.map((rev) {
                      final numRev =
                          rev['revisionNumber'] ?? rev['version'] ?? '';
                      final decl = (rev['declarationText'] ?? '').toString();
                      final submittedAt = rev['submittedAt'] != null
                          ? DateTime.tryParse(rev['submittedAt'].toString())
                          : null;
                      final snapshot = rev['snapshotJson'] is Map
                          ? rev['snapshotJson'] as Map
                          : (rev['payloadJson'] is Map
                                ? rev['payloadJson'] as Map
                                : null);
                      final answersCount = snapshot?['answers'] is List
                          ? (snapshot!['answers'] as List).length
                          : (snapshot?['answers'] is Map
                                ? (snapshot!['answers'] as Map).length
                                : null);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.history_rounded),
                          title: Text(
                            'Revision $numRev${answersCount != null ? ' • $answersCount answers' : ''}',
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (decl.isNotEmpty) Text(decl),
                              if (submittedAt != null)
                                Text(
                                  df.format(submittedAt.toLocal()),
                                  style: const TextStyle(fontSize: 11),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12.5),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : '—',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
