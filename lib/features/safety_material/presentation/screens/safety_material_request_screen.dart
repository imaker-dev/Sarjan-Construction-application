import 'package:sarjan_construction/features/safety_material/presentation/constants/safety_material_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';

class SafetyMaterialRequestScreen extends StatefulWidget {
  const SafetyMaterialRequestScreen({super.key});

  @override
  State<SafetyMaterialRequestScreen> createState() => _SafetyMaterialRequestScreenState();
}

class _SafetyMaterialRequestScreenState extends State<SafetyMaterialRequestScreen> {
  final _formKey = GlobalKey<FormState>();

  String _category = 'Personal Protective Equipment (PPE)';
  String _item = 'EN397 Industrial Safety Helmets (Yellow)';
  final _qtyCtrl = TextEditingController(text: SafetyMaterialStrings.txt50);
  String _unit = 'Nos';
  String _priority = 'High';
  final _purposeCtrl = TextEditingController(text: SafetyMaterialStrings.txtNewBatchOf50IncomingShutteringCarpenter);

  final List<String> _categories = [
    'Personal Protective Equipment (PPE)',
    'Fall Protection Equipment',
    'Emergency & First Aid Consumables',
    'Safety Signage & Barricading Tape',
    'Fire Safety Equipment',
  ];

  final List<String> _items = [
    'EN397 Industrial Safety Helmets (Yellow)',
    'Reflective High-Vis Jackets (Class 2)',
    'Full Body Harness with Double Lanyard',
    'Steel Toe Cap Safety Shoes (Sizes 7-10)',
    'Heavy-duty Cut Resistant Gloves',
    'First Aid Trauma Kit Refill Pack',
    'Danger: Men Working Overhead Signboards',
  ];

  final List<Map<String, dynamic>> _recentRequests = [
    {
      'id': 'REQ-MAT-001',
      'item': 'Full Body Safety Harnesses',
      'qty': '25 Nos',
      'status': 'Issued by Store • Verified by Safety',
      'color': AppPalette.success,
    },
    {
      'id': 'REQ-MAT-002',
      'item': 'High-Visibility Vests (XL)',
      'qty': '100 Nos',
      'status': 'Pending Store Dispatch',
      'color': AppPalette.warning,
    },
  ];

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _purposeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.requestMaterial),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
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
                  Icon(Icons.inventory_2_rounded, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      SafetyMaterialStrings.safety039StoreIndentForSafetyGearMateria,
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

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: SafetyMaterialStrings.materialCategory, prefixIcon: Icon(Icons.category_rounded)),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)))).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: _item,
              decoration: const InputDecoration(labelText: SafetyMaterialStrings.catalogueMaterialItem, prefixIcon: Icon(Icons.shield_outlined)),
              items: _items.map((i) => DropdownMenuItem(value: i, child: Text(i, style: const TextStyle(fontSize: 13)))).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _item = v);
              },
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: SafetyMaterialStrings.quantityRequired),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    decoration: const InputDecoration(labelText: SafetyMaterialStrings.unit),
                    items: ['Nos', 'Sets', 'Boxes', 'Rolls', 'Pairs'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _unit = v);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: const InputDecoration(labelText: SafetyMaterialStrings.indentPriority, prefixIcon: Icon(Icons.priority_high_rounded)),
              items: ['Normal', 'High', 'Urgent / Immediate'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _priority = v);
              },
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _purposeCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: SafetyMaterialStrings.purposeDeploymentArea,
                hintText: SafetyMaterialStrings.explainRequirementReason,
              ),
            ),

            const SizedBox(height: 20),

            AppButton(
              text: SafetyMaterialStrings.submitMaterialIndentToStore,
              icon: Icons.send_rounded,
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  setState(() {
                    _recentRequests.insert(0, {
                      'id': 'REQ-MAT-00${_recentRequests.length + 1}',
                      'item': _item,
                      'qty': '${_qtyCtrl.text.trim()} $_unit',
                      'status': 'Submitted to Store • Pending Approval',
                      'color': theme.colorScheme.primary,
                    });
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(SafetyMaterialStrings.safetyMaterialRequestSentToCentralStore)),
                  );
                }
              },
            ),

            const SizedBox(height: 24),

            const Text(SafetyMaterialStrings.recentStoreMaterialIndentsScreen172Track, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 10),

            ..._recentRequests.map((r) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: (r['color'] as Color).withValues(alpha: 0.15),
                  child: Icon(Icons.shopping_bag_outlined, color: r['color'] as Color),
                ),
                title: Text(r['item'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: Text('${r['id']} • Qty: ${r['qty']}\n${r['status']}', style: const TextStyle(fontSize: 11)),
                isThreeLine: true,
              ),
            )),
          ],
        ),
      ),
    );
  }
}
