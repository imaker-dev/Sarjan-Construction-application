  import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard_filter.dart';

abstract class HazardRepository {
  Future<List<Hazard>> getHazards({
    HazardFilter? filter,
    String? siteId,
    String? projectId,
  });

  Future<({List<Hazard> items, String? nextCursor})> fetchHazards({
    HazardFilter? filter,
    String? siteId,
    String? projectId,
    String? cursor,
    int limit = 5,
  });

  Future<Hazard?> getHazardById(String id);

  Future<Hazard> reportHazard(Hazard hazard, {String? idempotencyKey});

  Future<Hazard> reviewHazard({
    required String hazardId,
    required String status,
    required String notes,
    required int expectedVersion,
  });

  Future<Hazard> closeHazard({
    required String hazardId,
    required String closureNotes,
    required int expectedVersion,
  });

  Future<Hazard> saveDraft(Hazard hazard);

  Future<Hazard> assignEngineer({
    required String hazardId,
    required String engineerName,
    required String engineerId,
    required String assignedBy,
    required String assignedByRole,
  });

  Future<Hazard> submitResolution({
    required HazardResolution resolution,
  });

  Future<Hazard> verifyResolution({
    required HazardVerification verification,
  });

  Future<Hazard> escalateHazard({
    required String hazardId,
    required String reason,
    required String escalatedBy,
    required String escalatedByRole,
  });

  Future<Hazard> requestMoreInfo({
    required String hazardId,
    required String query,
    required String requestedBy,
    required String requestedByRole,
  });

  Future<Hazard> returnToWork({
    required String hazardId,
    required String authorizedBy,
    required String authorizedByRole,
  });

  Future<Hazard> acceptHazard({
    required String hazardId,
    required int expectedVersion,
  });

  Future<Hazard> startProgress({
    required String hazardId,
    required String note,
    required int expectedVersion,
  });

  Future<Hazard> submitResolutionApi({
    required String hazardId,
    required String notes,
    required List<String> documentIds,
    required int expectedVersion,
  });

  Future<Hazard> verifyHazard({
    required String hazardId,
    required String decision,
    String? reason,
    String? notes,
    required int expectedVersion,
  });

  Future<Hazard> reopenHazard({
    required String hazardId,
    required String reason,
    required int expectedVersion,
  });

  Future<Hazard> updateHazard({
    required String hazardId,
    required Map<String, dynamic> payload,
  });

  Future<({List<HazardTimelineEvent> items, String? nextCursor})>
      fetchHazardsLifecycle({
    String? siteId,
    String? projectId,
    String? hazardId,
    String? eventType,
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  });

  Future<({List<HazardTimelineEvent> items, String? nextCursor})>
      fetchHazardLifecycleById(
    String hazardId, {
    String? siteId,
    String? projectId,
    String? eventType,
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  });
}
