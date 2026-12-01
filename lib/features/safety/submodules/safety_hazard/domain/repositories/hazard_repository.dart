import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard_filter.dart';

abstract class HazardRepository {
  Future<List<Hazard>> getHazards({HazardFilter? filter});
  Future<Hazard?> getHazardById(String id);
  Future<Hazard> reportHazard(Hazard hazard);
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
}
