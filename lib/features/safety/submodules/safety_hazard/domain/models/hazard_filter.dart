import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard.dart';

class HazardFilter extends Equatable {
  final HazardSeverity? severity;
  final HazardCategory? category;
  final HazardWorkflowStatus? status;
  final String? site;
  final String? workArea;
  final String? assignedEngineer;
  final bool? isOverdueOnly;
  final String searchQuery;

  const HazardFilter({
    this.severity,
    this.category,
    this.status,
    this.site,
    this.workArea,
    this.assignedEngineer,
    this.isOverdueOnly,
    this.searchQuery = '',
  });

  bool get hasActiveFilters =>
      severity != null ||
      category != null ||
      status != null ||
      (site != null && site != 'All') ||
      (workArea != null && workArea != 'All') ||
      (assignedEngineer != null && assignedEngineer != 'All') ||
      (isOverdueOnly != null && isOverdueOnly == true) ||
      searchQuery.trim().isNotEmpty;

  HazardFilter copyWith({
    HazardSeverity? severity,
    HazardCategory? category,
    HazardWorkflowStatus? status,
    String? site,
    String? workArea,
    String? assignedEngineer,
    bool? isOverdueOnly,
    String? searchQuery,
    bool clearSeverity = false,
    bool clearCategory = false,
    bool clearStatus = false,
    bool clearSite = false,
    bool clearWorkArea = false,
    bool clearAssignedEngineer = false,
    bool clearOverdueOnly = false,
  }) {
    return HazardFilter(
      severity: clearSeverity ? null : (severity ?? this.severity),
      category: clearCategory ? null : (category ?? this.category),
      status: clearStatus ? null : (status ?? this.status),
      site: clearSite ? null : (site ?? this.site),
      workArea: clearWorkArea ? null : (workArea ?? this.workArea),
      assignedEngineer: clearAssignedEngineer
          ? null
          : (assignedEngineer ?? this.assignedEngineer),
      isOverdueOnly: clearOverdueOnly
          ? null
          : (isOverdueOnly ?? this.isOverdueOnly),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  static const HazardFilter empty = HazardFilter();

  @override
  List<Object?> get props => [
        severity,
        category,
        status,
        site,
        workArea,
        assignedEngineer,
        isOverdueOnly,
        searchQuery,
      ];
}
