import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_bloc.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_event.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_state.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/constants/safety_documents_strings.dart';

class DocumentUploadScreen extends StatefulWidget {
  final RegisterScopeType scopeType;
  final String scopeId;
  final SafetyDocument? editingDocument;
  final DateTime? initialIssueDate;

  const DocumentUploadScreen({
    super.key,
    required this.scopeType,
    required this.scopeId,
    this.editingDocument,
    this.initialIssueDate,
  });

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  final _formKey = GlobalKey<FormState>();

  late OrgDocumentType _docType;
  DrawingDiscipline? _discipline;
  late OrgDocumentLinkStatus _linkStatus;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _docNumCtrl;
  late final TextEditingController _revisionCtrl;
  DateTime? _issueDate;

  String? _pickedFilePath;
  String? _pickedFileName;
  bool _awaitingSubmit = false;

  bool get _isEditing => widget.editingDocument != null;

  @override
  void initState() {
    super.initState();
    final d = widget.editingDocument;
    _docType = d?.documentType ?? OrgDocumentType.drawing;
    _discipline = d?.discipline;
    _linkStatus = d?.linkStatus ?? OrgDocumentLinkStatus.issued;
    _titleCtrl = TextEditingController(text: d?.title ?? '');
    _docNumCtrl = TextEditingController(text: d?.documentNumber ?? '');
    _revisionCtrl = TextEditingController(text: d?.revision ?? '');
    _issueDate = d?.issueDate ?? widget.initialIssueDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _docNumCtrl.dispose();
    _revisionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final choice = await AppBottomSheet.showOptions<String>(
      context,
      title: 'Attach Document',
      subtitle: 'Choose a source to upload PDF or image',
      icon: Icons.upload_file_rounded,
      options: const [
        AppBottomSheetOption(
          value: 'file',
          label: SafetyDocumentsStrings.browsePdfOrImage,
          icon: Icons.picture_as_pdf_outlined,
        ),
        AppBottomSheetOption(
          value: 'camera',
          label: SafetyDocumentsStrings.takePhoto,
          icon: Icons.camera_alt_outlined,
        ),
        AppBottomSheetOption(
          value: 'gallery',
          label: SafetyDocumentsStrings.chooseFromGallery,
          icon: Icons.photo_library_outlined,
        ),
      ],
    );
    if (choice == null || !mounted) return;

    String? selectedPath;
    String? selectedName;

    if (choice == 'file') {
      final res = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      final file = res?.files.singleOrNull;
      selectedPath = file?.path;
      selectedName = file?.name;
    } else {
      final picked = await ImagePicker().pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
      );
      selectedPath = picked?.path;
      selectedName = picked?.name;
    }

    if (selectedPath == null || !mounted) return;
    final bytes = await File(selectedPath).length();
    if (!mounted) return;
    if (bytes > 10 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(SafetyDocumentsStrings.fileTooLarge),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    setState(() {
      _pickedFilePath = selectedPath;
      _pickedFileName = selectedName ?? selectedPath!.split('/').last;
    });
  }

