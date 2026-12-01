import 'package:sarjan_construction/features/safety/submodules/safety_documents/presentation/constants/safety_documents_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_documents/domain/models/safety_document_models.dart';

class DocumentUploadScreen extends StatefulWidget {
  const DocumentUploadScreen({super.key});

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  final _formKey = GlobalKey<FormState>();

  String _docType = 'Equipment Calibration Certificate';
  final _titleCtrl = TextEditingController();
  final _entityCtrl = TextEditingController();
  final _docNumCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final String _selectedFileName = 'Scanned_Certificate.pdf';

  final List<String> _types = [
    'Equipment Calibration Certificate',
    'Medical Fitness Certificate',
    'Contractor Insurance & ESI Policy',
    'Third-Party Lifting Load Test',
    'Safety Induction Certificate',
    'Site Risk Assessment (HIRA)',
    'Fire Safety NOC',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _entityCtrl.dispose();
    _docNumCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SafetyDocumentsStrings.uploadSafetyDocument),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: context.pAll(4),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _docType,
              decoration: const InputDecoration(labelText: SafetyDocumentsStrings.documentType, prefixIcon: Icon(Icons.category_rounded)),
              items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13)))).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _docType = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: SafetyDocumentsStrings.documentTitle, hintText: SafetyDocumentsStrings.eGScaffoldingLoadTestReport),
              validator: (v) => v == null || v.trim().isEmpty ? 'Title required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _entityCtrl,
              decoration: const InputDecoration(labelText: SafetyDocumentsStrings.relatedAssetLabourContractor, hintText: SafetyDocumentsStrings.eGLabourLab102OrTc01),
              validator: (v) => v == null || v.trim().isEmpty ? 'Related entity required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _docNumCtrl,
              decoration: const InputDecoration(labelText: SafetyDocumentsStrings.documentReferenceNumber, hintText: SafetyDocumentsStrings.eGCal2026004),
              validator: (v) => v == null || v.trim().isEmpty ? 'Doc number required' : null,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Icon(Icons.cloud_upload_outlined, size: 40, color: Colors.blueGrey),
                  const SizedBox(height: 8),
                  Text('Attached File: $_selectedFileName', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 4),
                  const Text(SafetyDocumentsStrings.pdfJpgPngAcceptedMax15mb, style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text(SafetyDocumentsStrings.filePickerOpenedDocumentSelected)),
                      );
                    },
                    icon: const Icon(Icons.attach_file_rounded, size: 16),
                    label: const Text(SafetyDocumentsStrings.chooseAnotherFile),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _remarksCtrl,
              decoration: const InputDecoration(labelText: SafetyDocumentsStrings.remarksNotesOptional),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: SafetyDocumentsStrings.submitDocumentForVerification,
              icon: Icons.check_circle_outline_rounded,
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  final newDoc = SafetyDocument(
                    id: 'DOC-00${DateTime.now().millisecondsSinceEpoch % 1000}',
                    documentType: _docType,
                    title: _titleCtrl.text.trim(),
                    relatedEntity: _entityCtrl.text.trim(),
                    site: 'Sarjan Heights Phase 2',
                    documentNumber: _docNumCtrl.text.trim(),
                    issueDate: DateTime.now(),
                    expiryDate: DateTime.now().add(const Duration(days: 365)),
                    verificationStatus: DocumentVerificationStatus.pendingVerification,
                    verifiedBy: 'Pending Review',
                    version: 'v1.0',
                    remarks: _remarksCtrl.text.trim(),
                    fileUrl: _selectedFileName,
                  );
                  Navigator.of(context).pop(newDoc);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
