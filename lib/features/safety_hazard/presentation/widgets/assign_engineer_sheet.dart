import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety_hazard/data/datasources/hazard_remote_data_source.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/constants/safety_hazard_strings.dart';

class AssignEngineerSheet extends StatefulWidget {
  final Hazard hazard;
  final ValueChanged<Map<String, String>> onAssign;

  const AssignEngineerSheet({
    super.key,
    required this.hazard,
    required this.onAssign,
  });

  @override
  State<AssignEngineerSheet> createState() => _AssignEngineerSheetState();
}

class _AssignEngineerSheetState extends State<AssignEngineerSheet> {
  final TextEditingController _manualIdController = TextEditingController();
  final List<Map<String, String>> _employees = [];
  String? _departmentTitle;
  bool _loading = true;
  String? _selectedEmployeeId;

  String get _audienceMode => widget.hazard.audienceMode.toUpperCase();

  @override
  void initState() {
    super.initState();
    _selectedEmployeeId = widget.hazard.assignedEngineerId;
    if (_selectedEmployeeId != null) {
      _manualIdController.text = _selectedEmployeeId!;
    }
    _loadEmployees();
  }

  @override
  void dispose() {
    _manualIdController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    final ds = ServiceLocator.instance.maybeGet<HazardRemoteDataSource>();
    final siteId = widget.hazard.siteId ?? '';

    if (_audienceMode == 'DEPARTMENT' &&
        (widget.hazard.audienceDepartmentId ?? '').isNotEmpty &&
        ds != null) {
      final deptId = widget.hazard.audienceDepartmentId!;
      try {
        if (siteId.isNotEmpty) {
          final depts = await ds.listSiteDepartments(siteId);
          final matchedDept = depts.where((d) => d['id'] == deptId).firstOrNull;
          if (matchedDept != null) {
            _departmentTitle = matchedDept['name'];
          }
        }
        final members = await ds.listDepartmentMembers(deptId);
        for (final item in members) {
          _employees.add({
            'id': item['id'] ?? '',
            'name': item['name'] ?? '',
            'role': item['subtitle'] ?? '',
          });
        }
        _preselectFirst();
        if (mounted) setState(() => _loading = false);
        return;
      } catch (_) {}
    }

    if (ds != null && siteId.isNotEmpty) {
      try {
        final team = await ds.listSiteTeam(siteId);
        final allowedIds = widget.hazard.audienceEmployeeIds;
        for (final item in team) {
          final id = item['id'] ?? '';
          if (_audienceMode == 'EMPLOYEES' &&
              allowedIds.isNotEmpty &&
              !allowedIds.contains(id)) {
            continue;
          }
          _employees.add({
            'id': id,
            'name': item['name'] ?? '',
            'role': item['subtitle'] ?? '',
          });
        }
        if (_audienceMode == 'EMPLOYEES' &&
            _employees.isEmpty &&
            allowedIds.isNotEmpty) {
          for (final id in allowedIds) {
            _employees.add({
              'id': id,
              'name': id,
              'role': 'Selected Audience Employee',
            });
          }
        }
        if (_employees.isNotEmpty) {
          _preselectFirst();
          if (mounted) setState(() => _loading = false);
          return;
        }
      } catch (_) {}
    }

    final client = ServiceLocator.instance.maybeGet<ApiClient>();
    if (client == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final query = <String, String>{
        if (siteId.isNotEmpty) 'siteId': siteId,
        'status': 'ACTIVE',
      };
      final res = await client.get('/employees', queryParameters: query);
      final decoded = jsonDecode(res.body);
      final rawList = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic>
                ? (decoded['items'] ??
                      decoded['employees'] ??
                      decoded['data'] ??
                      const <dynamic>[])
                : const <dynamic>[]);
      if (rawList is List) {
        final allowedIds = widget.hazard.audienceEmployeeIds;
        for (final item in rawList.whereType<Map<String, dynamic>>()) {
          final id = (item['id'] ?? item['employeeId'] ?? '').toString();
          if (_audienceMode == 'EMPLOYEES' &&
              allowedIds.isNotEmpty &&
              !allowedIds.contains(id)) {
            continue;
          }
          final name =
              (item['displayName'] ??
                      item['name'] ??
                      item['employeeCode'] ??
                      id)
                  .toString();
          final role =
              (item['designation'] ?? item['roleName'] ?? item['role'] ?? '')
                  .toString();
          if (id.isNotEmpty) {
            _employees.add({'id': id, 'name': name, 'role': role});
          }
        }
      }
      _preselectFirst();
    } catch (_) {
      // Fallback to manual employee UUID entry
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _preselectFirst() {
    if (_selectedEmployeeId == null && _employees.isNotEmpty) {
      _selectedEmployeeId = _employees.first['id'];
      _manualIdController.text = _selectedEmployeeId!;
    }
  }

  void _submit() {
    final chosenId = (_selectedEmployeeId ?? _manualIdController.text).trim();
    if (chosenId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or enter an Employee ID.')),
      );
      return;
    }
    final match = _employees.where((e) => e['id'] == chosenId).firstOrNull;
    widget.onAssign({
      'engineerId': chosenId,
      'engineerName': match?['name'] ?? chosenId,
    });
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final sheetTitle = switch (_audienceMode) {
      'DEPARTMENT' =>
        _departmentTitle != null
            ? 'Assign (${_departmentTitle!})'
            : 'Assign Department Member',
      'EMPLOYEES' => 'Assign Selected Employee',
      _ => SafetyHazardStrings.assignSiteEngineer,
    };

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(
                  _audienceMode == 'DEPARTMENT'
                      ? Icons.apartment_rounded
                      : Icons.person_add_alt_1_rounded,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sheetTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Audience: $_audienceMode',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_audienceMode == 'DEPARTMENT')
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.08,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.25,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.apartment_rounded,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _departmentTitle != null
                                  ? 'Department: $_departmentTitle'
                                  : 'Department ID: ${widget.hazard.audienceDepartmentId ?? '-'}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_employees.isEmpty) ...[
                    TextField(
                      controller: _manualIdController,
                      onChanged: (val) {
                        setState(() => _selectedEmployeeId = val.trim());
                      },
                      decoration: const InputDecoration(
                        labelText: 'Employee ID (UUID)',
                        hintText: 'Paste responder employee UUID',
                        prefixIcon: Icon(Icons.badge_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'No eligible members loaded. Enter the target responder Employee UUID above.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ] else
                    ..._employees.map((emp) {
                      final isSelected = _selectedEmployeeId == emp['id'];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        color: isSelected
                            ? theme.colorScheme.primary.withValues(alpha: 0.08)
                            : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.primary
                                .withValues(alpha: 0.15),
                            child: Text(
                              emp['name']!.isNotEmpty
                                  ? emp['name']![0].toUpperCase()
                                  : 'E',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            emp['name']!,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: emp['role']!.isNotEmpty
                              ? Text(
                                  emp['role']!,
                                  style: const TextStyle(fontSize: 12),
                                )
                              : null,
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: theme.colorScheme.primary,
                                )
                              : const Icon(
                                  Icons.circle_outlined,
                                  color: Colors.grey,
                                ),
                          onTap: () {
                            setState(() {
                              _selectedEmployeeId = emp['id'];
                              _manualIdController.text = emp['id']!;
                            });
                          },
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: AppButton(
              text: SafetyHazardStrings.assign,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }
}
