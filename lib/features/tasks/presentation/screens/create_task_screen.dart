import 'package:sarjan_construction/features/tasks/presentation/constants/tasks_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/tasks/domain/models/safety_task.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_bloc.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_event.dart';

class CreateTaskScreen extends StatefulWidget {
  final TaskSourceType? initialSourceType;
  final String? initialSourceRef;

  const CreateTaskScreen({
    super.key,
    this.initialSourceType,
    this.initialSourceRef,
  });

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _sourceRefController = TextEditingController();
  final _assignedPersonController = TextEditingController(text: TasksStrings.vikramPatel);
  final _assignedRoleController = TextEditingController(text: TasksStrings.siteEngineer);
  final _departmentController = TextEditingController(text: TasksStrings.civilStructural);

  late TaskSourceType _selectedSourceType;
  TaskPriority _selectedPriority = TaskPriority.high;
  TaskClassification _selectedClassification = TaskClassification.correctiveAction;
  DateTime _targetDate = DateTime.now().add(const Duration(days: 3));

  @override
  void initState() {
    super.initState();
    _selectedSourceType = widget.initialSourceType ?? TaskSourceType.hazard;
    if (widget.initialSourceRef != null) {
      _sourceRefController.text = widget.initialSourceRef!;
    } else {
      _sourceRefController.text = 'HAZ-2026-088';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _sourceRefController.dispose();
    _assignedPersonController.dispose();
    _assignedRoleController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _targetDate = picked;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final id = 'ACT-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final formattedDate =
        '${_targetDate.year}-${_targetDate.month.toString().padLeft(2, '0')}-${_targetDate.day.toString().padLeft(2, '0')}';

    final newTask = SafetyTask(
      id: id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      sourceType: _selectedSourceType,
      sourceReference: _sourceRefController.text.trim().isEmpty
          ? 'MANUAL-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}'
          : _sourceRefController.text.trim(),
      assignedPerson: _assignedPersonController.text.trim(),
      assignedPersonRole: _assignedRoleController.text.trim(),
      assignedDepartment: _departmentController.text.trim(),
      priority: _selectedPriority,
      classification: _selectedClassification,
      targetDate: formattedDate,
      status: TaskStatus.open,
      verificationStatus: TaskVerificationStatus.pending,
      auditTimeline: [
        'Created on ${DateTime.now().toString().split(' ')[0]} by Safety Officer (Initial Assignment)',
      ],
    );

    context.read<TasksBloc>().add(CreateTaskEvent(newTask));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Action $id registered successfully'),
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
        title: const Text(AppStrings.createActionTitle),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(SizeUtil.getDynamicSpacing(context, 16)),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCard(theme, isDark),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
                _buildSectionHeader(theme, TasksStrings.actionClassificationSource),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 10)),
                _buildClassificationSelector(theme),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                _buildSourceTypeSelector(theme),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                TextFormField(
                  controller: _sourceRefController,
                  decoration: InputDecoration(
                    labelText: TasksStrings.sourceReferenceId,
                    hintText: TasksStrings.eGHaz2026004Inc2026001,
                    prefixIcon: const Icon(Icons.link_rounded),
                    filled: true,
                    fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
                _buildSectionHeader(theme, TasksStrings.actionDetails),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 10)),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: TasksStrings.actionTitle,
                    hintText: TasksStrings.briefSummaryOfCorrectiveMeasure,
                    prefixIcon: const Icon(Icons.title_rounded),
                    filled: true,
                    fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Please enter a title' : null,
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: TasksStrings.detailedActionDescription,
                    hintText: TasksStrings.describeRootCauseSpecificRequirementsAndSt,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 40),
                      child: Icon(Icons.description_outlined),
                    ),
                    filled: true,
                    fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Please enter detailed action requirements' : null,
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
                _buildSectionHeader(theme, TasksStrings.priorityTargetDate),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 10)),
                _buildPrioritySelector(theme),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                InkWell(
                  onTap: _pickTargetDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.dividerColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                TasksStrings.targetCompletionDate,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_targetDate.year}-${_targetDate.month.toString().padLeft(2, '0')}-${_targetDate.day.toString().padLeft(2, '0')}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          TasksStrings.change,
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
                _buildSectionHeader(theme, TasksStrings.assignmentResponsibility),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 10)),
                TextFormField(
                  controller: _assignedPersonController,
                  decoration: InputDecoration(
                    labelText: TasksStrings.assignedResponsiblePerson,
                    hintText: TasksStrings.nameOfEngineerSupervisor,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    filled: true,
                    fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter assigned person' : null,
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _assignedRoleController,
                        decoration: InputDecoration(
                          labelText: TasksStrings.role,
                          hintText: TasksStrings.eGSiteEngineer,
                          filled: true,
                          fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _departmentController,
                        decoration: InputDecoration(
                          labelText: TasksStrings.department,
                          hintText: TasksStrings.eGCivil,
                          filled: true,
                          fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 30)),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.add_task_rounded),
                    label: const Text(
                      TasksStrings.dispatchRegisterAction,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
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

  Widget _buildHeaderCard(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.assignment_add,
              color: theme.colorScheme.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStrings.screenIdSafety036} • Corrective Action',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  TasksStrings.assignVerifiableSafetyTaskWithTargetClos,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildClassificationSelector(ThemeData theme) {
    return SegmentedButton<TaskClassification>(
      segments: const [
        ButtonSegment(
          value: TaskClassification.correctiveAction,
          label: Text(TasksStrings.correctiveCapa, style: TextStyle(fontSize: 12)),
          icon: Icon(Icons.build_circle_outlined, size: 16),
        ),
        ButtonSegment(
          value: TaskClassification.preventiveAction,
          label: Text(TasksStrings.preventive, style: TextStyle(fontSize: 12)),
          icon: Icon(Icons.shield_outlined, size: 16),
        ),
      ],
      selected: {_selectedClassification},
      onSelectionChanged: (set) {
        setState(() {
          _selectedClassification = set.first;
        });
      },
    );
  }

  Widget _buildSourceTypeSelector(ThemeData theme) {
    return DropdownButtonFormField<TaskSourceType>(
      initialValue: _selectedSourceType,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: TasksStrings.actionOriginatingFrom,
        prefixIcon: Icon(_selectedSourceType.icon, color: _selectedSourceType.color),
        filled: true,
        fillColor: theme.brightness == Brightness.dark ? AppPalette.darkBackground : AppPalette.grey100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: TaskSourceType.values.map((st) {
        return DropdownMenuItem(
          value: st,
          child: Row(
            children: [
              Icon(st.icon, color: st.color, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  st.label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) {
          setState(() {
            _selectedSourceType = val;
          });
        }
      },
    );
  }

  Widget _buildPrioritySelector(ThemeData theme) {
    return Row(
      children: TaskPriority.values.map((priority) {
        final isSelected = _selectedPriority == priority;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(
                priority.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : priority.color,
                ),
              ),
              selected: isSelected,
              selectedColor: priority.color,
              backgroundColor: priority.color.withValues(alpha: 0.1),
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedPriority = priority;
                  });
                }
              },
            ),
          ),
        );
      }).toList(),
    );
  }
}
