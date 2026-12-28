import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';

class MachineryDocumentComplianceScreen extends StatefulWidget {
  const MachineryDocumentComplianceScreen({super.key});

  @override
  State<MachineryDocumentComplianceScreen> createState() =>
      _MachineryDocumentComplianceScreenState();
}

class _MachineryDocumentComplianceScreenState
    extends State<MachineryDocumentComplianceScreen> {
  final MachineryRepository _repo = MachineryRepository();
  String _selectedStatusFilter = 'All';
  DocumentCategory? _selectedCategoryFilter;
  String _searchQuery = '';

  List<MachineryComplianceDocument> get _filteredDocuments {
    return _repo.documents.where((doc) {
      final days = doc.daysUntilExpiry;

      if (_selectedStatusFilter == 'Expired' && !doc.isExpired) return false;
      if (_selectedStatusFilter == '<= 7 Days') {
        if (doc.isExpired || days > 7) return false;
      }
      if (_selectedStatusFilter == '<= 30 Days') {
        if (doc.isExpired || days > 30) return false;
      }
      if (_selectedStatusFilter == 'Valid' && (doc.isExpired || days <= 30)) {
        return false;
      }

      if (_selectedCategoryFilter != null &&
          doc.category != _selectedCategoryFilter) {
        return false;
      }

      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final match =
            doc.machineName.toLowerCase().contains(query) ||
            doc.documentNo.toLowerCase().contains(query) ||
            doc.category.label.toLowerCase().contains(query) ||
            doc.issuingAuthority.toLowerCase().contains(query);
        if (!match) return false;
      }

      return true;
    }).toList();
  }

  void _openRenewDocumentDialog(MachineryComplianceDocument doc) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final docNoController = TextEditingController(text: doc.documentNo);
    final remarksController = TextEditingController(text: doc.remarks);
    DateTime selectedDate = DateTime.now().add(const Duration(days: 365));
    final dateFormat = DateFormat('dd MMM yyyy');

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppPalette.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.autorenew_rounded,
                  color: AppPalette.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  MachineryStrings.renewDocumentTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.category.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppPalette.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  doc.machineName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  labelText: MachineryStrings.txtNewCertificatePolicyNo,
                  controller: docNoController,
                  hintText: MachineryStrings.enterRenewedCertificateReference,
                  prefixIcon: Icons.assignment_outlined,
                ),
                const SizedBox(height: 12),
                Text(
                  MachineryStrings.newExpiryDate,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isDark ? Colors.white24 : Colors.grey.shade400,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          dateFormat.format(selectedDate),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                          color: AppPalette.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  labelText: MachineryStrings.renewalRemarksIssuingInspector,
                  controller: remarksController,
                  maxLines: 2,
                  hintText:
                      MachineryStrings.endorsedFitnessOrInsuranceUpdateNotes,
                  prefixIcon: Icons.notes_outlined,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text(MachineryStrings.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppPalette.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                _repo.renewDocument(
                  docId: doc.id,
                  newExpiryDate: selectedDate,
                  newDocNo: docNoController.text.trim(),
                  remarks: remarksController.text.trim(),
                );
                setState(() {});
                Navigator.of(dialogCtx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppPalette.success,
                    content: Text(
                      'Document renewed! Valid until ${dateFormat.format(selectedDate)}.',
                    ),
                  ),
                );
              },
              child: const Text(MachineryStrings.saveAndUpdate),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddDocumentSheet() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final availableMachines = _repo.machinery;
    if (availableMachines.isEmpty) return;

    MachineryAsset selectedMachine = availableMachines.first;
    DocumentCategory selectedCategory = DocumentCategory.fitness;
    final docNoController = TextEditingController();
    final authorityController = TextEditingController(
      text: MachineryStrings.gujaratRtoThirdPartyInspector,
    );
    final remarksController = TextEditingController();
    DateTime expiryDate = DateTime.now().add(const Duration(days: 365));
    bool isMandatory = true;
    final dateFormat = DateFormat('dd MMM yyyy');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.all(18),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppPalette.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.note_add_rounded,
                          color: AppPalette.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              MachineryStrings.registerComplianceDocument,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              MachineryStrings.mach057StatutoryPlantRecords,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    MachineryStrings.selectMachineLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<MachineryAsset>(
                    isExpanded: true,
                    initialValue: selectedMachine,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: availableMachines
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(
                              '[${m.machineCode}] ${m.machineName}',
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setSheetState(() => selectedMachine = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    MachineryStrings.documentCategory,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<DocumentCategory>(
                    isExpanded: true,
                    initialValue: selectedCategory,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: DocumentCategory.values
                        .map(
                          (cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(
                              cat.label,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setSheetState(() => selectedCategory = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    labelText: MachineryStrings.documentCertificateNo,
                    controller: docNoController,
                    hintText: MachineryStrings.eGPuc2025998812,
                    prefixIcon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    labelText: MachineryStrings.issuingAuthorityAgency,
                    controller: authorityController,
                    hintText: MachineryStrings.eGRtoVadodaraInsuranceCo,
                    prefixIcon: Icons.account_balance_outlined,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    MachineryStrings.expiryDate,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: expiryDate,
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 365),
                        ),
                        lastDate: DateTime.now().add(
                          const Duration(days: 3650),
                        ),
                      );
                      if (picked != null) {
                        setSheetState(() => expiryDate = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isDark ? Colors.white24 : Colors.grey.shade400,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dateFormat.format(expiryDate),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: AppPalette.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(
                        value: isMandatory,
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() => isMandatory = val);
                          }
                        },
                      ),
                      Expanded(
                        child: Text(
                          MachineryStrings.mandatoryStatutoryComplianceDocument,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    labelText: MachineryStrings.remarksCoverageNotes,
                    controller: remarksController,
                    maxLines: 2,
                    hintText: MachineryStrings.policyTermsEndorsementNotes,
                    prefixIcon: Icons.notes_outlined,
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppPalette.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_rounded, size: 18),
                      label: const Text(
                        MachineryStrings.saveUploadDocument,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        final docNo = docNoController.text.trim();
                        if (docNo.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: AppPalette.danger,
                              content: Text(
                                MachineryStrings.enterDocNumberPrompt,
                              ),
                            ),
                          );
                          return;
                        }

                        final newDoc = MachineryComplianceDocument(
                          id: 'DOC-${DateTime.now().millisecondsSinceEpoch}',
                          machineId: selectedMachine.id,
                          machineName: selectedMachine.machineName,
                          documentNo: docNo,
                          category: selectedCategory,
                          issuingAuthority: authorityController.text.trim(),
                          issueDate: DateTime.now().subtract(
                            const Duration(days: 30),
                          ),
                          expiryDate: expiryDate,
                          isMandatory: isMandatory,
                          remarks: remarksController.text.trim(),
                        );
                        _repo.addDocument(newDoc);
                        setState(() {});
                        Navigator.of(sheetCtx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppPalette.primary,
                            content: Text(
                              'Document ${newDoc.documentNo} registered successfully.',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allDocs = _repo.documents;

    final expiredCount = allDocs.where((d) => d.isExpired).length;
    final urgentCount = allDocs
        .where((d) => !d.isExpired && d.daysUntilExpiry <= 7)
        .length;
    final warningCount = allDocs
        .where(
          (d) =>
              !d.isExpired && d.daysUntilExpiry > 7 && d.daysUntilExpiry <= 30,
        )
        .length;
    final validCount = allDocs
        .where((d) => !d.isExpired && d.daysUntilExpiry > 30)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              MachineryStrings.documentComplianceTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              MachineryStrings.documentComplianceSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddDocumentSheet,
        backgroundColor: AppPalette.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.note_add_rounded),
        label: const Text(MachineryStrings.btnAddDocument),
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildKPIBox(
                    label: MachineryStrings.expired,
                    count: '$expiredCount',
                    color: AppPalette.danger,
                    icon: Icons.cancel_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildKPIBox(
                    label: MachineryStrings.expiringIn7Days,
                    count: '$urgentCount',
                    color: Colors.amber.shade900,
                    icon: Icons.warning_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildKPIBox(
                    label: MachineryStrings.expiringIn30Days,
                    count: '$warningCount',
                    color: Colors.orange.shade700,
                    icon: Icons.access_time_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildKPIBox(
                    label: MachineryStrings.compliant,
                    count: '$validCount',
                    color: AppPalette.success,
                    icon: Icons.check_circle_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            AppTextField(
              hintText: MachineryStrings.searchByMachineDocNumberCategory,
              prefixIcon: Icons.search_rounded,
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
            ),

            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Expired', '<= 7 Days', '<= 30 Days', 'Valid']
                    .map((filter) {
                      final isSelected = _selectedStatusFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          selected: isSelected,
                          label: Text(filter),
                          onSelected: (_) =>
                              setState(() => _selectedStatusFilter = filter),
                          selectedColor: AppPalette.primary.withValues(
                            alpha: 0.18,
                          ),
                          checkmarkColor: AppPalette.primary,
                          labelStyle: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? AppPalette.primary
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      );
                    })
                    .toList(),
              ),
            ),

            const SizedBox(height: 8),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _selectedCategoryFilter == null,
                      label: const Text(MachineryStrings.allCategories),
                      onSelected: (_) =>
                          setState(() => _selectedCategoryFilter = null),
                    ),
                  ),
                  ...DocumentCategory.values.map((cat) {
                    final isSelected = _selectedCategoryFilter == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: isSelected,
                        label: Text(cat.label),
                        onSelected: (_) =>
                            setState(() => _selectedCategoryFilter = cat),
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 16),

            AppSectionHeader(
              title: 'Documents List (${_filteredDocuments.length})',
              trailing: Text(
                MachineryStrings.liveAudit,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),

            const SizedBox(height: 10),

            if (_filteredDocuments.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        MachineryStrings.noMatchingComplianceDocuments,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._filteredDocuments.map((doc) => _buildDocumentCard(doc)),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildKPIBox({
    required String label,
    required String count,
    required Color color,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 4),
          Text(
            count,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(MachineryComplianceDocument doc) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateFormat = DateFormat('dd MMM yyyy');

    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (doc.isExpired) {
      statusColor = AppPalette.danger;
      final daysAgo = DateTime.now().difference(doc.expiryDate).inDays;
      statusText = 'Expired (${daysAgo == 0 ? 'Today' : '$daysAgo d ago'})';
      statusIcon = Icons.warning_rounded;
    } else if (doc.daysUntilExpiry <= 7) {
      statusColor = Colors.amber.shade900;
      statusText = 'Expires in ${doc.daysUntilExpiry} days';
      statusIcon = Icons.error_outline_rounded;
    } else if (doc.daysUntilExpiry <= 30) {
      statusColor = Colors.orange.shade700;
      statusText = 'Expires in ${doc.daysUntilExpiry} days';
      statusIcon = Icons.access_time_rounded;
    } else {
      statusColor = AppPalette.success;
      statusText = 'Valid until ${dateFormat.format(doc.expiryDate)}';
      statusIcon = Icons.check_circle_outline_rounded;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: doc.isExpired
              ? AppPalette.danger.withValues(alpha: 0.6)
              : (isDark ? Colors.white12 : Colors.grey.shade200),
          width: doc.isExpired ? 1.5 : 1.0,
        ),
      ),
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    doc.category.label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppPalette.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
                if (doc.isMandatory)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      MachineryStrings.mandatoryBadge,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 12, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              doc.machineName,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 6),

            Row(
              children: [
                Icon(
                  Icons.assignment_outlined,
                  size: 14,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'No: ${doc.documentNo}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),

            Row(
              children: [
                Icon(
                  Icons.account_balance_outlined,
                  size: 14,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    doc.issuingAuthority,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            if (doc.remarks.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                doc.remarks,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 11,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  side: BorderSide(
                    color: doc.isExpired
                        ? AppPalette.danger
                        : AppPalette.primary,
                  ),
                ),
                onPressed: () => _openRenewDocumentDialog(doc),
                icon: Icon(
                  Icons.autorenew_rounded,
                  size: 16,
                  color: doc.isExpired ? AppPalette.danger : AppPalette.primary,
                ),
                label: Text(
                  doc.isExpired
                      ? MachineryStrings.renewExpiredDocument
                      : MachineryStrings.btnRenewDocument,
                  style: TextStyle(
                    color: doc.isExpired
                        ? AppPalette.danger
                        : AppPalette.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
