import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';

class OperatorRegisterScreen extends StatefulWidget {
  const OperatorRegisterScreen({super.key});

  @override
  State<OperatorRegisterScreen> createState() => _OperatorRegisterScreenState();
}

class _OperatorRegisterScreenState extends State<OperatorRegisterScreen> {
  final MachineryRepository _repo = MachineryRepository();
  String _searchQuery = '';
  MachineryCategory? _selectedCategory;

  void _refresh() {
    setState(() {});
  }

  void _openAddOperatorDialog() {
    final nameController = TextEditingController();
    final mobileController = TextEditingController();
    final licenseController = TextEditingController();
    final expController = TextEditingController(text: MachineryStrings.txt3);
    final projectController = TextEditingController(
      text: MachineryStrings.sarjanHeightsHighriseTower,
    );
    final siteController = TextEditingController(
      text: MachineryStrings.towerBYard,
    );
    String licenseType = 'Heavy Commercial Vehicle (HCV)';
    DateTime expiryDate = DateTime.now().add(const Duration(days: 365 * 2));
    final selectedCategories = <MachineryCategory>{
      MachineryCategory.excavator,
      MachineryCategory.jcbBackhoe,
    };

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final theme = Theme.of(ctx);
          final isDark = theme.brightness == Brightness.dark;

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.88,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              left: 16,
              right: 16,
              top: 16,
            ),
            child: Column(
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
                const SizedBox(height: 12),
                const AppSectionHeader(
                  title: MachineryStrings.registerOperatorModalTitle,
                  badge: MachineryStrings.registerOperatorBadge,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: [
                      AppTextField(
                        controller: nameController,
                        labelText: MachineryStrings.operatorNameLabel,
                        hintText: MachineryStrings.eGRameshKumar,
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: mobileController,
                        labelText: MachineryStrings.operatorMobileLabel,
                        hintText: MachineryStrings.txt919876543210,
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: licenseController,
                        labelText: MachineryStrings.licenseNoLabel,
                        hintText: MachineryStrings.eGGj062018009841,
                        prefixIcon: Icons.badge_outlined,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: licenseType,
                        decoration: InputDecoration(
                          labelText: MachineryStrings.licenseCategoryLabel,
                          prefixIcon: const Icon(Icons.credit_card_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Heavy Commercial Vehicle (HCV)',
                            child: Text(
                              MachineryStrings.licenseCategoryHcv,
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'Construction Plant Operator (CPCS)',
                            child: Text(
                              MachineryStrings.licenseCategoryCpcs,
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'Mobile Crane Operator Class II',
                            child: Text(
                              MachineryStrings.licenseCategoryCrane,
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'Heavy Earthmoving Special',
                            child: Text(
                              MachineryStrings.licenseCategoryEarthmoving,
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => licenseType = val);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: expController,
                        labelText: MachineryStrings.experienceLabel,
                        hintText: MachineryStrings.eG5,
                        prefixIcon: Icons.timeline_outlined,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark
                                ? Colors.white12
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  MachineryStrings.licenseExpiryDate,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  DateFormat('dd MMM yyyy').format(expiryDate),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            TextButton.icon(
                              icon: const Icon(
                                Icons.calendar_month_outlined,
                                size: 16,
                              ),
                              label: const Text(MachineryStrings.changeDate),
                              onPressed: () async {
                                final d = await showDatePicker(
                                  context: ctx,
                                  initialDate: expiryDate,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365 * 10),
                                  ),
                                );
                                if (d != null) {
                                  setModalState(() => expiryDate = d);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        MachineryStrings.qualifiedMachineryTypes,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: MachineryCategory.values.map((cat) {
                          final isSelected = selectedCategories.contains(cat);
                          return FilterChip(
                            label: Text(
                              cat.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              setModalState(() {
                                if (selected) {
                                  selectedCategories.add(cat);
                                } else {
                                  if (selectedCategories.length > 1) {
                                    selectedCategories.remove(cat);
                                  }
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: projectController,
                        labelText: MachineryStrings.assignedProject1,
                        prefixIcon: Icons.apartment_outlined,
                      ),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: siteController,
                        labelText: MachineryStrings.assignedSiteLocation,
                        prefixIcon: Icons.location_on_outlined,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: MachineryStrings.saveOperatorProfile,
                  icon: Icons.check_circle_outline,
                  onPressed: () {
                    if (nameController.text.trim().isEmpty ||
                        mobileController.text.trim().isEmpty ||
                        licenseController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            MachineryStrings
                                .pleaseFillAllMandatoryOperatorFields,
                          ),
                        ),
                      );
                      return;
                    }

                    final newOperator = OperatorProfile(
                      id: 'OP-${DateTime.now().millisecondsSinceEpoch % 10000}',
                      operatorCode: 'OP-${100 + _repo.operators.length + 1}',
                      name: nameController.text.trim(),
                      mobileNumber: mobileController.text.trim(),
                      licenseNumber: licenseController.text.trim(),
                      licenseType: licenseType,
                      licenseExpiryDate: expiryDate,
                      experienceYears:
                          int.tryParse(expController.text.trim()) ?? 3,
                      qualifiedCategories: selectedCategories.toList(),
                      currentProject: projectController.text.trim(),
                      currentSite: siteController.text.trim(),
                      isActive: true,
                    );

                    _repo.addOperator(newOperator);
                    Navigator.of(ctx).pop();
                    _refresh();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Operator ${newOperator.name} (${newOperator.operatorCode}) registered successfully!',
                        ),
                        backgroundColor: AppPalette.success,
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final operators = _repo.operators.where((o) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final match =
            o.name.toLowerCase().contains(q) ||
            o.operatorCode.toLowerCase().contains(q) ||
            o.mobileNumber.contains(q) ||
            o.licenseNumber.toLowerCase().contains(q);
        if (!match) return false;
      }
      if (_selectedCategory != null) {
        if (!o.qualifiedCategories.contains(_selectedCategory)) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.operatorRegisterTitle,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.operatorRegisterSubtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: MachineryStrings.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddOperatorDialog,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text(MachineryStrings.btnAddOperator),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.w(4),
              vertical: 8,
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: MachineryStrings.searchOperatorsHint,
                prefixIcon: const Icon(Icons.search, size: 20),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white12 : Colors.grey.shade300,
                  ),
                ),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: context.w(4)),
            child: Row(
              children: [
                FilterChip(
                  label: const Text(
                    MachineryStrings.allCategories,
                    style: TextStyle(fontSize: 11),
                  ),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 6),
                ...[
                  MachineryCategory.excavator,
                  MachineryCategory.jcbBackhoe,
                  MachineryCategory.hydraCrane,
                  MachineryCategory.transitMixer,
                  MachineryCategory.roadRoller,
                  MachineryCategory.concretePump,
                ].map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(
                        c.label,
                        style: const TextStyle(fontSize: 11),
                      ),
                      selected: _selectedCategory == c,
                      onSelected: (val) =>
                          setState(() => _selectedCategory = val ? c : null),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.w(4)),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Showing ${operators.length} of ${_repo.operators.length} Registered Operators',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          Expanded(
            child: operators.isEmpty
                ? const CommonEmptyState(
                    icon: Icons.person_search_outlined,
                    title: MachineryStrings.noOperatorsFoundTitle,
                    message: MachineryStrings.noOperatorsFoundMsg,
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w(4),
                      vertical: 6,
                    ),
                    itemCount: operators.length,
                    itemBuilder: (context, index) {
                      final op = operators[index];
                      return _buildOperatorCard(context, op);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOperatorCard(BuildContext context, OperatorProfile op) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isLicenseExpiring = op.licenseExpiryDate.isBefore(
      DateTime.now().add(const Duration(days: 30)),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isLicenseExpiring
              ? Colors.orange.withValues(alpha: 0.5)
              : (isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2)),
          width: isLicenseExpiring ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: theme.colorScheme.primary.withValues(
                    alpha: 0.15,
                  ),
                  child: Text(
                    op.name.isNotEmpty ? op.name[0] : 'O',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              op.operatorCode,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                                color: theme.colorScheme.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: op.isActive
                                  ? AppPalette.success.withValues(alpha: 0.12)
                                  : Colors.grey.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              op.isActive
                                  ? MachineryStrings.active
                                  : MachineryStrings.inactive,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: op.isActive
                                    ? AppPalette.success
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        op.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${op.experienceYears} Yrs Exp',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Icon(Icons.phone, size: 13, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  op.mobileNumber,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.badge_outlined,
                        size: 13,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          op.licenseNumber,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            Row(
              children: [
                Icon(
                  Icons.verified_outlined,
                  size: 13,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    op.licenseType,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isLicenseExpiring
                        ? Colors.orange.withValues(alpha: 0.15)
                        : Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Exp: ${DateFormat('dd MMM yy').format(op.licenseExpiryDate)}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isLicenseExpiring
                          ? Colors.orange
                          : AppPalette.success,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: op.qualifiedCategories.map((cat) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(cat.label, style: const TextStyle(fontSize: 10)),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 13,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${op.currentProject} • ${op.currentSite}',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
