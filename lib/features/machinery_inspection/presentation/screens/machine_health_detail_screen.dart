import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machine_document_preview.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_inspection_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/constants/machinery_inspection_strings.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_report_detail_screen.dart';
import 'package:uuid/uuid.dart';

class MachineHealthDetailScreen extends StatefulWidget {
  final String machineId;
  final String? initialTitle;

  const MachineHealthDetailScreen({
    super.key,
    required this.machineId,
    this.initialTitle,
  });

  @override
  State<MachineHealthDetailScreen> createState() =>
      _MachineHealthDetailScreenState();
}

class _MachineHealthDetailScreenState extends State<MachineHealthDetailScreen> {
  final _repo = ServiceLocator.instance.get<MachineryInspectionRepository>();
  bool _loading = true;
  String? _error;

  Map<String, dynamic>? _machine;
  List<Map<String, dynamic>> _photos = const [];
  List<MachineDocumentItem> _documents = const [];
  Map<String, dynamic>? _readiness;
  Map<String, dynamic>? _readinessPreview;
  List<Map<String, dynamic>> _healthReports = const [];
  List<Map<String, dynamic>> _healthHistory = const [];
  List<MachineDamageReportItem> _damageReports = const [];
  List<MachineSafetyHoldItem> _holds = const [];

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
      final fDetail = _repo.getMachineDetail(widget.machineId);
      final fReadiness = _repo
          .getMachineReadiness(widget.machineId)
          .catchError((_) => <String, dynamic>{});
      final fPreview = _repo
          .getMachineReadinessPreview(widget.machineId)
          .catchError((_) => <String, dynamic>{});
      final fReports = _repo
          .getMachineHealthReports(widget.machineId)
          .catchError(
            (_) => (reports: <Map<String, dynamic>>[], nextCursor: null),
          );
      final fHistory = _repo
          .getMachineHealthHistory(widget.machineId)
          .catchError((_) => <Map<String, dynamic>>[]);
      final fInspHistory = _repo
          .getMachineInspectionHistory(widget.machineId)
          .catchError((_) => <Map<String, dynamic>>[]);
      final fDamage = _repo
          .listMachineDamageReports(widget.machineId)
          .catchError(
            (_) => (items: <MachineDamageReportItem>[], nextCursor: null),
          );
      final fHolds = _repo
          .listMachineHolds(widget.machineId)
          .catchError((_) => <MachineSafetyHoldItem>[]);

      final detail = await fDetail;
      final readiness = await fReadiness;
      final preview = await fPreview;
      final reports = await fReports;
      final history = await fHistory;
      final inspHistory = await fInspHistory;
      final damage = await fDamage;
      final holds = await fHolds;

