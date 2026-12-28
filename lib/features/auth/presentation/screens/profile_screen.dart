import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_card.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/constants/auth_strings.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/employee_document_upload_screen.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/profile_access_list_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user =
        context.select((AuthBloc b) => b.state.user) ?? const AuthUser.empty();

    return Scaffold(
      appBar: AppBar(title: const Text(AuthStrings.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StaggerListRow(
            index: 0,
            child: AppCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.designation ?? user.roleName ?? user.role,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (user.status != null && user.status!.isNotEmpty)
                              AppStatusChip(
                                label: user.status!,
                                color: AppPalette.success,
                              ),
                            if (user.functionalRoleKey != null &&
                                user.functionalRoleKey!.isNotEmpty)
                              AppStatusChip(
                                label: user.functionalRoleKey!,
                                color: theme.colorScheme.primary,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const AppSectionHeader(title: AuthStrings.documentsSection),
          const SizedBox(height: 6),
          StaggerListRow(
            index: 1,
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: theme.colorScheme.primary.withValues(
                      alpha: 0.12,
                    ),
                    child: Icon(
                      Icons.upload_file_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AuthStrings.uploadDocument,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AuthStrings.uploadDocumentSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () {
                      final empId = user.employeeId;
                      if (empId == null || empId.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(AuthStrings.employeeIdUnavailable),
                          ),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => EmployeeDocumentUploadScreen(
                            employeeId: empId,
                            employeeName: user.name,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.upload_rounded, size: 18),
                    label: const Text('Upload'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const AppSectionHeader(title: AuthStrings.personalAndContact),
          const SizedBox(height: 6),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ProfileInfoRow(
                  icon: Icons.badge_outlined,
                  label: AuthStrings.employeeCodeLabel,
                  value: user.employeeCode ?? '--',
                ),
                const _ProfileDivider(),
                _ProfileInfoRow(
                  icon: Icons.work_outline_rounded,
                  label: AuthStrings.designationLabel,
                  value: user.designation ?? user.roleName ?? '--',
                ),
                const _ProfileDivider(),
                _ProfileInfoRow(
                  icon: Icons.category_outlined,
                  label: AuthStrings.tradeCategoryLabel,
                  value: user.tradeCategory ?? '--',
                ),
                const _ProfileDivider(),
                _ProfileInfoRow(
                  icon: Icons.event_available_outlined,
                  label: AuthStrings.joiningDateLabel,
                  value: user.joiningDate ?? '--',
                ),
                const _ProfileDivider(),
                _ProfileInfoRow(
                  icon: Icons.alternate_email_rounded,
                  label: AuthStrings.loginIdLabel,
                  value: user.email.isNotEmpty ? user.email : '--',
                ),
                const _ProfileDivider(),
                _ProfileInfoRow(
                  icon: Icons.email_outlined,
                  label: AuthStrings.contactEmailLabel,
                  value: user.contactEmail ?? user.email,
                ),
                const _ProfileDivider(),
                _ProfileInfoRow(
                  icon: Icons.phone_outlined,
                  label: AuthStrings.contactPhoneLabel,
                  value: user.contactPhone ?? '--',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const AppSectionHeader(title: AuthStrings.organizationAndDepartment),
          const SizedBox(height: 6),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ProfileInfoRow(
                  icon: Icons.business_outlined,
                  label: AuthStrings.companyLabel,
                  value:
                      user.companyCode != null && user.companyCode!.isNotEmpty
                      ? '${user.companyName} (${user.companyCode})'
                      : user.companyName,
                ),
                if (user.primaryDepartment != null) ...[
                  const _ProfileDivider(),
                  _ProfileInfoRow(
                    icon: Icons.apartment_outlined,
                    label: AuthStrings.primaryDepartmentLabel,
                    value:
                        '${user.primaryDepartment!.departmentName} (${user.primaryDepartment!.departmentCode})',
                  ),
                ],
                if (user.departments.isNotEmpty) ...[
                  const _ProfileDivider(),
                  _ProfileInfoRow(
                    icon: Icons.groups_outlined,
                    label: AuthStrings.departmentsLabel,
                    value: user.departments
                        .map((d) => '${d.departmentName} (${d.category})')
                        .join(', '),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          const AppSectionHeader(title: AuthStrings.assignmentsAndAccess),
          const SizedBox(height: 6),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ProfileInfoRow(
                  icon: Icons.security_outlined,
                  label: AuthStrings.roleLabel,
                  value: user.roleName != null && user.roleName!.isNotEmpty
                      ? '${user.roleName} (${user.role})'
                      : user.role,
                ),
                const _ProfileDivider(),
                _ProfileInfoRow(
                  icon: Icons.verified_user_outlined,
                  label: AuthStrings.functionalRoleLabel,
                  value:
                      user.functionalRoleKey ?? user.functionalCategory ?? '--',
                ),
                const _ProfileDivider(),
                _ProfileInfoRow(
                  icon: Icons.key_outlined,
                  label: AuthStrings.permissionsLabel,
                  value: '${user.permissions.length}',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ProfileAccessListScreen(
                          title: AuthStrings.permissionsLabel,
                          items: user.permissions,
                          icon: Icons.key_outlined,
                        ),
                      ),
                    );
                  },
                ),
                const _ProfileDivider(),
                _ProfileInfoRow(
                  icon: Icons.checklist_rounded,
                  label: AuthStrings.operationsLabel,
                  value: '${user.operations.length}',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ProfileAccessListScreen(
                          title: AuthStrings.operationsLabel,
                          items: user.operations,
                          icon: Icons.checklist_rounded,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          if (user.assignments.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final a in user.assignments)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.assignment_ind_outlined,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${a.roleName} · ${a.scopeType}'
                          '${a.siteName != null ? ' · ${a.siteName}' : ''}'
                          '${a.projectName != null ? ' · ${a.projectName}' : ''}'
                          '${a.headOfficeName != null ? ' · ${a.headOfficeName}' : ''}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ProfileDivider extends StatelessWidget {
  const _ProfileDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.14),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      dense: true,
      onTap: onTap,
      leading: Icon(icon, size: 18, color: theme.colorScheme.primary),
      title: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(
        value,
        style: theme.textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
      ),
      trailing: onTap != null
          ? Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            )
          : null,
    );
  }
}
