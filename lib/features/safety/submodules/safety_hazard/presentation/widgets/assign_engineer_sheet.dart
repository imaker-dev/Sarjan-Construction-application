import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard.dart';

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
  final List<Map<String, String>> _engineers = [
    {
      'id': 'eng_001',
      'name': 'Kunal Dave',
      'role': 'Site Engineer - Structural & Height Safety',
      'specialty': 'Civil, Scaffolding, Edge Protection',
      'activeHazards': '2 Active',
    },
    {
      'id': 'eng_002',
      'name': 'Amit Sharma',
      'role': 'Site Engineer - MEP & Heavy Machinery',
      'specialty': 'Electrical, Plant, LOTO, Hoists',
      'activeHazards': '1 Active',
    },
    {
      'id': 'eng_003',
      'name': 'Rahul Verma',
      'role': 'Site Engineer - Infrastructure & Geotech',
      'specialty': 'Excavation, Trenching, Dewatering',
      'activeHazards': '3 Active',
    },
    {
      'id': 'eng_004',
      'name': 'Pooja Mehta',
      'role': 'Site Engineer - Finishing & QA/QC',
      'specialty': 'Housekeeping, PPE, Material Handling',
      'activeHazards': '0 Active',
    },
  ];

  late String _selectedEngineerId;

  @override
  void initState() {
    super.initState();
    _selectedEngineerId = widget.hazard.assignedEngineerId ?? 'eng_001';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [

          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.engineering_rounded,
                    color: Color(0xFF3B82F6),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        SafetyHazardStrings.assignSiteEngineer,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Ticket: ${widget.hazard.id} â€¢ ${widget.hazard.category.label}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),

          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _engineers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final eng = _engineers[index];
                final isSelected = eng['id'] == _selectedEngineerId;

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedEngineerId = eng['id']!;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF3B82F6).withValues(alpha: 0.1)
                          : (isDark
                              ? Colors.white.withValues(alpha: 0.03)
                              : Colors.grey.withValues(alpha: 0.05)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF3B82F6)
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color(0xFF3B82F6),
                          foregroundColor: Colors.white,
                          child: Text(
                            eng['name']![0],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    eng['name']!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      eng['activeHazards']!,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                eng['role']!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Specialty: ${eng['specialty']!}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Radio<String>(
                          value: eng['id']!,

                          groupValue: _selectedEngineerId,
                          activeColor: const Color(0xFF3B82F6),

                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedEngineerId = val);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? Colors.white10
                      : Colors.grey.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: AppButton(
              text: SafetyHazardStrings.confirmAssignment,
              backgroundColor: const Color(0xFF3B82F6),
              icon: Icons.check_circle_outline_rounded,
              onPressed: () {
                final chosen = _engineers
                    .firstWhere((e) => e['id'] == _selectedEngineerId);
                widget.onAssign({
                  'engineerId': chosen['id']!,
                  'engineerName': chosen['name']!,
                });
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}
