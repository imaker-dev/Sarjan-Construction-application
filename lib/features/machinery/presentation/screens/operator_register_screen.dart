import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_form_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class OperatorRegisterScreen extends StatefulWidget {
  const OperatorRegisterScreen({super.key});

  @override
  State<OperatorRegisterScreen> createState() => _OperatorRegisterScreenState();
}

class _OperatorRegisterScreenState extends State<OperatorRegisterScreen> {
  final _repo = ServiceLocator.instance.get<MachineryOperatorRepository>();
  final _searchController = TextEditingController();

  bool _loading = true;
  String? _error;
  String? _selectedEligibility;
  bool _managedOnly = false;
  List<MachineryOperatorRecord> _items = const [];

  @override
  void initState() {
    super.initState();
    _loadOperators();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOperators() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await _repo.listOperators(
      q: _searchController.text.trim(),
      eligibility: _selectedEligibility,
      workerClass: _managedOnly ? 'MANAGED_WORKER' : null,
      limit: 50,
    );
    if (!mounted) return;
    res.fold(
      (failure) => setState(() {
        _loading = false;
        _error = failure.message;
      }),
      (page) => setState(() {
        _loading = false;
        _items = page.items;
      }),
    );
  }

  Future<void> _openCreateOperator() async {
    final created = await Navigator.push<MachineryOperatorRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => const MachineryOperatorFormScreen(),
      ),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Operator ${created.displayName} registered'),
          backgroundColor: AppPalette.success,
        ),
      );
      await _loadOperators();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Machinery Operators',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _loadOperators,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateOperator,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Operator'),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.w(4),
              10,
              context.w(4),
              8,
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _loadOperators(),
                  decoration: InputDecoration(
                    hintText: 'Search operator by name or code...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              _loadOperators();
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final entry in const [
                        (null, 'All'),
                        ('ACTIVE', 'Active'),
                        ('INACTIVE', 'Inactive'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(
                              entry.$2,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _selectedEligibility == entry.$1
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: _selectedEligibility == entry.$1
                                    ? primary
                                    : null,
                              ),
                            ),
                            selected: _selectedEligibility == entry.$1,
                            showCheckmark: false,
                            selectedColor: primary.withValues(alpha: 0.12),
                            side: BorderSide(
                              color: _selectedEligibility == entry.$1
                                  ? primary
                                  : theme.colorScheme.outline
                                      .withValues(alpha: 0.25),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            onSelected: (_) {
                              setState(() => _selectedEligibility = entry.$1);
                              _loadOperators();
                            },
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            'Managed Only',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: _managedOnly
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: _managedOnly ? primary : null,
                            ),
                          ),
                          selected: _managedOnly,
                          showCheckmark: false,
                          selectedColor: primary.withValues(alpha: 0.12),
                          side: BorderSide(
                            color: _managedOnly
                                ? primary
                                : theme.colorScheme.outline
                                    .withValues(alpha: 0.25),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          onSelected: (selected) {
                            setState(() => _managedOnly = selected);
                            _loadOperators();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading && _items.isEmpty
                ? const AppShimmerList(itemCount: 6, showAvatar: true, lines: 2)
                : _items.isEmpty
                    ? RefreshIndicator(
                        onRefresh: _loadOperators,
                        child: ListView(
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.5,
                              child: Center(
                                child: CommonEmptyState(
                                  icon: Icons.badge_outlined,
                                  title: 'No Operators Found',
                                  message: _error ??
                                      'Tap + Add Operator to register a machinery operator.',
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadOperators,
                        child: ListView.separated(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.w(4),
                            vertical: 12,
                          ),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final op = _items[idx];
                            final isActive = op.eligibility ==
                                OperatorEligibilityStatus.active;
                            final badgeColor = isActive
                                ? AppPalette.success
                                : AppPalette.danger;
                            return Material(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () async {
                                  await Navigator.push<void>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          MachineryOperatorDetailScreen(
                                        employeeId: op.employeeId,
                                        initialOperator: op,
                                      ),
                                    ),
                                  );
                                  if (mounted) await _loadOperators();
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: primary.withValues(
                                        alpha: isDark ? 0.35 : 0.25,
                                      ),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      MachineryImageThumbnail(
                                        imagePath: op.profilePhotoUrl ?? '',
                                        width: 52,
                                        height: 52,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    op.displayName,
                                                    style: const TextStyle(
                                                      fontSize: 14.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: badgeColor
                                                        .withValues(
                                                      alpha: 0.12,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      10,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    op.eligibility.label,
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: badgeColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            if (op.employeeCode != null ||
                                                op.designation != null)
                                              Text(
                                                [
                                                  if (op.employeeCode != null)
                                                    op.employeeCode!,
                                                  if (op.designation != null)
                                                    op.designation!,
                                                ].join(' • '),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            if (op.experienceStartDate !=
                                                    null &&
                                                op.experienceStartDate!
                                                    .isNotEmpty)
                                              Text(
                                                'Experience since ${op.experienceStartDate!.split('T').first}',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            if (op.sourceKind != null ||
                                                op.currentEngagement != null ||
                                                op.suspendedSiteIds.isNotEmpty)
                                              Padding(
                                                padding:
                                                    const EdgeInsets.only(top: 6),
                                                child: Wrap(
                                                  spacing: 6,
                                                  runSpacing: 4,
                                                  children: [
                                                    if (op.sourceKind != null &&
                                                        op.sourceKind!
                                                            .isNotEmpty)
                                                      _infoChip(
                                                        OperatorSourceKind
                                                                .fromApi(
                                                              op.sourceKind,
                                                            ).label,
                                                        Colors.teal,
                                                      ),
                                                    if (op.currentEngagement
                                                                ?.contractorCode !=
                                                            null ||
                                                        op.currentEngagement
                                                                ?.siteCode !=
                                                            null)
                                                      _infoChip(
                                                        [
                                                          if (op
                                                                  .currentEngagement
                                                                  ?.contractorCode !=
                                                              null)
                                                            op.currentEngagement!
                                                                .contractorCode!,
                                                          if (op
                                                                  .currentEngagement
                                                                  ?.siteCode !=
                                                              null)
                                                            op.currentEngagement!
                                                                .siteCode!,
                                                        ].join(' • '),
                                                        primary,
                                                      ),
                                                    if (op.suspendedSiteIds
                                                        .isNotEmpty)
                                                      _infoChip(
                                                        'Suspended (${op.suspendedSiteIds.length})',
                                                        Colors.deepOrange,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
