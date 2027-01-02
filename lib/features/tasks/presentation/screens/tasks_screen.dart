import 'package:sarjan_construction/features/tasks/presentation/constants/tasks_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/tasks/domain/models/safety_task.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_bloc.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_event.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_state.dart';
import 'package:sarjan_construction/features/tasks/presentation/screens/action_details_screen.dart';
import 'package:sarjan_construction/features/tasks/presentation/screens/create_task_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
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
              AppStrings.tasksAndActionsTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              '${AppStrings.screenIdSafety036} • Corrective & Preventive Action System',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: TasksStrings.filterActions,
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () => _showFilterSheet(context),
          ),
          IconButton(
            tooltip: TasksStrings.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              context.read<TasksBloc>().add(const LoadTasksEvent());
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: theme.colorScheme.primary,
          indicatorColor: theme.colorScheme.primary,
          tabs: const [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined, size: 16),
                  SizedBox(width: 6),
                  Text(AppStrings.taskInboxTitle),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_outlined, size: 16),
                  SizedBox(width: 6),
                  Text(AppStrings.approvalInboxTitle),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.format_list_bulleted_rounded, size: 16),
                  SizedBox(width: 6),
                  Text(AppStrings.actionRegisterTitle),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'create_safety_task_fab',
        onPressed: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (ctx) => const CreateTaskScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add_task_rounded),
        label: const Text(TasksStrings.btnNewAction),
      ),
      body: BlocConsumer<TasksBloc, TasksState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: AppPalette.success,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.read<TasksBloc>().add(const ClearTasksMessagesEvent());
          }
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppPalette.danger,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.read<TasksBloc>().add(const ClearTasksMessagesEvent());
          }
        },
        builder: (context, state) {
          if (state.status == TasksStatus.loading && state.allTasks.isEmpty) {
            return const AppShimmerList(itemCount: 6, showAvatar: false, lines: 3);
          }

          final myTasks = state.tasks
              .where((t) =>
                  t.status == TaskStatus.open ||
                  t.status == TaskStatus.inProgress ||
                  t.status == TaskStatus.overdue)
              .toList();

          final approvalTasks = state.tasks
              .where((t) => t.status == TaskStatus.submitted)
              .toList();

          final allRegisterTasks = state.tasks;

          return Column(
            children: [
              _buildTopKPIBar(context, state, theme, isDark),
              _buildSearchBar(context, theme, isDark),
              _buildActiveFilterChips(context, state, theme),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildTaskList(
                      context,
                      myTasks,
                      theme,
                      isDark,
                      emptyTitle: 'No Pending Assigned Tasks',
                      emptySubtitle: 'All assigned tasks are completed or under verification.',
                    ),
                    _buildTaskList(
                      context,
                      approvalTasks,
                      theme,
                      isDark,
                      emptyTitle: 'No Actions Awaiting Approval',
                      emptySubtitle: 'No submitted corrective actions pending safety sign-off.',
                    ),
                    _buildTaskList(
                      context,
                      allRegisterTasks,
                      theme,
                      isDark,
                      emptyTitle: 'No Safety Actions Found',
                      emptySubtitle: 'Try adjusting your search query or active filters.',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopKPIBar(BuildContext context, TasksState state, ThemeData theme, bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: SizeUtil.getDynamicSpacing(context, 16),
        vertical: SizeUtil.getDynamicSpacing(context, 10),
      ),
      color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
      child: Row(
        children: [
          _buildKPICell(context, theme, TasksStrings.total, state.totalCount.toString(), Colors.blue),
          _buildKPICell(context, theme, TasksStrings.open, state.openCount.toString(), Colors.amber),
          _buildKPICell(context, theme, TasksStrings.pendingSignOff, state.submittedCount.toString(), Colors.teal),
          _buildKPICell(context, theme, TasksStrings.overdue, state.overdueCount.toString(), AppPalette.danger),
        ],
      ),
    );
  }

  Widget _buildKPICell(BuildContext context, ThemeData theme, String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 10,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, ThemeData theme, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: SizeUtil.getDynamicSpacing(context, 16),
        vertical: SizeUtil.getDynamicSpacing(context, 8),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          context.read<TasksBloc>().add(SearchTasksEvent(val));
        },
        decoration: InputDecoration(
          hintText: TasksStrings.searchActionsByTitleIdAssigneeRef,
          hintStyle: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant),
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    context.read<TasksBloc>().add(const SearchTasksEvent(''));
                  },
                )
              : null,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          filled: true,
          fillColor: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveFilterChips(BuildContext context, TasksState state, ThemeData theme) {
    final hasPriority = state.selectedPriority != null;
    final hasStatus = state.selectedStatus != null;
    final hasSourceType = state.selectedSourceType != null;

    if (!hasPriority && !hasStatus && !hasSourceType) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(
        horizontal: SizeUtil.getDynamicSpacing(context, 16),
        vertical: 4,
      ),
      child: Row(
        children: [
          if (hasPriority)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Chip(
                label: Text('Priority: ${state.selectedPriority!.label}', style: const TextStyle(fontSize: 11)),
                onDeleted: () {
                  context.read<TasksBloc>().add(
                        FilterTasksEvent(
                          status: state.selectedStatus,
                          sourceType: state.selectedSourceType,
                        ),
                      );
                },
              ),
            ),
          if (hasStatus)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Chip(
                label: Text('Status: ${state.selectedStatus!.label}', style: const TextStyle(fontSize: 11)),
                onDeleted: () {
                  context.read<TasksBloc>().add(
                        FilterTasksEvent(
                          priority: state.selectedPriority,
                          sourceType: state.selectedSourceType,
                        ),
                      );
                },
              ),
            ),
          if (hasSourceType)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Chip(
                label: Text('Source: ${state.selectedSourceType!.label}', style: const TextStyle(fontSize: 11)),
                onDeleted: () {
                  context.read<TasksBloc>().add(
                        FilterTasksEvent(
                          priority: state.selectedPriority,
                          status: state.selectedStatus,
                        ),
                      );
                },
              ),
            ),
          ActionChip(
            label: const Text(TasksStrings.btnClearAll, style: TextStyle(fontSize: 11)),
            onPressed: () {
              context.read<TasksBloc>().add(const FilterTasksEvent());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(
    BuildContext context,
    List<SafetyTask> tasks,
    ThemeData theme,
    bool isDark, {
    required String emptyTitle,
    required String emptySubtitle,
  }) {
    if (tasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline_rounded, size: 54, color: theme.colorScheme.primary.withValues(alpha: 0.5)),
              const SizedBox(height: 12),
              Text(
                emptyTitle,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                emptySubtitle,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: SizeUtil.getDynamicSpacing(context, 16),
        vertical: 8,
      ),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return _buildTaskCard(context, task, theme, isDark);
      },
    );
  }

  Widget _buildTaskCard(BuildContext context, SafetyTask task, ThemeData theme, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: task.isOverdue
              ? AppPalette.danger.withValues(alpha: 0.45)
              : theme.colorScheme.outlineVariant
                  .withValues(alpha: isDark ? 0.45 : 0.6),
          width: task.isOverdue ? 1.3 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.14 : 0.025),
            blurRadius: 6,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (ctx) => ActionDetailsScreen(taskId: task.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: task.sourceType.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(task.sourceType.icon, size: 12, color: task.sourceType.color),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              task.sourceType.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: task.sourceType.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: task.priority.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      task.priority.label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: task.priority.color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.id,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          task.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                task.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              const Divider(height: 18),
              Row(
                children: [
                  const Icon(Icons.person_outline_rounded, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '${task.assignedPerson} (${task.assignedDepartment})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: task.isOverdue
                          ? AppPalette.danger.withValues(alpha: 0.15)
                          : theme.colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 11,
                          color: task.isOverdue ? AppPalette.danger : theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          task.targetDate,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: task.isOverdue ? AppPalette.danger : theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: task.status.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(radius: 3, backgroundColor: task.status.color),
                        const SizedBox(width: 5),
                        Text(
                          task.status.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: task.status.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.grey),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    AppBottomSheet.show<void>(
      context,
      builder: (ctx) {
        return BlocBuilder<TasksBloc, TasksState>(
          builder: (context, state) {
            return SafeArea(
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
                ),
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.filter_list_rounded),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              TasksStrings.filterActions,
                              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              context.read<TasksBloc>().add(const FilterTasksEvent());
                              Navigator.of(ctx).pop();
                            },
                            child: const Text(TasksStrings.resetLabel),
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 8),
                      const Text(TasksStrings.priorityLabel, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: TaskPriority.values.map((p) {
                          final isSelected = state.selectedPriority == p;
                          return ChoiceChip(
                            label: Text(p.label, style: const TextStyle(fontSize: 12)),
                            selected: isSelected,
                            selectedColor: p.color.withValues(alpha: 0.2),
                            onSelected: (selected) {
                              context.read<TasksBloc>().add(
                                    FilterTasksEvent(
                                      priority: selected ? p : null,
                                      status: state.selectedStatus,
                                      sourceType: state.selectedSourceType,
                                    ),
                                  );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text(TasksStrings.originatingSource, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: TaskSourceType.values.map((s) {
                          final isSelected = state.selectedSourceType == s;
                          return ChoiceChip(
                            label: Text(s.label, style: const TextStyle(fontSize: 12)),
                            selected: isSelected,
                            onSelected: (selected) {
                              context.read<TasksBloc>().add(
                                    FilterTasksEvent(
                                      priority: state.selectedPriority,
                                      status: state.selectedStatus,
                                      sourceType: selected ? s : null,
                                    ),
                                  );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text(TasksStrings.statusLabel, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: TaskStatus.values.map((st) {
                          final isSelected = state.selectedStatus == st;
                          return ChoiceChip(
                            label: Text(st.label, style: const TextStyle(fontSize: 12)),
                            selected: isSelected,
                            onSelected: (selected) {
                              context.read<TasksBloc>().add(
                                    FilterTasksEvent(
                                      priority: state.selectedPriority,
                                      status: selected ? st : null,
                                      sourceType: state.selectedSourceType,
                                    ),
                                  );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text(TasksStrings.btnApplyFilter),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
