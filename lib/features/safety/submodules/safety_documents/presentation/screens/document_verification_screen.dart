import 'package:sarjan_construction/features/safety/submodules/safety_documents/presentation/constants/safety_documents_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_documents/domain/models/safety_document_models.dart';

class DocumentVerificationScreen extends StatefulWidget {
  final SafetyDocument document;

  const DocumentVerificationScreen({
    super.key,
    required this.document,
  });

  @override
  State<DocumentVerificationScreen> createState() => _DocumentVerificationScreenState();
}

class _DocumentVerificationScreenState extends State<DocumentVerificationScreen> {
  final _reviewerRemarksCtrl = TextEditingController();
  bool _chkLegibility = true;
  bool _chkIssuingAuthority = true;
  bool _chkValidityPeriod = true;
  bool _chkMatchingEntity = true;

  @override
  void dispose() {
    _reviewerRemarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SafetyDocumentsStrings.verifySafetyDocument),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        SafetyDocumentsStrings.documentReviewVerification,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppPalette.warning.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(SafetyDocumentsStrings.awaitingVerification, style: TextStyle(color: AppPalette.warning, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Title: ${widget.document.title}', style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('Doc #: ${widget.document.documentNumber} â€¢ Type: ${widget.document.documentType}', style: const TextStyle(fontSize: 12)),
                Text('Entity: ${widget.document.relatedEntity} â€¢ Site: ${widget.document.site}', style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),

          const SizedBox(height: 16),

          const Text(SafetyDocumentsStrings.verificationChecklist, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),

          CheckboxListTile(
            title: const Text(SafetyDocumentsStrings.legibleAndOriginalWatermarkSealClear, style: TextStyle(fontSize: 13)),
            value: _chkLegibility,
            onChanged: (v) => setState(() => _chkLegibility = v!),
          ),
          CheckboxListTile(
            title: const Text(SafetyDocumentsStrings.authorizedIssuingAgencyGovtApprovedBody, style: TextStyle(fontSize: 13)),
            value: _chkIssuingAuthority,
            onChanged: (v) => setState(() => _chkIssuingAuthority = v!),
          ),
          CheckboxListTile(
            title: const Text(SafetyDocumentsStrings.validityPeriodUnexpiredAndAccurate, style: TextStyle(fontSize: 13)),
            value: _chkValidityPeriod,
            onChanged: (v) => setState(() => _chkValidityPeriod = v!),
          ),
          CheckboxListTile(
            title: const Text(SafetyDocumentsStrings.matchesLabourAssetContractorIdentificati, style: TextStyle(fontSize: 13)),
            value: _chkMatchingEntity,
            onChanged: (v) => setState(() => _chkMatchingEntity = v!),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _reviewerRemarksCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: SafetyDocumentsStrings.reviewerRemarksAuditNote,
              hintText: SafetyDocumentsStrings.enterComplianceOrDeficiencyRemarks,
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: SafetyDocumentsStrings.rejectDocument,
                  icon: Icons.cancel_outlined,
                  isOutlined: true,
                  onPressed: () {
                    final updated = widget.document.copyWith(
                      verificationStatus: DocumentVerificationStatus.rejected,
                      verifiedBy: 'Vikas Sharma (Safety Officer)',
                      remarks: _reviewerRemarksCtrl.text.trim().isEmpty ? 'Rejected by reviewer' : _reviewerRemarksCtrl.text.trim(),
                    );
                    Navigator.of(context).pop(updated);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  text: SafetyDocumentsStrings.approveVerify,
                  icon: Icons.check_circle_rounded,
                  onPressed: () {
                    final updated = widget.document.copyWith(
                      verificationStatus: DocumentVerificationStatus.verified,
                      verifiedBy: 'Vikas Sharma (Safety Officer)',
                      remarks: _reviewerRemarksCtrl.text.trim().isEmpty ? 'Verified compliant' : _reviewerRemarksCtrl.text.trim(),
                    );
                    Navigator.of(context).pop(updated);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
