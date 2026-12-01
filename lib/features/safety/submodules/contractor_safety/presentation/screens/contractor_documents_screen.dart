import 'package:sarjan_construction/features/safety/submodules/contractor_safety/presentation/constants/contractor_safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/contractor_safety/domain/models/contractor_models.dart';

class ContractorDocumentsScreen extends StatelessWidget {
  final ContractorSafetyProfileItem contractor;

  const ContractorDocumentsScreen({
    super.key,
    required this.contractor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final List<ContractorDocItem> docs = [
      ContractorDocItem(
        id: 'CDOC-01',
        contractorName: contractor.name,
        docType: 'Workmen Compensation (WC) Insurance Policy',
        docNumber: 'WC-2025-99881',
        expiryDate: DateTime.now().add(const Duration(days: 120)),
        isVerified: true,
      ),
      ContractorDocItem(
        id: 'CDOC-02',
        contractorName: contractor.name,
        docType: 'ESI / PF Statutory Registration & Challan',
        docNumber: 'PF-EST-88123',
        expiryDate: DateTime.now().add(const Duration(days: 300)),
        isVerified: true,
      ),
      ContractorDocItem(
        id: 'CDOC-03',
        contractorName: contractor.name,
        docType: 'Contractor Safety Policy & EHS Undertaking',
        docNumber: 'EHS-U-01',
        expiryDate: DateTime.now().add(const Duration(days: 180)),
        isVerified: true,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('${contractor.name} ${ContractorSafetyStrings.documentsSuffix}'),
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
                    ContractorSafetyStrings.safety059ContractorLegalSafetyDocuments,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...docs.map((d) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: ListTile(
              leading: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
              title: Text(d.docType, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: Text('${ContractorSafetyStrings.docNumberPrefix}${d.docNumber}\n${ContractorSafetyStrings.expiresPrefix}${d.expiryDate.toString().split(" ")[0]}', style: const TextStyle(fontSize: 11)),
              trailing: const Icon(Icons.verified_rounded, color: AppPalette.success),
            ),
          )),
        ],
      ),
    );
  }
}
