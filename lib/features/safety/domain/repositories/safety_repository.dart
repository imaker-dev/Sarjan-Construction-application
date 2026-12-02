import 'package:sarjan_construction/features/safety/domain/models/ppe_and_permit_models.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_incident.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_inspection.dart';

abstract class SafetyRepository {

  Future<({List<SafetyIncident> items, String? nextCursor})> listIncidents({
    String? siteId,
    String? projectId,
    String? type,
    String? status,
    String? severity,
    String? cursor,
    int limit = 50,
  });
  Future<List<SafetyIncident>> getIncidents();
  Future<SafetyIncident> getIncidentDetail(String id);
  Future<SafetyIncident> reportIncident(
    SafetyIncident incident, {
    String? idempotencyKey,
  });
  Future<SafetyIncident> investigateIncident({
    required String incidentId,
    required String rootCause,
    required String immediateAction,
    required int expectedVersion,
  });
  Future<void> updateInvestigation({
    required String incidentId,
    required String owner,
    required String rootCause,
    required String contributingFactors,
    required String correctiveActions,
  });
  Future<SafetyIncident> reviewIncident({
    required String incidentId,
    required String reviewNotes,
    required int expectedVersion,
  });
  Future<SafetyIncident> closeIncident({
    required String incidentId,
    required String closedBy,
    required String remarks,
    int? expectedVersion,
  });

  Future<List<SafetyInspection>> getInspections();
  Future<void> submitInspection(SafetyInspection inspection);

  Future<List<PpeItem>> getPpeInventory();
  Future<List<PpeIssuanceRecord>> getPpeIssuances();
  Future<void> issuePpe(PpeIssuanceRecord record);
  Future<List<PermitToWork>> getPermits();
  Future<void> createPermit(PermitToWork permit);
  Future<void> reviewPermit({
    required String permitId,
    required bool isApproved,
    required String reviewerName,
    required String remarks,
  });
}
