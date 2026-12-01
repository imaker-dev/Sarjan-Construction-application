import 'package:sarjan_construction/features/safety/domain/models/ppe_and_permit_models.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_incident.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_inspection.dart';

abstract class SafetyRepository {

  Future<List<SafetyIncident>> getIncidents();
  Future<void> reportIncident(SafetyIncident incident);
  Future<void> updateInvestigation({
    required String incidentId,
    required String owner,
    required String rootCause,
    required String contributingFactors,
    required String correctiveActions,
  });
  Future<void> closeIncident({
    required String incidentId,
    required String closedBy,
    required String remarks,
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