  Future<void> _pickIssueDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = (_issueDate != null && !_issueDate!.isAfter(today))
        ? _issueDate!
        : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null && mounted) {
      setState(() => _issueDate = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final issueDateStr = _issueDate != null
        ? DateFormat('yyyy-MM-dd').format(_issueDate!)
        : null;

    if (_isEditing) {
      final doc = widget.editingDocument!;
      final title = _titleCtrl.text.trim();
      final docNum = _docNumCtrl.text.trim();
      final rev = _revisionCtrl.text.trim();
      final payload = <String, dynamic>{
        'expectedVersion': doc.version,
        if (title.isNotEmpty) 'title': title,
        'documentNumber': docNum.isNotEmpty ? docNum : null,
        'discipline': _discipline?.apiValue,
        'revision': rev.isNotEmpty ? rev : null,
        'issueDate': issueDateStr,
        'linkStatus': _linkStatus.apiValue,
      };
      setState(() => _awaitingSubmit = true);
      context.read<SafetyDocumentsBloc>().add(
            UpdateRegisterDocumentEvent(
              scopeType: widget.scopeType,
              scopeId: widget.scopeId,
              linkId: doc.id,
              payload: payload,
            ),
          );
      return;
    }

    if (_pickedFilePath == null || _pickedFilePath!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(SafetyDocumentsStrings.pleaseSelectFile),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    setState(() => _awaitingSubmit = true);
    context.read<SafetyDocumentsBloc>().add(
          UploadRegisterDocumentEvent(
            scopeType: widget.scopeType,
            scopeId: widget.scopeId,
            filePath: _pickedFilePath!,
            title: _titleCtrl.text.trim(),
            documentType: _docType,
            documentNumber: _docNumCtrl.text.trim(),
            discipline: _discipline,
            revision: _revisionCtrl.text.trim(),
            issueDate: issueDateStr,
            linkStatus: _linkStatus,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<SafetyDocumentsBloc, SafetyDocumentsState>(
      listener: (context, state) {
        if (!_awaitingSubmit) return;
        if (state.errorMessage != null) {
          setState(() => _awaitingSubmit = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppPalette.danger,
            ),
          );
          context
              .read<SafetyDocumentsBloc>()
              .add(const ClearSafetyDocumentMessagesEvent());
        } else if (!state.isSubmitting && state.successMessage != null) {
          final msg = state.successMessage!;
          setState(() => _awaitingSubmit = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              backgroundColor: AppPalette.success,
            ),
          );
          context
              .read<SafetyDocumentsBloc>()
              .add(const ClearSafetyDocumentMessagesEvent());
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final isBusy = _awaitingSubmit || state.isSubmitting;
        return Scaffold(
          appBar: AppCommonAppBar(
            title: _isEditing
                ? SafetyDocumentsStrings.editMetadata
                : SafetyDocumentsStrings.uploadDocument,
          ),
          body: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: context.pAll(4),
              children: [
                if (!_isEditing) ...[
                  DropdownButtonFormField<OrgDocumentType>(
                    initialValue: _docType,
                    decoration: const InputDecoration(
                      labelText: SafetyDocumentsStrings.documentType,
                      prefixIcon: Icon(Icons.category_rounded),
                    ),
                    items: OrgDocumentType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.label,
                                style: const TextStyle(fontSize: 13)),
                          ),
                        )
                        .toList(),
                    onChanged: isBusy
                        ? null
                        : (v) {
                            if (v != null) setState(() => _docType = v);
                          },
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _titleCtrl,
                  enabled: !isBusy,
                  maxLength: 200,
                  decoration: const InputDecoration(
                    labelText: '${SafetyDocumentsStrings.documentTitle} *',
                    hintText: SafetyDocumentsStrings.documentTitleHint,
                    counterText: '',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Document title is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _docNumCtrl,
                  enabled: !isBusy,
                  maxLength: 80,
                  decoration: const InputDecoration(
                    labelText: SafetyDocumentsStrings.documentNumber,
                    hintText: SafetyDocumentsStrings.documentNumberHint,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<DrawingDiscipline?>(
                  initialValue: _discipline,
                  decoration: const InputDecoration(
                    labelText: SafetyDocumentsStrings.discipline,
                    prefixIcon: Icon(Icons.engineering_outlined),
                  ),
                  items: [
                    const DropdownMenuItem<DrawingDiscipline?>(
                      value: null,
                      child: Text('None', style: TextStyle(fontSize: 13)),
                    ),
                    ...DrawingDiscipline.values.map(
                      (d) => DropdownMenuItem<DrawingDiscipline?>(
                        value: d,
                        child:
                            Text(d.label, style: const TextStyle(fontSize: 13)),
                      ),
                    ),
                  ],
                  onChanged:
                      isBusy ? null : (v) => setState(() => _discipline = v),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _revisionCtrl,
                        enabled: !isBusy,
                        maxLength: 20,
                        decoration: const InputDecoration(
                          labelText: SafetyDocumentsStrings.revision,
                          hintText: SafetyDocumentsStrings.revisionHint,
                          counterText: '',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<OrgDocumentLinkStatus>(
                        initialValue: _linkStatus,
                        decoration: const InputDecoration(
                          labelText: SafetyDocumentsStrings.linkStatus,
                        ),
                        items: OrgDocumentLinkStatus.values
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.label,
                                    style: const TextStyle(fontSize: 13)),
                              ),
                            )
                            .toList(),
                        onChanged: isBusy
                            ? null
                            : (v) {
                                if (v != null) setState(() => _linkStatus = v);
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: isBusy ? null : _pickIssueDate,
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: SafetyDocumentsStrings.issueDate,
                      prefixIcon: const Icon(Icons.calendar_today_outlined),
                      suffixIcon: _issueDate != null
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: isBusy
                                  ? null
                                  : () => setState(() => _issueDate = null),
                            )
                          : null,
                    ),
                    child: Text(
                      _issueDate != null
                          ? DateFormat('yyyy-MM-dd').format(_issueDate!)
                          : SafetyDocumentsStrings.selectIssueDate,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: _issueDate != null
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                if (!_isEditing) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _pickedFilePath == null
                            ? theme.colorScheme.outline.withValues(alpha: 0.3)
                            : AppPalette.success.withValues(alpha: 0.5),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _pickedFilePath == null
                              ? Icons.cloud_upload_outlined
                              : Icons.check_circle_outline_rounded,
                          size: 38,
                          color: _pickedFilePath == null
                              ? Colors.blueGrey
                              : AppPalette.success,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _pickedFileName ??
                              SafetyDocumentsStrings.noFileSelected,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          SafetyDocumentsStrings.pdfJpgPngAcceptedMax10mb,
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: isBusy ? null : _pickFile,
                          icon: const Icon(Icons.attach_file_rounded, size: 16),
                          label: Text(
                            _pickedFilePath == null
                                ? SafetyDocumentsStrings.chooseFile
                                : SafetyDocumentsStrings.changeFile,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                AppButton(
                  text: _isEditing
                      ? SafetyDocumentsStrings.saveMetadata
                      : SafetyDocumentsStrings.submitUpload,
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: isBusy,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