      if (!mounted) return;
      setState(() {
        _machine = detail['machine'] is Map<String, dynamic>
            ? detail['machine'] as Map<String, dynamic>
            : detail;
        _photos = (detail['photos'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList();
        _documents = (detail['documents'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MachineDocumentItem.fromJson)
            .toList();
        _readiness = readiness;
        _readinessPreview = preview;
        _healthReports = reports.reports;
        _healthHistory = history.isNotEmpty ? history : inspHistory;
        _damageReports = damage.items;
        _holds = holds;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showReportDamageDialog() async {
    final descCtrl = TextEditingController();
    final actionCtrl = TextEditingController();
    String severity = 'MEDIUM';
    final photoIds = <String>[];
    bool uploading = false;
    bool submitting = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text(MachineryInspectionStrings.reportDamage),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: severity,
                  decoration: const InputDecoration(
                    labelText: 'Severity',
                    isDense: true,
                  ),
                  items: const ['LOW', 'MEDIUM', 'HIGH', 'CRITICAL']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => severity = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description (min 5 chars) *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: actionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Immediate Action (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: uploading
                          ? null
                          : () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(
                                source: ImageSource.camera,
                                imageQuality: 80,
                              );
                              if (picked == null) return;
                              setDialogState(() => uploading = true);
                              try {
                                final uploaded = await _repo.uploadPhoto(
                                  filePath: picked.path,
                                  siteId: _machine?['siteId']?.toString(),
                                );
                                setDialogState(
                                  () => photoIds.add(uploaded.documentId),
                                );
                              } finally {
                                setDialogState(() => uploading = false);
                              }
                            },
                      icon: uploading
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.camera_alt_outlined, size: 16),
                      label: Text('Add Photo (${photoIds.length})'),
                    ),
                  ],
                ),
                if (uploading) ...[
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(minHeight: 3),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: submitting
                  ? null
                  : () async {
                      if (descCtrl.text.trim().length < 5) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Description must be at least 5 characters.',
                            ),
                          ),
                        );
                        return;
                      }
                      setDialogState(() => submitting = true);
                      try {
                        await _repo.reportMachineDamage(widget.machineId, {
                          'severity': severity,
                          'description': descCtrl.text.trim(),
                          if (actionCtrl.text.trim().isNotEmpty)
                            'immediateAction': actionCtrl.text.trim(),
                          if (photoIds.isNotEmpty) 'photoDocumentIds': photoIds,
                          'observedAt': DateTime.now()
                              .toUtc()
                              .toIso8601String(),
                          'idempotencyKey': 'dmg-${const Uuid().v4()}',
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Damage report submitted.'),
                              backgroundColor: AppPalette.success,
                            ),
                          );
                          await _load();
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed: $e'),
                              backgroundColor: AppPalette.danger,
                            ),
                          );
                        }
                      } finally {
                        if (ctx.mounted) {
                          setDialogState(() => submitting = false);
                        }
                      }
                    },
              child: submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showApplyHoldDialog() async {
    final reasonCtrl = TextEditingController();
    bool submitting = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text(MachineryInspectionStrings.applyHold),
          content: TextField(
            controller: reasonCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Safety Hold Reason (min 10 chars) *',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppPalette.danger),
              onPressed: submitting
                  ? null
                  : () async {
                      if (reasonCtrl.text.trim().length < 10) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Reason must be at least 10 characters.',
                            ),
                          ),
                        );
                        return;
                      }
                      setDialogState(() => submitting = true);
                      try {
                        await _repo.applyMachineHold(
                          widget.machineId,
                          reason: reasonCtrl.text.trim(),
                          idempotencyKey: 'hold-${const Uuid().v4()}',
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Protective safety hold applied.'),
                              backgroundColor: AppPalette.warning,
                            ),
                          );
                          await _load();
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed: $e'),
                              backgroundColor: AppPalette.danger,
                            ),
                          );
                        }
                      } finally {
                        if (ctx.mounted) {
                          setDialogState(() => submitting = false);
                        }
                      }
                    },
              child: submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Apply Hold'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final df = DateFormat('dd MMM yyyy, hh:mm a');
    final name = (_machine?['name'] ?? widget.initialTitle ?? 'Machine')
        .toString();
    final code = (_machine?['code'] ?? '').toString();
    final status = (_machine?['status'] ?? '').toString();
    final readinessStatus =
        (_readiness?['status'] ??
                _readinessPreview?['status'] ??
                (_readiness?['ready'] == true ? 'READY' : null))
            ?.toString();

    return Scaffold(
      appBar: AppCommonAppBar(
        title: name,
        subtitle: code.isNotEmpty ? code : null,
        badgeText: status.isNotEmpty ? status : null,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showReportDamageDialog,
                  icon: const Icon(Icons.report_problem_outlined, size: 18),
                  label: const Text(MachineryInspectionStrings.reportDamage),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppPalette.danger,
                  ),
                  onPressed: _showApplyHoldDialog,
                  icon: const Icon(Icons.pan_tool_outlined, size: 18),
                  label: const Text(MachineryInspectionStrings.applyHold),
                ),
              ),
            ],
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_photos.isNotEmpty) ...[
                    Text(
                      'Photos (${_photos.length})',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 84,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _photos.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final url = (_photos[idx]['url'] ?? '').toString();
                          return MachineryImageThumbnail(
                            imagePath: url,
                            width: 84,
                            height: 84,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (_documents.isNotEmpty) ...[
                    Text(
                      'Documents (${_documents.length})',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ..._documents.map(
                      (doc) => Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          leading: const Icon(Icons.description_outlined),
                          title: Text(
                            doc.documentTypeName ??
                                doc.documentNumber ??
                                'Document',
                          ),
                          subtitle: Text(doc.fileName ?? ''),
                          trailing: const Icon(Icons.visibility_outlined),
                          onTap: () => openMachineDocumentPreview(
                            context,
                            machineId: widget.machineId,
                            siteId: (_machine?['siteId'] ?? '').toString(),
                            doc: doc,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (readinessStatus != null)
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Icon(
                          readinessStatus == 'READY'
                              ? Icons.verified_rounded
                              : Icons.warning_amber_rounded,
                          color: readinessStatus == 'READY'
                              ? AppPalette.success
                              : AppPalette.warning,
                        ),
                        title: Text('Readiness: $readinessStatus'),
                        subtitle: Text(
                          'Active Holds: ${_holds.length} • Open Damage: ${_damageReports.length}',
                        ),
                      ),
                    ),
                  Text(
                    'Safety Holds (${_holds.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_holds.isEmpty)
                    const Text(
                      'No safety holds.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    ..._holds.map(
                      (h) => Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          leading: const Icon(
                            Icons.lock_outline_rounded,
                            color: AppPalette.danger,
                          ),
                          title: Text(h.reason),
                          subtitle: Text(h.status),
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  Text(
                    'Damage Reports (${_damageReports.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_damageReports.isEmpty)
                    const Text(
                      'No damage reports.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    ..._damageReports.map(
                      (d) => Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          leading: const Icon(
                            Icons.build_circle_outlined,
                            color: AppPalette.warning,
                          ),
                          title: Text(d.description),
                          subtitle: Text('${d.severity} • ${d.status}'),
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  Text(
                    'Health Reports (${_healthReports.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_healthReports.isEmpty)
                    const Text(
                      'No health reports yet.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    ..._healthReports.map((r) {
                      final id = (r['id'] ?? '').toString();
                      final rCode = (r['code'] ?? 'Report').toString();
                      final rStatus = (r['status'] ?? '').toString();
                      final purpose = (r['purpose'] ?? '').toString();
                      return Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          leading: const Icon(Icons.assignment_outlined),
                          title: Text(rCode),
                          subtitle: Text('$purpose • $rStatus'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: id.isEmpty
                              ? null
                              : () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          InspectionReportDetailScreen(
                                            reportId: id,
                                          ),
                                    ),
                                  );
                                },
                        ),
                      );
                    }),
                  const SizedBox(height: 14),
                  Text(
                    'Health History (${_healthHistory.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_healthHistory.isEmpty)
                    const Text(
                      'No history events yet.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    ..._healthHistory.map((evt) {
                      final title =
                          (evt['eventType'] ??
                                  evt['kind'] ??
                                  evt['title'] ??
                                  'Event')
                              .toString();
                      final ts = evt['createdAt'] != null
                          ? DateTime.tryParse(evt['createdAt'].toString())
                          : null;
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.timeline_rounded, size: 18),
                        title: Text(title),
                        subtitle: ts != null
                            ? Text(df.format(ts.toLocal()))
                            : null,
                      );
                    }),
                ],
              ),
            ),
    );
  }
}
