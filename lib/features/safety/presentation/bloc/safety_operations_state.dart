import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety/domain/models/ppe_and_permit_models.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_incident.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_inspection.dart';

enum SafetyOperationsStatus { initial, loading, success, failure }

class SafetyOperationsState extends Equatable {
  final SafetyOperationsStatus status;
  final List<SafetyIncident> incidents;
  final List<SafetyInspection> inspections;
  final List<PpeItem> ppeItems;
  final List<PpeIssuanceRecord> ppeIssuances;
  final List<PermitToWork> permits;
  final String? successMessage;
  final String? errorMessage;
  final String? incidentsNextCursor;
  final bool isLoadingMoreIncidents;
  final String? incidentSiteFilter;
  final String? incidentProjectFilter;
  final String? incidentTypeFilter;
  final String? incidentStatusFilter;
  final String? incidentSeverityFilter;

  const SafetyOperationsState({
    this.status = SafetyOperationsStatus.initial,
    this.incidents = const [],
    this.inspections = const [],
    this.ppeItems = const [],
    this.ppeIssuances = const [],
    this.permits = const [],
    this.successMessage,
    this.errorMessage,
    this.incidentsNextCursor,
    this.isLoadingMoreIncidents = false,
    this.incidentSiteFilter,
    this.incidentProjectFilter,
    this.incidentTypeFilter,
    this.incidentStatusFilter,
    this.incidentSeverityFilter,
  });

  bool get hasMoreIncidents =>
      incidentsNextCursor != null && incidentsNextCursor!.isNotEmpty;

  int get openIncidentsCount =>
      incidents.where((i) => i.closureStatus != IncidentClosureStatus.closed).length;
  int get nearMissCount =>
      incidents.where((i) => i.type == IncidentType.nearMiss).length;
  int get injuryCount =>
      incidents.where((i) => i.isInjuryInvolved).length;

  int get inspectionsDueToday => inspections.length;
  int get failedInspectionsCount =>
      inspections.where((i) => i.status == InspectionStatus.failed).length;

  int get activePermitsCount =>
      permits.where((p) => p.status == PermitStatus.approved).length;
  int get pendingPermitsCount =>
      permits.where((p) => p.status == PermitStatus.requested).length;

  SafetyOperationsState copyWith({
    SafetyOperationsStatus? status,
    List<SafetyIncident>? incidents,
    List<SafetyInspection>? inspections,
    List<PpeItem>? ppeItems,
    List<PpeIssuanceRecord>? ppeIssuances,
    List<PermitToWork>? permits,
    String? successMessage,
    String? errorMessage,
    String? incidentsNextCursor,
    bool clearIncidentsNextCursor = false,
    bool? isLoadingMoreIncidents,
    String? incidentSiteFilter,
    String? incidentProjectFilter,
    String? incidentTypeFilter,
    String? incidentStatusFilter,
    String? incidentSeverityFilter,
  }) {
    return SafetyOperationsState(
      status: status ?? this.status,
      incidents: incidents ?? this.incidents,
      inspections: inspections ?? this.inspections,
      ppeItems: ppeItems ?? this.ppeItems,
      ppeIssuances: ppeIssuances ?? this.ppeIssuances,
      permits: permits ?? this.permits,
      successMessage: successMessage,
      errorMessage: errorMessage,
      incidentsNextCursor: clearIncidentsNextCursor
          ? null
          : (incidentsNextCursor ?? this.incidentsNextCursor),
      isLoadingMoreIncidents:
          isLoadingMoreIncidents ?? this.isLoadingMoreIncidents,
      incidentSiteFilter: incidentSiteFilter ?? this.incidentSiteFilter,
      incidentProjectFilter:
          incidentProjectFilter ?? this.incidentProjectFilter,
      incidentTypeFilter: incidentTypeFilter ?? this.incidentTypeFilter,
      incidentStatusFilter: incidentStatusFilter ?? this.incidentStatusFilter,
      incidentSeverityFilter:
          incidentSeverityFilter ?? this.incidentSeverityFilter,
    );
  }

  @override
  List<Object?> get props => [
        status,
        incidents,
        inspections,
        ppeItems,
        ppeIssuances,
        permits,
        successMessage,
        errorMessage,
        incidentsNextCursor,
        isLoadingMoreIncidents,
        incidentSiteFilter,
        incidentProjectFilter,
        incidentTypeFilter,
        incidentStatusFilter,
        incidentSeverityFilter,
      ];
}
