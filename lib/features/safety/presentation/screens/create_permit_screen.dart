import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/safety/domain/models/ppe_and_permit_models.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_bloc.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';

class CreatePermitScreen extends StatefulWidget {
  const CreatePermitScreen({super.key});

  @override
  State<CreatePermitScreen> createState() => _CreatePermitScreenState();
}

class _CreatePermitScreenState extends State<CreatePermitScreen> {
  final _formKey = GlobalKey<FormState>();

  PermitType _selectedType = PermitType.hotWork;
  final _titleController = TextEditingController();
  final _siteController = TextEditingController(text: SafetyStrings.skylineHeights);
  final _workAreaController = TextEditingController();
  final _contractorController = TextEditingController();
  final _supervisorController = TextEditingController();
  final _plannedStartController = TextEditingController(
      text: SafetyStrings.today0830Am);
  final _plannedEndController = TextEditingController(
      text: SafetyStrings.today0530Pm);

  final Map<PermitType, List<String>> _defaultControlsMap = {
    PermitType.hotWork: [
      'Fire extinguisher (CO2 / DCP) readily available on site',
      'Fire blanket placed below cutting/welding area',
      'Combustible materials cleared within 10m radius',
      'Gas cylinder upright with flashback arrestors fitted',
      'Spark containment barrier installed',
    ],
    PermitType.workAtHeight: [
      'Full body harness with dual shock-absorbing lanyards anchored',
      'Safety netting installed below working level',
      'Scaffold structure green-tagged & inspected within 7 days',
      'Edge barricades, toe-boards, and warning flags in place',
      'Tool tethering lanyards mandatory for all handheld tools',
    ],
    PermitType.confinedSpace: [
      'Continuous multi-gas detector (O2, LEL, CO, H2S) calibrated',
      'Forced mechanical air ventilation operating prior to & during entry',
      'Trained standby safety watcher posted at manhole entrance',
      'Tripod rescue winch, harness and emergency air pack deployed',
    ],
    PermitType.electrical: [
      'LOTO (Lockout / Tagout) verified and padlock applied',
      'Circuit dead verification test completed by authorized electrician',
      'Class 0/1 insulated gloves & 1000V rated tools checked',
      'Arc flash protective visor and clothing worn',
    ],
    PermitType.excavation: [
      'Trench shoring / benching installed for depth > 1.5m',
      'Safe egress ladders placed every 7.5 meters along trench',
      'Underground utility clearances (pipe, cable) checked & signed',
      'Heavy plant & vehicles kept at least 2m back from trench edge',
    ],
  };

  late Set<String> _selectedControls;

  @override
  void initState() {
    super.initState();
    _selectedControls = Set.from(_defaultControlsMap[_selectedType] ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _siteController.dispose();
    _workAreaController.dispose();
    _contractorController.dispose();
    _supervisorController.dispose();
    _plannedStartController.dispose();
    _plannedEndController.dispose();
    super.dispose();
  }

  void _onTypeChanged(PermitType newType) {
    setState(() {
      _selectedType = newType;
      _selectedControls = Set.from(_defaultControlsMap[newType] ?? []);
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedControls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(SafetyStrings.pleaseSelectAtLeastOneRequiredSafetyCont),
          backgroundColor: AppPalette.warning,
        ),
      );
      return;
    }

    final currentUser = context.read<AuthBloc>().state.user;
    final userName = currentUser != null && currentUser.name.isNotEmpty
        ? currentUser.name
        : 'Authorized Personnel';

    final permitId = 'PTW-${DateTime.now().millisecondsSinceEpoch % 100000}';
    final newPermit = PermitToWork(
      id: permitId,
      type: _selectedType,
      title: _titleController.text.trim(),
      site: _siteController.text.trim(),
      workArea: _workAreaController.text.trim(),
      contractor: _contractorController.text.trim(),
      responsibleSupervisor: _supervisorController.text.trim(),
      plannedStart: _plannedStartController.text.trim(),
      plannedEnd: _plannedEndController.text.trim(),
      status: PermitStatus.requested,
      requiredControls: _selectedControls.toList(),
      requestedBy: userName,
    );

    context.read<SafetyOperationsBloc>().add(CreatePermitEvent(newPermit));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Permit $permitId submitted for approval.'),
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
              AppStrings.createPermitTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              '${AppStrings.screenIdSafety041} • Permit to Work System',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(SizeUtil.scale(16, context)),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _selectedType.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedType.color.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(_selectedType.icon, color: _selectedType.color, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              SafetyStrings.highRiskWorkAuthorisation,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _selectedType.color,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              SafetyStrings.permitMustBeVerifiedAndApprovedByTheSafe,
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  SafetyStrings.selectPermitType,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: PermitType.values.map((type) {
                    final isSel = _selectedType == type;
                    return ChoiceChip(
                      selected: isSel,
                      onSelected: (_) => _onTypeChanged(type),
                      avatar: Icon(
                        type.icon,
                        size: 16,
                        color: isSel ? Colors.white : type.color,
                      ),
                      label: Text(
                        type.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                          color: isSel ? Colors.white : null,
                        ),
                      ),
                      selectedColor: type.color,
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                const Text(
                  SafetyStrings.workDescriptionActivityTitle,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _titleController,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please specify the activity description'
                      : null,
                  decoration: InputDecoration(
                    hintText: SafetyStrings.eGHeavyColumnRebarWeldingFlameCutting,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            SafetyStrings.siteLocation,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _siteController,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                            decoration: InputDecoration(
                              hintText: SafetyStrings.skylineHeights,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            SafetyStrings.specificWorkArea,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _workAreaController,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                            decoration: InputDecoration(
                              hintText: SafetyStrings.towerBFloor14,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            SafetyStrings.contractorAgency,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _contractorController,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                            decoration: InputDecoration(
                              hintText: SafetyStrings.shreeSaiStructuralWorks,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            SafetyStrings.siteSupervisor,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _supervisorController,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                            decoration: InputDecoration(
                              hintText: SafetyStrings.pravinSolanki,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            SafetyStrings.plannedStart,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _plannedStartController,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.schedule_rounded, size: 18),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            SafetyStrings.plannedExpiry,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _plannedEndController,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.timer_off_outlined, size: 18),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                Row(
                  children: [
                    Icon(Icons.fact_check_outlined, size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    const Text(
                      SafetyStrings.mandatorySafetyControlsPrecautions,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  SafetyStrings.selectAllSafetyControlMeasuresInPlaceFor,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 10),

                ...(_defaultControlsMap[_selectedType] ?? []).map((control) {
                  final isChecked = _selectedControls.contains(control);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isChecked
                          ? _selectedType.color.withValues(alpha: 0.08)
                          : (isDark ? Colors.grey.shade900 : Colors.grey.shade50),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isChecked
                            ? _selectedType.color.withValues(alpha: 0.4)
                            : (isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                      ),
                    ),
                    child: CheckboxListTile(
                      value: isChecked,
                      dense: true,
                      activeColor: _selectedType.color,
                      title: Text(
                        control,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isChecked ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedControls.add(control);
                          } else {
                            _selectedControls.remove(control);
                          }
                        });
                      },
                    ),
                  );
                }),

                const SizedBox(height: 24),

                AppButton(
                  text: SafetyStrings.submitPermitForSafetyApproval,
                  icon: Icons.send_rounded,
                  onPressed: _submit,
                  isFullWidth: true,
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
