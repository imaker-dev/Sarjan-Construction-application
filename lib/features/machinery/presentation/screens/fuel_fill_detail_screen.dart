import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_date_formatter.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_fuel_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/fuel_issue_actions_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

class FuelFillDetailScreen extends StatefulWidget {
  final FuelFillRecord record;
  final MachineRecord? machine;

  const FuelFillDetailScreen({
    super.key,
    required this.record,
    this.machine,
  });

  @override
  State<FuelFillDetailScreen> createState() => _FuelFillDetailScreenState();
}

class _FuelFillDetailScreenState extends State<FuelFillDetailScreen> {
  final _fuelRepo = ServiceLocator.instance.get<MachineryFuelRepository>();
  late FuelFillRecord _record;
  FuelFillRecord? _issue;
  FuelVoucher? _voucher;
  String? _voucherError;
  bool _loadingIssue = false;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
    _fetchIssueDetail();
  }

  Future<void> _fetchIssueDetail() async {
    final hasIssue = _record.issueId.isNotEmpty;
    final machineId = widget.machine?.id ?? _record.machineId;
    final hasMachine = machineId.isNotEmpty;
    if (!hasIssue && !hasMachine) return;

    setState(() => _loadingIssue = true);
    final issueFuture = hasIssue
        ? _fuelRepo.getIssue(_record.issueId)
        : Future.value(null);
    final voucherFuture = hasIssue
        ? _fuelRepo.getIssueVoucher(_record.issueId)
        : Future.value(null);
    final fillsFuture = hasMachine
        ? _fuelRepo.getMachineFills(machineId)
        : Future.value(null);

    final issueRes = await issueFuture;
    final voucherRes = await voucherFuture;
    final fillsRes = await fillsFuture;
    if (!mounted) return;

    setState(() {
      _loadingIssue = false;
      issueRes?.fold((_) {}, (issue) => _issue = issue);
      voucherRes?.fold(
        (failure) => _voucherError = failure.message,
        (voucher) {
          _voucher = voucher;
          _voucherError = null;
        },
      );
      fillsRes?.fold((_) {}, (fills) {
        for (final item in fills) {
          if ((_record.id.isNotEmpty && item.id == _record.id) ||
              (_record.issueId.isNotEmpty && item.issueId == _record.issueId)) {
            _record = item;
            break;
          }
        }
      });
    });
  }

  String _formatWords(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    return raw
        .toLowerCase()
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  String _formatLevel(FuelLevelObservation obs) {
    if (obs.percentVisual != null) return '${obs.percentVisual}%';
    if (obs.quantityLitres != null) return '${obs.quantityLitres} L';
    return obs.method.label;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = theme.colorScheme.onSurfaceVariant;
    final ackStatus = _issue?.acknowledgement ?? _record.acknowledgement;
    final showAck = _issue != null || _record.hasAcknowledgement;
    final ackColor = FuelIssueActionsSheet.ackColor(ackStatus);
    final voucherNo = (_issue?.voucherNumber.isNotEmpty ?? false)
        ? _issue!.voucherNumber
        : (_record.voucherNumber.isNotEmpty
            ? _record.voucherNumber
            : _record.issueCode);
    final machineLabel = widget.machine != null
        ? '${widget.machine!.code} • ${widget.machine!.name}'
        : [_record.machineCode, _record.machineName]
            .where((e) => (e ?? '').isNotEmpty)
            .join(' • ');
    final directReason =
        _issue?.directIssueReason ?? _record.directIssueReason;
    final hasGps = _record.geoLatitude != null && _record.geoLongitude != null;
    final evidenceCount = _record.totalEvidenceCount;
    final labeledPhotos = <({String label, FuelDocumentRef doc})>[
      if (_record.hourMeterPhotoDocument?.url?.isNotEmpty ?? false)
        (label: 'Hour Meter', doc: _record.hourMeterPhotoDocument!),
      if (_record.odometerPhotoDocument?.url?.isNotEmpty ?? false)
        (label: 'Odometer', doc: _record.odometerPhotoDocument!),
      if (_record.preFillLevelPhotoDocument?.url?.isNotEmpty ?? false)
        (label: 'Pre-Fill', doc: _record.preFillLevelPhotoDocument!),
      if (_record.postFillLevelPhotoDocument?.url?.isNotEmpty ?? false)
        (label: 'Post-Fill', doc: _record.postFillLevelPhotoDocument!),
      if (_record.fullTankEvidenceDocument?.url?.isNotEmpty ?? false)
        (label: 'Full Tank', doc: _record.fullTankEvidenceDocument!),
      for (var i = 0; i < _record.photoDocuments.length; i++)
        if (_record.photoDocuments[i].url?.isNotEmpty ?? false)
          (
            label: _record.photoDocuments.length == 1
                ? 'Fill Photo'
                : 'Fill Photo ${i + 1}',
            doc: _record.photoDocuments[i],
          ),
      for (var i = 0; i < _record.dispenserPhotoDocuments.length; i++)
        if (_record.dispenserPhotoDocuments[i].url?.isNotEmpty ?? false)
          (
            label: _record.dispenserPhotoDocuments.length == 1
                ? 'Dispenser'
                : 'Dispenser ${i + 1}',
            doc: _record.dispenserPhotoDocuments[i],
          ),
    ];

    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: primary,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(22),
              ),
            ),
            padding: EdgeInsets.fromLTRB(14, topPad + 8, 14, 14),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        voucherNo.isNotEmpty ? voucherNo : 'Fuel Fill Details',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      if (machineLabel.isNotEmpty)
                        Text(
                          machineLabel,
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
                  onTap: _loadingIssue ? null : _fetchIssueDetail,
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
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchIssueDetail,
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
            if (_loadingIssue)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                  child: LinearProgressIndicator(minHeight: 3),
                ),
              ),
            // Hero summary card
            _SectionCard(
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.local_gas_station_rounded,
                          color: primary,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_record.quantityLitres} L',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              AppDateFormatter.formatDateTimeFromIso(
                                _record.dispensedAt,
                              ),
                              style: TextStyle(fontSize: 12.5, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (_record.fuelType != null &&
                          _record.fuelType!.isNotEmpty)
                        _Badge(
                          label: _record.fuelType!,
                          color: AppPalette.primary,
                        ),
                      if (_record.sourceType != null &&
                          _record.sourceType!.isNotEmpty)
                        _Badge(
                          label: _formatWords(_record.sourceType),
                          color: Colors.indigo,
                        ),
                      if (_record.fullTankIndicator)
                        const _Badge(
                          label: 'Full Tank',
                          color: AppPalette.success,
                        ),
                      if (showAck)
                        _Badge(
                          label: ackStatus.label,
                          color: ackColor,
                        ),
                      if (_issue?.status.isNotEmpty ?? false)
                        _Badge(
                          label: _formatWords(_issue!.status),
                          color: _issue!.status == 'REVERSED'
                              ? AppPalette.danger
                              : AppPalette.success,
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Meters
            if (_record.hourMeterReading != null ||
                _record.odometerReading != null) ...[
              const SizedBox(height: 12),
              const _SectionTitle(title: 'Meter Readings'),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (_record.hourMeterReading != null)
                    Expanded(
                      child: _MetricCard(
                        isDark: isDark,
                        icon: Icons.timer_outlined,
                        label: 'Hour Meter',
                        value: '${_record.hourMeterReading} hrs',
                      ),
                    ),
                  if (_record.hourMeterReading != null &&
                      _record.odometerReading != null)
                    const SizedBox(width: 10),
                  if (_record.odometerReading != null)
                    Expanded(
                      child: _MetricCard(
                        isDark: isDark,
                        icon: Icons.speed_rounded,
                        label: 'Odometer',
                        value: '${_record.odometerReading} km',
                      ),
                    ),
                ],
              ),
            ],

            // Tank Levels
            if (_record.preFillLevel != null ||
                _record.postFillLevel != null) ...[
              const SizedBox(height: 14),
              const _SectionTitle(title: 'Tank Levels'),
              const SizedBox(height: 6),
              _SectionCard(
                isDark: isDark,
                child: Column(
                  children: [
                    if (_record.preFillLevel != null)
                      _DetailRow(
                        label: 'Pre-Fill',
                        value:
                            '${_formatLevel(_record.preFillLevel!)} (${_record.preFillLevel!.method.label})',
                      ),
                    if (_record.preFillLevel != null &&
                        _record.postFillLevel != null)
                      const Divider(height: 16),
                    if (_record.postFillLevel != null)
                      _DetailRow(
                        label: 'Post-Fill',
                        value:
                            '${_formatLevel(_record.postFillLevel!)} (${_record.postFillLevel!.method.label})',
                      ),
                  ],
                ),
              ),
            ],

            // Fuel Issue Voucher Card (GET /issues/:issueId/voucher)
            if (_record.issueId.isNotEmpty) ...[
              const SizedBox(height: 14),
              const _SectionTitle(title: 'Fuel Issue Voucher'),
              const SizedBox(height: 6),
              _SectionCard(
                isDark: isDark,
                child: _loadingIssue && _voucher == null
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    : _voucher != null
                        ? Column(
                            children: [
                              _DetailRow(
                                label: 'Voucher No.',
                                value: _voucher!.voucherNumber.isNotEmpty
                                    ? _voucher!.voucherNumber
                                    : voucherNo,
                              ),
                              if (_voucher!.status?.isNotEmpty ?? false)
                                _DetailRow(
                                  label: 'Status',
                                  value: _formatWords(_voucher!.status),
                                ),
                              _DetailRow(
                                label: 'Quantity',
                                value: '${_voucher!.quantityLitres} L',
                              ),
                              if (_voucher!.dispensedAt?.isNotEmpty ?? false)
                                _DetailRow(
                                  label: 'Dispensed At',
                                  value: AppDateFormatter.formatDateTimeFromIso(
                                    _voucher!.dispensedAt,
                                  ),
                                ),
                              if ((_voucher!.storageName ??
                                          _voucher!.storageCode) !=
                                      null)
                                _DetailRow(
                                  label: 'Storage Tank',
                                  value: [
                                    _voucher!.storageCode,
                                    _voucher!.storageName,
                                  ]
                                      .where((e) => (e ?? '').isNotEmpty)
                                      .join(' • '),
                                ),
                              if ((_voucher!.machineCode ??
                                          _voucher!.machineName) !=
                                      null)
                                _DetailRow(
                                  label: 'Machine',
                                  value: [
                                    _voucher!.machineCode,
                                    _voucher!.machineName,
                                  ]
                                      .where((e) => (e ?? '').isNotEmpty)
                                      .join(' • '),
                                ),
                              if (_voucher!.recipientName?.isNotEmpty ?? false)
                                _DetailRow(
                                  label: 'Recipient',
                                  value: _voucher!.recipientName!,
                                ),
                              if (_voucher!.operatorName?.isNotEmpty ?? false)
                                _DetailRow(
                                  label: 'Operator',
                                  value: _voucher!.operatorName!,
                                ),
                              if (_voucher!.slipVoucherNumber?.isNotEmpty ??
                                  false)
                                _DetailRow(
                                  label: 'Slip No.',
                                  value: _voucher!.slipVoucherNumber!,
                                ),
                              if (_voucher!.pumpReference?.isNotEmpty ?? false)
                                _DetailRow(
                                  label: 'Pump Ref',
                                  value: _voucher!.pumpReference!,
                                ),
                              if (_voucher!.totalizerOpeningLitres != null ||
                                  _voucher!.totalizerClosingLitres != null)
                                _DetailRow(
                                  label: 'Totalizer',
                                  value:
                                      '${_voucher!.totalizerOpeningLitres ?? '-'} → ${_voucher!.totalizerClosingLitres ?? '-'} L',
                                ),
                              if (_voucher!.acknowledgement?.isNotEmpty ??
                                  false)
                                _DetailRow(
                                  label: 'Acknowledgement',
                                  value: _formatWords(
                                    _voucher!.acknowledgement,
                                  ),
                                ),
                              if (_voucher!.acknowledgedQuantityLitres != null)
                                _DetailRow(
                                  label: 'Ack Quantity',
                                  value:
                                      '${_voucher!.acknowledgedQuantityLitres} L',
                                ),
                              if (_voucher!.acknowledgedAt?.isNotEmpty ?? false)
                                _DetailRow(
                                  label: 'Acknowledged At',
                                  value: AppDateFormatter.formatDateTimeFromIso(
                                    _voucher!.acknowledgedAt,
                                  ),
                                ),
                              if (_voucher!.ackNote?.isNotEmpty ?? false)
                                _DetailRow(
                                  label: 'Ack Note',
                                  value: _voucher!.ackNote!,
                                ),
                              if (_voucher!.directIssueReason?.isNotEmpty ??
                                  false)
                                _DetailRow(
                                  label: 'Reason',
                                  value: _voucher!.directIssueReason!,
                                ),
                            ],
                          )
                        : Row(
                            children: [
                              const Icon(
                                Icons.receipt_long_outlined,
                                size: 18,
                                color: AppPalette.danger,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _voucherError ??
                                      'Unable to load voucher details.',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppPalette.danger,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _fetchIssueDetail,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
              ),
            ],

            // General info
            const SizedBox(height: 14),
            const _SectionTitle(title: 'Fill Details'),
            const SizedBox(height: 6),
            _SectionCard(
              isDark: isDark,
              child: Column(
                children: [
                  if (voucherNo.isNotEmpty)
                    _DetailRow(label: 'Issue / Voucher', value: voucherNo),
                  if (machineLabel.isNotEmpty)
                    _DetailRow(label: 'Machine', value: machineLabel),
                  if (_record.storageName?.isNotEmpty ?? false)
                    _DetailRow(label: 'Storage Tank', value: _record.storageName!),
                  if (_record.recipientName?.isNotEmpty ?? false)
                    _DetailRow(label: 'Recipient', value: _record.recipientName!),
                  if (_record.slipVoucherNumber?.isNotEmpty ?? false)
                    _DetailRow(
                      label: 'Slip No.',
                      value: _record.slipVoucherNumber!,
                    ),
                  if (_record.pumpReference?.isNotEmpty ?? false)
                    _DetailRow(
                      label: 'Pump Ref',
                      value: _record.pumpReference!,
                    ),
                  if (_record.workLocationText?.isNotEmpty ?? false)
                    _DetailRow(
                      label: 'Work Location',
                      value: _record.workLocationText!,
                    ),
                  if (hasGps)
                    _DetailRow(
                      label: 'GPS Coordinates',
                      value:
                          '${_record.geoLatitude!.toStringAsFixed(6)}, ${_record.geoLongitude!.toStringAsFixed(6)}',
                    ),
                  if (directReason?.isNotEmpty ?? false)
                    _DetailRow(label: 'Reason', value: directReason!),
                  if (_record.remarks?.isNotEmpty ?? false)
                    _DetailRow(label: 'Remarks', value: _record.remarks!),
                  if (_record.serverRecordedAt?.isNotEmpty ?? false)
                    _DetailRow(
                      label: 'Recorded At',
                      value: AppDateFormatter.formatDateTimeFromIso(
                        _record.serverRecordedAt,
                      ),
                    ),
                  if (evidenceCount > 0)
                    _DetailRow(
                      label: 'Evidence Photos',
                      value:
                          '$evidenceCount ${evidenceCount == 1 ? 'attachment' : 'attachments'}',
                    ),
                ],
              ),
            ),
            if (labeledPhotos.isNotEmpty) ...[
              const SizedBox(height: 14),
              _SectionTitle(
                title: 'Evidence Photos (${labeledPhotos.length})',
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: labeledPhotos.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (ctx, i) {
                  final entry = labeledPhotos[i];
                  return _EvidencePhotoCard(
                    isDark: isDark,
                    label: entry.label,
                    doc: entry.doc,
                    onTap: () => _previewPhoto(ctx, entry.label, entry.doc),
                  );
                },
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
          ),
        ],
      ),
    );
  }

  void _previewPhoto(
    BuildContext context,
    String label,
    FuelDocumentRef doc,
  ) {
    AppBottomSheet.showContent<void>(
      context,
      title: label,
      subtitle: doc.originalFileName,
      icon: Icons.image_outlined,
      builder: (_) => ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: InteractiveViewer(
          child: AppCachedImage(imageUrl: 
            doc.url!,
            fit: BoxFit.contain,
            height: 360,
            width: double.infinity,
            loadingBuilder: (ctx, child, progress) {
              if (progress == null) return child;
              return const SizedBox(
                height: 260,
                child: Center(child: CircularProgressIndicator()),
              );
            },
            errorBuilder: (_, __, ___) => const SizedBox(
              height: 200,
              child: Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  size: 40,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EvidencePhotoCard extends StatelessWidget {
  final bool isDark;
  final String label;
  final FuelDocumentRef doc;
  final VoidCallback onTap;

  const _EvidencePhotoCard({
    required this.isDark,
    required this.label,
    required this.doc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(13),
                ),
                child: AppCachedImage(imageUrl: 
                  doc.url!,
                  fit: BoxFit.cover,
                  loadingBuilder: (ctx, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 28,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final bool isDark;
  final Widget child;

  const _SectionCard({required this.isDark, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: child,
    );
  }
}

class _MetricCard extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String label;
  final String value;

  const _MetricCard({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppPalette.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppPalette.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, color: muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
