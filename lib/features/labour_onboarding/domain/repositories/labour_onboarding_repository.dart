import 'dart:typed_data';

import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';

abstract class LabourOnboardingRepository {
  Future<List<LabourSiteOption>> listSites();

  Future<List<LabourDepartmentOption>> listEligibleDepartments(String siteId);

  Future<List<LabourRecord>> lookupLabours({
    String? displayName,
    String? contactPhone,
  });

  Future<({List<LabourRecord> items, String? nextCursor})> listLabours({
    String? siteId,
    String? projectId,
    String? status,
    String? skillCategory,
    String? contractorId,
    String? q,
    String? cursor,
    int limit = 50,
  });

  Future<LabourRecord> getLabourDetail(String id);

  Future<LabourRecord> registerLabour(RegisterLabourRequest request);

  Future<LabourRecord> updateLabourProfile(
    String id,
    Map<String, dynamic> payload,
  );

  Future<({List<LabourContractor> items, String? nextCursor})> listContractors({
    String status = 'ACTIVE',
    String? type,
    String? cursor,
    int limit = 50,
  });

  Future<LabourContractor> createContractor(CreateContractorRequest request);

  Future<LabourContractor> updateContractor(
    String id,
    Map<String, dynamic> payload,
  );

  Future<({List<LabourEngagement> items, String? nextCursor})> listEngagements(
    String labourId, {
    String? cursor,
    int limit = 50,
  });

  Future<LabourEngagement> createEngagement(
    String labourId,
    CreateEngagementRequest request,
  );

  Future<LabourEngagement> endEngagement(
    String labourId,
    String engagementId, {
    required String note,
    required int expectedVersion,
  });

  Future<LabourCard> issueCard(String labourId, {required String reason});

  Future<LabourCard?> getActiveCard(String labourId);

  Future<Uint8List> downloadCardPdfBytes(
    String labourId, {
    bool includeContact = false,
    bool includeAddress = false,
  });

  Future<LabourCard> revokeCard(
    String labourId, {
    required String reason,
    required int expectedVersion,
  });

  Future<LabourScanResult> scanQr(String qrValue);

  Future<String?> uploadEmployeePhoto({
    required String employeeId,
    required String filePath,
  });
}
