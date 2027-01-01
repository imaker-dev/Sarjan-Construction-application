import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_bloc.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_event.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_state.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/constants/safety_documents_strings.dart';

class LinkExistingDocumentSheet extends StatefulWidget {
  final RegisterScopeType scopeType;
  final String scopeId;

  const LinkExistingDocumentSheet({
    super.key,
    required this.scopeType,
    required this.scopeId,
  });

  @override
  State<LinkExistingDocumentSheet> createState() =>
      _LinkExistingDocumentSheetState();
}

class _LinkExistingDocumentSheetState extends State<LinkExistingDocumentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _docIdCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _docNumCtrl = TextEditingController();
  final _revisionCtrl = TextEditingController();

  OrgDocumentType _docType = OrgDocumentType.drawing;
  DrawingDiscipline? _discipline;
  OrgDocumentLinkStatus _linkStatus = OrgDocumentLinkStatus.issued;
  DateTime? _issueDate;
  bool _awaitingSubmit = false;

  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  @override
  void dispose() {
    _docIdCtrl.dispose();
    _titleCtrl.dispose();
    _docNumCtrl.dispose();
    _revisionCtrl.dispose();
    super.dispose();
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
    setState(() => _awaitingSubmit = true);
    context.read<SafetyDocumentsBloc>().add(
          LinkRegisterDocumentEvent(
            scopeType: widget.scopeType,
            scopeId: widget.scopeId,
            documentId: _docIdCtrl.text.trim(),
            documentType: _docType,
            title: _titleCtrl.text.trim(),
            documentNumber: _docNumCtrl.text.trim(),
            discipline: _discipline,
            revision: _revisionCtrl.text.trim(),
            issueDate: _issueDate != null
                ? DateFormat('yyyy-MM-dd').format(_issueDate!)
                : null,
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
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final isBusy = _awaitingSubmit || state.isSubmitting;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      SafetyDocumentsStrings.linkExistingDocument,
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _docIdCtrl,
                      enabled: !isBusy,
                      decoration: const InputDecoration(
                        labelText: SafetyDocumentsStrings.documentIdLabel,
                        hintText: SafetyDocumentsStrings.documentIdHint,
                      ),
                      validator: (v) {
                        final val = (v ?? '').trim();
                        if (!_uuidRegex.hasMatch(val)) {
                          return 'Valid document UUID required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<OrgDocumentType>(
                      initialValue: _docType,
                      decoration: const InputDecoration(
                        labelText: SafetyDocumentsStrings.documentType,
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
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _titleCtrl,
                      enabled: !isBusy,
                      maxLength: 200,
                      decoration: const InputDecoration(
                        labelText: SafetyDocumentsStrings.documentTitle,
                        counterText: '',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Title is required'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _docNumCtrl,
                            enabled: !isBusy,
                            maxLength: 80,
                            decoration: const InputDecoration(
                              labelText: SafetyDocumentsStrings.documentNumber,
                              counterText: '',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _revisionCtrl,
                            enabled: !isBusy,
                            maxLength: 20,
                            decoration: const InputDecoration(
                              labelText: SafetyDocumentsStrings.revision,
                              counterText: '',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<DrawingDiscipline?>(
                            initialValue: _discipline,
                            decoration: const InputDecoration(
                              labelText: SafetyDocumentsStrings.discipline,
                            ),
                            items: [
                              const DropdownMenuItem<DrawingDiscipline?>(
                                value: null,
                                child: Text('None',
                                    style: TextStyle(fontSize: 13)),
                              ),
                              ...DrawingDiscipline.values.map(
                                (d) => DropdownMenuItem<DrawingDiscipline?>(
                                  value: d,
                                  child: Text(d.label,
                                      style: const TextStyle(fontSize: 13)),
                                ),
                              ),
                            ],
                            onChanged: isBusy
                                ? null
                                : (v) => setState(() => _discipline = v),
                          ),
                        ),
                        const SizedBox(width: 10),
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
                                    if (v != null) {
                                      setState(() => _linkStatus = v);
                                    }
                                  },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: isBusy ? null : _pickIssueDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: SafetyDocumentsStrings.issueDate,
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(
                          _issueDate != null
                              ? DateFormat('yyyy-MM-dd').format(_issueDate!)
                              : SafetyDocumentsStrings.selectIssueDate,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      text: SafetyDocumentsStrings.linkToRegister,
                      icon: Icons.link_rounded,
                      isLoading: isBusy,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
