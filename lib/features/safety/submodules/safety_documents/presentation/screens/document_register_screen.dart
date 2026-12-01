import 'package:sarjan_construction/features/safety/submodules/safety_documents/presentation/constants/safety_documents_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_documents/presentation/screens/document_upload_screen.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_documents/presentation/screens/document_verification_screen.dart';

class DocumentRegisterScreen extends StatefulWidget {
  const DocumentRegisterScreen({super.key});

  @override
  State<DocumentRegisterScreen> createState() => _DocumentRegisterScreenState();
}

class _DocumentRegisterScreenState extends State<DocumentRegisterScreen> {
  final List<SafetyDocument> _documents = [
    SafetyDocument(
      id: 'DOC-001',
      documentType: 'Equipment Calibration Certificate',
      title: SafetyDocumentsStrings.towerCrane1ThirdPartyStabilityCertificate,
      relatedEntity: 'Asset #TC-01 (Apex Crane Services)',
      site: 'Sarjan Heights Phase 2',
      documentNumber: 'CAL-2025-9982',
      issueDate: DateTime.now().subtract(const Duration(days: 90)),
      expiryDate: DateTime.now().add(const Duration(days: 275)),
      verificationStatus: DocumentVerificationStatus.verified,
      verifiedBy: 'Vikas Sharma (Safety Officer)',
      version: 'v2.0',
      fileUrl: 'cert_tc01_2026.pdf',
    ),
    SafetyDocument(
      id: 'DOC-002',
      documentType: 'Medical Fitness Certificate',
      title: SafetyDocumentsStrings.workingAtHeightFitnessCertRameshPatel,
      relatedEntity: 'Labour #LAB-0982 (Mason)',
      site: 'Sarjan Heights Phase 2',
      documentNumber: 'MED-8812',
      issueDate: DateTime.now().subtract(const Duration(days: 15)),
      expiryDate: DateTime.now().add(const Duration(days: 350)),
      verificationStatus: DocumentVerificationStatus.pendingVerification,
      verifiedBy: 'Pending Review',
      version: 'v1.0',
      fileUrl: 'med_lab0982.pdf',
    ),
    SafetyDocument(
      id: 'DOC-003',
      documentType: 'Contractor Insurance & ESI Policy',
      title: SafetyDocumentsStrings.workmenCompensationPolicySteelcore,
      relatedEntity: 'Contractor: SteelCore Contractors',
      site: 'Commercial Block A',
      documentNumber: 'WC-POL-7718',
      issueDate: DateTime.now().subtract(const Duration(days: 360)),
      expiryDate: DateTime.now().subtract(const Duration(days: 2)),
      verificationStatus: DocumentVerificationStatus.expired,
      verifiedBy: 'Anil Desai',
      version: 'v1.1',
      fileUrl: 'wc_steelcore_exp.pdf',
    ),
  ];

  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final filtered = _documents.where((d) {
      if (_filter == 'All') return true;
      if (_filter == 'Verified') return d.verificationStatus == DocumentVerificationStatus.verified;
      if (_filter == 'Pending') return d.verificationStatus == DocumentVerificationStatus.pendingVerification;
      if (_filter == 'Expired') return d.verificationStatus == DocumentVerificationStatus.expired;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.safetyDocumentsTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<dynamic>(builder: (_) => const DocumentUploadScreen()),
          ).then((newDoc) {
            if (newDoc is SafetyDocument) {
              setState(() => _documents.insert(0, newDoc));
            }
          });
        },
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text(AppStrings.uploadDocument),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.folder_shared_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    SafetyDocumentsStrings.safety038SafetyPoliciesCertificatesRiskA,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Verified', 'Pending', 'Expired'].map((f) {
                final isSel = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f),
                    selected: isSel,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          ...filtered.map((doc) => _buildDocCard(doc, theme)),
        ],
      ),
    );
  }

  Widget _buildDocCard(SafetyDocument doc, ThemeData theme) {
    Color statusColor;
    String statusLabel;
    switch (doc.verificationStatus) {
      case DocumentVerificationStatus.verified:
        statusColor = AppPalette.success;
        statusLabel = 'Verified';
        break;
      case DocumentVerificationStatus.pendingVerification:
        statusColor = AppPalette.warning;
        statusLabel = 'Pending Verification';
        break;
      case DocumentVerificationStatus.rejected:
        statusColor = AppPalette.error;
        statusLabel = 'Rejected';
        break;
      case DocumentVerificationStatus.expired:
        statusColor = Colors.grey;
        statusLabel = 'Expired';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    doc.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${doc.documentType} â€¢ No: ${doc.documentNumber} (${doc.version})',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.link_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Related: ${doc.relatedEntity}', style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.date_range_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Text('Expires: ${doc.expiryDate.toString().split(" ")[0]}', style: const TextStyle(fontSize: 12)),
                const Spacer(),
                const Icon(Icons.verified_outlined, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(doc.verifiedBy, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Downloading file ${doc.fileUrl}...')),
                      );
                    },
                    icon: const Icon(Icons.remove_red_eye_rounded, size: 16),
                    label: const Text(SafetyDocumentsStrings.preview, style: TextStyle(fontSize: 12)),
                  ),
                  if (doc.verificationStatus == DocumentVerificationStatus.pendingVerification)
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<dynamic>(
                            builder: (_) => DocumentVerificationScreen(document: doc),
                          ),
                        ).then((verifiedDoc) {
                          if (verifiedDoc is SafetyDocument) {
                            setState(() {
                              final idx = _documents.indexWhere((d) => d.id == verifiedDoc.id);
                              if (idx != -1) _documents[idx] = verifiedDoc;
                            });
                          }
                        });
                      },
                      icon: const Icon(Icons.rule_folder_rounded, size: 16),
                      label: const Text(SafetyDocumentsStrings.verifyReview, style: TextStyle(fontSize: 12)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
