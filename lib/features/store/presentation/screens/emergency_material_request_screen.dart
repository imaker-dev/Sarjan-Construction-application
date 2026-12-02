import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class EmergencyMaterialRequestScreen extends StatelessWidget {
  const EmergencyMaterialRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.emergencyMaterialTitle),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppPalette.danger, AppPalette.danger.withValues(alpha: 0.8)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                      child: Text(
                        StoreStrings.store043PrioritySiteSafetyEngineeringDis,
                        style: theme.textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Icon(Icons.emergency_rounded, color: Colors.white, size: 26),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  StoreStrings.emergencyMaterialRequisitions,
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  StoreStrings.immediateDispatchProtocolBypassesStandar,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        StoreStrings.emr2026003SafetyDepartment,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppPalette.danger.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          AppStrings.actionRequired,
                          style: theme.textTheme.labelSmall?.copyWith(color: AppPalette.danger, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    StoreStrings.towerB14thFloor4NosFallArrestInertiaBloc,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    StoreStrings.requestedByVikasSharmaTime12MinsAgo,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppPalette.danger, foregroundColor: Colors.white),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text(StoreStrings.store044EmergencyDispatchVoucherIssuedGa)),
                        );
                      },
                      icon: const Icon(Icons.flash_on_rounded, size: 16),
                      label: const Text(StoreStrings.btnImmediateDispatch),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
