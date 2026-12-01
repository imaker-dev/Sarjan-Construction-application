import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class StoreTeamScreen extends StatelessWidget {
  const StoreTeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final team = [
      {'name': 'Harish Mehta', 'role': 'Store Incharge / Manager', 'id': 'EMP-STR-01', 'site': 'Sarjan Heights Phase 2', 'status': 'Checked In (08:45 AM)'},
      {'name': 'Ketan Solanki', 'role': 'Store Keeper (Chemical/Paint)', 'id': 'EMP-STR-05', 'site': 'Main Site Yard', 'status': 'Checked In (08:52 AM)'},
      {'name': 'Pravin Vaghela', 'role': 'Asset Custodian & Tool Crib', 'id': 'EMP-STR-09', 'site': 'Tool Room B', 'status': 'Checked In (09:00 AM)'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.storeTeam),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(StoreStrings.onboardNewStoreStaffStore001Opened)),
          );
        },
        icon: const Icon(Icons.person_add_rounded),
        label: const Text(StoreStrings.btnAddStaff),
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
                Icon(Icons.badge_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store001To004StoreDepartmentStaffProfile,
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
          ...team.map((stf) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppPalette.success.withValues(alpha: 0.15),
                child: Text(stf['name']![0], style: const TextStyle(fontWeight: FontWeight.bold, color: AppPalette.success)),
              ),
              title: Text(
                stf['name']!,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${stf['role']} • ${stf['id']}\nSite: ${stf['site']} • ${stf['status']}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              trailing: const Icon(Icons.verified_user_rounded, color: AppPalette.success, size: 20),
            ),
          )),
        ],
      ),
    );
  }
}
