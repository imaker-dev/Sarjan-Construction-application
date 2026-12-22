import 'dart:typed_data';

import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';

abstract class LabourOnboardingRepository {
  Future<List<LabourSiteOption>> listSites();

  Future<List<LabourDepartmentOption>> listEligibleDepartments(String siteId);

  Future<List<LabourRecord>> lookupLabours({
    String? displayName,
    String? contactPhone,
  });

  Future<
      ({
        List<LabourRecord> items,
        String? nextCursor,
        ListPaginationMeta? pagination,
        LabourListFiltersMeta? filters,
        LabourListSummary? summary,
      })> listLabours({
    String? siteId,
    String? projectId,
    String? departmentId,
    String? status,
    String? source,
    String? skillCategory,
    String? tradeCategory,
    String? contractorId,
    List<String>? contractorIds,
    String? q,
    bool? onlyIncomplete,
    int? page,
    String? cursor,
    int limit = 5,
  });

  Future<LabourRecord> getLabourDetail(String id);

  Future<LabourRecord> registerLabour(RegisterLabourRequest request);

  Future<LabourRecord> updateLabourProfile(
    String id,
    Map<String, dynamic> payload,
  );

  Future<
      ({
        List<LabourContractor> items,
        String? nextCursor,
        ListPaginationMeta? pagination,
      })> listContractors({
    String? status = 'ACTIVE',
    String? type,
    String? siteId,
    String? projectId,
    String? tradeCategory,
    String? city,
    String? state,
    String? q,
    bool? onlyIncomplete,
    int? page,
    String? cursor,
    int limit = 50,
  });

  Future<LabourContractor> getContractorDetail(String id);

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

  Future<Uint8List> getLabourPhotoBytes(String labourId);

  Future<({List<LabourDocument> items, List<LabourDocument> history})>
      listLabourDocuments(String labourId);

  Future<LabourDocument> uploadLabourDocument({
    required String labourId,
    required String filePath,
    required String documentType,
    String? title,
    String? documentNumber,
    String? expiryDate,
  });

  Future<Uint8List> downloadLabourDocumentBytes(String labourId, String docId);

  Future<({List<ContractorDocument> items, List<ContractorDocument> history})>
      listContractorDocuments(String contractorId);

  Future<ContractorDocument> uploadContractorDocument({
    required String contractorId,
    required String filePath,
    required String documentType,
    String? title,
    String? documentNumber,
    String? expiryDate,
  });

  Future<Uint8List> downloadContractorDocumentBytes(
    String contractorId,
    String docId,
  );
}
