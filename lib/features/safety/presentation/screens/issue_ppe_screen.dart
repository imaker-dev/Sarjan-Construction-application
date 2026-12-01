import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/safety/domain/models/ppe_and_permit_models.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_bloc.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';

class IssuePpeScreen extends StatefulWidget {
  final PpeItem? initialPpeItem;

  const IssuePpeScreen({
    super.key,
    this.initialPpeItem,
  });

  @override
  State<IssuePpeScreen> createState() => _IssuePpeScreenState();
}

class _IssuePpeScreenState extends State<IssuePpeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labourIdController = TextEditingController(text: SafetyStrings.lab0001);
  final _labourNameController = TextEditingController(text: SafetyStrings.rameshwarSinghYadav);
  final _tradeController = TextEditingController(text: SafetyStrings.mason);
  final _quantityController = TextEditingController(text: SafetyStrings.txt1);
  final _sizeController = TextEditingController(text: SafetyStrings.standard);

  late PpeItem _selectedPpe;
  bool _isAcknowledged = true;

  @override
  void initState() {
    super.initState();
    _selectedPpe = widget.initialPpeItem ??
        const PpeItem(
          id: 'PPE-001',
          itemName: 'Safety Helmet with Chin Strap (EN 397)',
          category: PpeCategory.headProtection,
          sizeOrSpec: 'Standard Adjustable / Yellow',
          inStockQuantity: 145,
          totalIssued: 380,
          standardCode: 'IS 2925 / EN 397',
        );
  }

  @override
  void dispose() {
    _labourIdController.dispose();
    _labourNameController.dispose();
    _tradeController.dispose();
    _quantityController.dispose();
    _sizeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final id = 'ISS-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    final now = DateTime.now();
    final issuedDate = '${now.day.toString().padLeft(2, '0')} Nov ${now.year}';
    final replacementDate = '${now.day.toString().padLeft(2, '0')} May ${now.year + 1}';

    final currentUser = context.read<AuthBloc>().state.user;
    final issuerText = currentUser != null && currentUser.name.isNotEmpty
        ? '${currentUser.name} (${currentUser.role})'
        : 'Authorized Site Personnel';

    final record = PpeIssuanceRecord(
      id: id,
      labourId: _labourIdController.text.trim(),
      labourName: _labourNameController.text.trim(),
      trade: _tradeController.text.trim(),
      ppeItemId: _selectedPpe.id,
      ppeItemName: _selectedPpe.itemName,
      size: _sizeController.text.trim(),
      quantity: int.tryParse(_quantityController.text.trim()) ?? 1,
      issuedDate: issuedDate,
      expectedReplacementDate: replacementDate,
      issuedBy: issuerText,
      condition: PpeCondition.newlyIssued,
      isAcknowledged: _isAcknowledged,
    );

    context.read<SafetyOperationsBloc>().add(IssuePpeEvent(record));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('PPE ${record.ppeItemName} issued to ${record.labourName}'),
        backgroundColor: AppPalette.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.issuePpeTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              '${AppStrings.screenIdSafety021} • Personal Protective Equipment',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(SizeUtil.getDynamicSpacing(context, 16)),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInventoryBadge(theme, isDark),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                Text(
                  SafetyStrings.workerInformation,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 10)),
                TextFormField(
                  controller: _labourIdController,
                  decoration: InputDecoration(
                    labelText: SafetyStrings.labourId,
                    hintText: SafetyStrings.eGLab0001,
                    prefixIcon: const Icon(Icons.badge_outlined),
                    filled: true,
                    fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter ID' : null,
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 12)),
                TextFormField(
                  controller: _labourNameController,
                  decoration: InputDecoration(
                    labelText: SafetyStrings.workerFullName,
                    prefixIcon: const Icon(Icons.person_outline),
                    filled: true,
                    fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 12)),
                TextFormField(
                  controller: _tradeController,
                  decoration: InputDecoration(
                    labelText: SafetyStrings.designatedTradeOccupation,
                    prefixIcon: const Icon(Icons.handyman_outlined),
                    filled: true,
                    fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
                Text(
                  SafetyStrings.ppeItemSpecificationSizing,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 10)),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(_selectedPpe.category.icon, color: theme.colorScheme.primary, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedPpe.itemName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                            ),
                            Text(
                              'Standard: ${_selectedPpe.standardCode} • Available: ${_selectedPpe.inStockQuantity} Units',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _sizeController,
                        decoration: InputDecoration(
                          labelText: SafetyStrings.sizeSpec,
                          hintText: SafetyStrings.eGSize9OrUniversal,
                          filled: true,
                          fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: SafetyStrings.quantity,
                          filled: true,
                          fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _isAcknowledged,
                  activeColor: AppPalette.success,
                  title: const Text(SafetyStrings.ppeAcknowledgmentTitle),
                  subtitle: const Text(SafetyStrings.ppeAcknowledgmentSubtitle),
                  onChanged: (val) {
                    setState(() {
                      _isAcknowledged = val ?? true;
                    });
                  },
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 30)),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.shield_rounded),
                    label: const Text(
                      SafetyStrings.confirmPpeIssuanceSafety021,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInventoryBadge(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : AppPalette.grey100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.inventory_2_outlined, size: 20, color: Colors.teal),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              SafetyStrings.issuingPpeUpdatesLocalSiteRecordsStoreIn,
              style: TextStyle(fontSize: 11.5, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
