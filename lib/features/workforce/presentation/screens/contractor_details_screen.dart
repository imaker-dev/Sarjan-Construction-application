import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/create_contractor_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';

class ContractorDetailsScreen extends StatefulWidget {
  final LabourContractor contractor;

  const ContractorDetailsScreen({
    super.key,
    required this.contractor,
  });

  @override
  State<ContractorDetailsScreen> createState() =>
      _ContractorDetailsScreenState();
}

class _ContractorDetailsScreenState extends State<ContractorDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context
        .read<WorkforceBloc>()
        .add(LoadContractorDetailApiEvent(widget.contractor.id));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final access = context.select((AuthBloc b) => b.state.access);
    final canManage = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourContractorManage);
    final canUploadDoc = canManage ||
        access.hasOperation(OperationKeys.labourContractorLink) ||
        access.hasOperation(OperationKeys.labourRecordCreate);

    return BlocConsumer<WorkforceBloc, WorkforceState>(
      listenWhen: (prev, curr) =>
          (curr.successMessage != null &&
              curr.successMessage != prev.successMessage) ||
          (curr.errorMessage != null && curr.errorMessage != prev.errorMessage),
      listener: (context, state) {
        final msg = state.errorMessage ?? state.successMessage;
        if (msg == null || msg.isEmpty) return;
        final isError = state.errorMessage != null;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: isError ? AppPalette.danger : AppPalette.success,
          ),
        );
        context
            .read<WorkforceBloc>()
            .add(const ClearWorkforceMessagesEvent());
      },
      builder: (context, state) {
        final detail = (state.selectedContractorDetail?.id == widget.contractor.id)
            ? state.selectedContractorDetail!
            : widget.contractor;
        final isLoading = state.isLoadingContractorDetail ||
            state.isLoadingContractorDocuments ||
            state.isUploadingContractorDocument;
        final pending =
            detail.onboardingPendingCount ?? detail.onboardingMissing.length;

        return Scaffold(
          appBar: AppBar(
            title: Text(detail.name),
            centerTitle: true,
            actions: [
              if (canManage)
                IconButton(
                  tooltip: 'Edit Contractor',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CreateContractorScreen(contractor: detail),
                      ),
                    );
                    if (mounted) {
                      this.context.read<WorkforceBloc>().add(
                            LoadContractorDetailApiEvent(detail.id),
                          );
                    }
                  },
                ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                if (isLoading) const LinearProgressIndicator(minHeight: 3),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context
                          .read<WorkforceBloc>()
                          .add(LoadContractorDetailApiEvent(detail.id));
                    },
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _buildHeaderCard(theme, detail, pending),
                        const SizedBox(height: 14),
                        if (detail.onboardingMissing.isNotEmpty ||
                            pending > 0) ...[
                          _buildPendingBox(theme, detail, pending),
                          const SizedBox(height: 14),
                        ],
                        _buildDocumentsSection(
                          theme: theme,
                          state: state,
                          contractorId: detail.id,
                          canUploadDoc: canUploadDoc,
                        ),
                        const SizedBox(height: 14),
                        _sectionCard(
                          theme: theme,
                          icon: Icons.contact_phone_outlined,
                          title: 'Contact & Address',
                          rows: [
                            _row('Contact Person', detail.contactName),
                            _row('Phone', detail.contactPhone),
                            _row('Email', detail.contactEmail),
                            _row('Address', detail.address),
                            _row(
                              'City / State',
                              [detail.city, detail.state]
                                  .where((e) => e != null && e.isNotEmpty)
                                  .join(', '),
                            ),
                            _row('Pincode', detail.pincode),
                          ],
                        ),
                        _sectionCard(
                          theme: theme,
                          icon: Icons.verified_user_outlined,
                          title: 'Compliance & Licences',
                          rows: [
                            _row('GST Number', detail.gstNumber),
                            _row('PAN Number', detail.panNumber),
                            _row('Labour Licence', detail.labourLicenceNo),
                            _row(
                              'Licence Valid Until',
                              detail.labourLicenceValidUntil?.split('T').first,
                            ),
                            _row('PF Code', detail.pfCode),
                            _row('ESIC Code', detail.esicCode),
                            _row('WC Policy No', detail.wcPolicyNo),
                            _row(
                              'WC Valid Until',
                              detail.wcPolicyValidUntil?.split('T').first,
                            ),
                          ],
                        ),
                        _sectionCard(
                          theme: theme,
                          icon: Icons.account_balance_outlined,
                          title: 'Bank & Contract Terms',
                          rows: [
                            _row('Work Order Ref', detail.workOrderRef),
                            _row(
                              'Trades',
                              detail.tradeCategories.isEmpty
                                  ? null
                                  : detail.tradeCategories.join(', '),
                            ),
                            _row(
                              'Contract Period',
                              [
                                detail.contractStartDate?.split('T').first,
                                detail.contractEndDate?.split('T').first,
                              ]
                                  .where((e) => e != null && e.isNotEmpty)
                                  .join(' to '),
                            ),
                            _row('Contract Value', detail.contractValue),
                            _row(
                              'Approved Headcount',
                              detail.approvedHeadcount?.toString(),
                            ),
                            _row('Bank Name', detail.bankName),
                            _row('Account Name', detail.bankAccountName),
                            _row('Account No', detail.bankAccountNo),
                            _row('IFSC Code', detail.bankIfscCode),
                            _row(
                              'Payment Terms',
                              detail.paymentTermsDays == null
                                  ? null
                                  : '${detail.paymentTermsDays} days',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderCard(
    ThemeData theme,
    LabourContractor detail,
    int pending,
  ) {
    final isActive = detail.status.toUpperCase() == 'ACTIVE';
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor:
                  theme.colorScheme.primary.withValues(alpha: 0.12),
              child: Icon(
                Icons.business_rounded,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detail.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${detail.code} • ${detail.type}',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: (isActive ? AppPalette.success : AppPalette.danger)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                detail.status.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: isActive ? AppPalette.success : AppPalette.danger,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingBox(
    ThemeData theme,
    LabourContractor detail,
    int pending,
  ) {
    return Card(
      elevation: 0,
      color: AppPalette.warning.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: AppPalette.warning.withValues(alpha: 0.35),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.pending_actions_rounded,
                  size: 18,
                  color: AppPalette.warning,
                ),
                const SizedBox(width: 8),
                Text(
                  'Pending Onboarding ($pending)',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppPalette.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (detail.onboardingMissing.isEmpty)
              Text(
                '$pending onboarding item(s) still pending.',
                style: const TextStyle(fontSize: 12.5),
              )
            else
              ...detail.onboardingMissing.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.radio_button_unchecked,
                        size: 14,
                        color: AppPalette.warning,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          m.label,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      if (m.category.isNotEmpty)
                        Text(
                          m.category,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentsSection({
    required ThemeData theme,
    required WorkforceState state,
    required String contractorId,
    required bool canUploadDoc,
  }) {
    final docs = state.contractorDocuments;
    final history = state.contractorDocumentHistory;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.folder_copy_outlined,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Documents (${docs.length})',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (canUploadDoc)
                  FilledButton.tonalIcon(
                    onPressed: state.isUploadingContractorDocument
                        ? null
                        : () => _showUploadDocumentSheet(contractorId),
                    icon: const Icon(Icons.upload_file_rounded, size: 16),
                    label: const Text('Upload'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (state.isLoadingContractorDocuments && docs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (docs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No contractor documents uploaded yet.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              )
            else
              ...docs.map((doc) {
                final subtitleParts = <String>[
                  ContractorDocument.formatType(doc.documentType),
                  if (doc.documentNumber != null &&
                      doc.documentNumber!.isNotEmpty)
                    doc.documentNumber!,
                  if (doc.expiryDate != null && doc.expiryDate!.isNotEmpty)
                    'Exp: ${doc.expiryDate!.split('T').first}',
                ];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.12),
                    child: Icon(
                      doc.isPdf
                          ? Icons.picture_as_pdf_rounded
                          : Icons.description_outlined,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  title: Text(
                    (doc.title != null && doc.title!.trim().isNotEmpty)
                        ? doc.title!
                        : ContractorDocument.formatType(doc.documentType),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    subtitleParts.join(' • '),
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'View',
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        onPressed: () =>
                            _openDocumentPreview(contractorId, doc),
                      ),
                      if (canUploadDoc)
                        IconButton(
                          tooltip: 'Update',
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: state.isUploadingContractorDocument
                              ? null
                              : () => _showUploadDocumentSheet(
                                    contractorId,
                                    existing: doc,
                                  ),
                        ),
                    ],
                  ),
                  onTap: () => _openDocumentPreview(contractorId, doc),
                );
              }),
            if (history.isNotEmpty) ...[
              const Divider(height: 16),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  'Document History (${history.length})',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                  ),
                ),
                children: history.map((h) {
                  final date = h.createdAt?.split('T').first ?? '';
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history_rounded, size: 18),
                    title: Text(
                      (h.title != null && h.title!.trim().isNotEmpty)
                          ? h.title!
                          : ContractorDocument.formatType(h.documentType),
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    subtitle: Text(
                      '${ContractorDocument.formatType(h.documentType)}${date.isNotEmpty ? ' • $date' : ''}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: IconButton(
                      tooltip: 'View',
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      onPressed: () => _openDocumentPreview(contractorId, h),
                    ),
                    onTap: () => _openDocumentPreview(contractorId, h),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required List<Widget> rows,
  }) {
    final visibleRows = rows.where((r) => r is! SizedBox).toList();
    if (visibleRows.isEmpty) return const SizedBox.shrink();
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.16),
        ),
      ),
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
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...visibleRows,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String? value) {
    if (value == null || value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showUploadDocumentSheet(
    String contractorId, {
    ContractorDocument? existing,
  }) async {
    String docType = existing?.documentType ?? 'LABOUR_LICENCE';
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final numberCtrl =
        TextEditingController(text: existing?.documentNumber ?? '');
    final expiryCtrl = TextEditingController(
      text: existing?.expiryDate?.split('T').first ?? '',
    );
    String? pickedPath;
    String? pickedName;
    String? fileError;
    bool submitted = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> handlePickImage(ImageSource source) async {
            final picked = await ImagePicker().pickImage(
              source: source,
              imageQuality: 85,
              maxWidth: 1600,
            );
            if (picked == null) return;
            final bytes = await File(picked.path).length();
            if (bytes > 10 * 1024 * 1024) {
              setSheetState(() => fileError = 'File must be <= 10 MB');
              return;
            }
            setSheetState(() {
              pickedPath = picked.path;
              pickedName = picked.name;
              fileError = null;
            });
          }

          Future<void> handlePickFile() async {
            final res = await FilePicker.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
            );
            final file = res?.files.singleOrNull;
            if (file?.path == null) return;
            final bytes = await File(file!.path!).length();
            if (bytes > 10 * 1024 * 1024) {
              setSheetState(() => fileError = 'File must be <= 10 MB');
              return;
            }
            setSheetState(() {
              pickedPath = file.path;
              pickedName = file.name;
              fileError = null;
            });
          }

          Future<void> pickExpiry() async {
            final now = DateTime.now();
            final initial = DateTime.tryParse(expiryCtrl.text.trim()) ?? now;
            final picked = await showDatePicker(
              context: ctx,
              initialDate: initial,
              firstDate: DateTime(2000),
              lastDate: DateTime(2050),
            );
            if (picked != null) {
              final y = picked.year.toString().padLeft(4, '0');
              final m = picked.month.toString().padLeft(2, '0');
              final d = picked.day.toString().padLeft(2, '0');
              setSheetState(() => expiryCtrl.text = '$y-$m-$d');
            }
          }

          return BlocConsumer<WorkforceBloc, WorkforceState>(
            listenWhen: (prev, curr) =>
                submitted &&
                prev.isUploadingContractorDocument &&
                !curr.isUploadingContractorDocument,
            listener: (context, state) {
              submitted = false;
              if (state.errorMessage == null && sheetCtx.mounted) {
                Navigator.pop(sheetCtx);
              }
            },
            builder: (context, wfState) {
              final isUploading = wfState.isUploadingContractorDocument;
              return Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        existing == null
                            ? 'Upload Contractor Document'
                            : 'Update Contractor Document',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: docType,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Document Type',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: ContractorDocument.documentTypes
                            .map(
                              (t) => DropdownMenuItem<String>(
                                value: t,
                                child: Text(ContractorDocument.formatType(t)),
                              ),
                            )
                            .toList(),
                        onChanged: isUploading
                            ? null
                            : (v) {
                                if (v != null) setSheetState(() => docType = v);
                              },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Title (Optional)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: numberCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Document Number (Optional)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: expiryCtrl,
                        readOnly: true,
                        onTap: pickExpiry,
                        decoration: const InputDecoration(
                          labelText: 'Expiry Date (Optional)',
                          hintText: 'YYYY-MM-DD',
                          suffixIcon:
                              Icon(Icons.calendar_today_outlined, size: 18),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: isUploading
                                ? null
                                : () => handlePickImage(ImageSource.camera),
                            icon:
                                const Icon(Icons.camera_alt_outlined, size: 16),
                            label: const Text('Camera'),
                          ),
                          OutlinedButton.icon(
                            onPressed: isUploading
                                ? null
                                : () => handlePickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined,
                                size: 16),
                            label: const Text('Gallery'),
                          ),
                          OutlinedButton.icon(
                            onPressed: isUploading ? null : handlePickFile,
                            icon: const Icon(Icons.picture_as_pdf_outlined,
                                size: 16),
                            label: const Text('PDF / File'),
                          ),
                        ],
                      ),
                      if (pickedName != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Selected: $pickedName',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.success,
                          ),
                        ),
                      ],
                      if (fileError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          fileError!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppPalette.danger,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 46,
                        child: FilledButton(
                          onPressed: (isUploading || pickedPath == null)
                              ? null
                              : () {
                                  submitted = true;
                                  context.read<WorkforceBloc>().add(
                                        UploadContractorDocumentApiEvent(
                                          contractorId: contractorId,
                                          filePath: pickedPath!,
                                          documentType: docType,
                                          title: titleCtrl.text.trim(),
                                          documentNumber:
                                              numberCtrl.text.trim(),
                                          expiryDate: expiryCtrl.text.trim(),
                                        ),
                                      );
                                },
                          child: isUploading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  existing == null
                                      ? 'Upload Document'
                                      : 'Update Document',
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openDocumentPreview(
    String contractorId,
    ContractorDocument doc,
  ) async {
    final repo = context.read<WorkforceBloc>().apiRepository;
    if (repo == null) return;
    final docId = doc.documentId ?? doc.id;
    final safeName = (doc.fileName != null && doc.fileName!.isNotEmpty)
        ? doc.fileName!
        : '${doc.documentType}_${docId.substring(0, docId.length.clamp(0, 8))}.${doc.isPdf ? 'pdf' : 'jpg'}';

    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: (doc.title != null && doc.title!.trim().isNotEmpty)
              ? doc.title!
              : ContractorDocument.formatType(doc.documentType),
          fileName: safeName,
          isPdf: doc.isPdf,
          isImage: doc.isImage,
          downloadUrl: doc.downloadUrl,
          fetchBytes: () =>
              repo.downloadContractorDocumentBytes(contractorId, docId),
        ),
      ),
    );
  }
}
