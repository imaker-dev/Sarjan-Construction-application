import 'dart:typed_data';

import 'package:sarjan_construction/features/labour_onboarding/data/datasources/labour_onboarding_remote_data_source.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/repositories/labour_onboarding_repository.dart';

class LabourOnboardingRepositoryImpl implements LabourOnboardingRepository {
  LabourOnboardingRepositoryImpl({
    required LabourOnboardingRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final LabourOnboardingRemoteDataSource _remoteDataSource;

  @override
  Future<List<LabourSiteOption>> listSites() => _remoteDataSource.listSites();

  @override
  Future<List<LabourDepartmentOption>> listEligibleDepartments(String siteId) =>
      _remoteDataSource.listEligibleDepartments(siteId);

  @override
  Future<List<LabourRecord>> lookupLabours({
    String? displayName,
    String? contactPhone,
  }) =>
      _remoteDataSource.lookupLabours(
        displayName: displayName,
        contactPhone: contactPhone,
      );

  @override
  Future<({List<LabourRecord> items, String? nextCursor})> listLabours({
    String? siteId,
    String? projectId,
    String? status,
    String? skillCategory,
    String? contractorId,
    String? q,
    String? cursor,
    int limit = 50,
  }) =>
      _remoteDataSource.listLabours(
        siteId: siteId,
        projectId: projectId,
        status: status,
        skillCategory: skillCategory,
        contractorId: contractorId,
        q: q,
        cursor: cursor,
        limit: limit,
      );

  @override
  Future<LabourRecord> getLabourDetail(String id) =>
      _remoteDataSource.getLabourDetail(id);

  @override
  Future<LabourRecord> registerLabour(RegisterLabourRequest request) =>
      _remoteDataSource.registerLabour(request);

  @override
  Future<LabourRecord> updateLabourProfile(
    String id,
    Map<String, dynamic> payload,
  ) =>
      _remoteDataSource.updateLabourProfile(id, payload);

  @override
  Future<({List<LabourContractor> items, String? nextCursor})> listContractors({
    String status = 'ACTIVE',
    String? type,
    String? cursor,
    int limit = 50,
  }) =>
      _remoteDataSource.listContractors(
        status: status,
        type: type,
        cursor: cursor,
        limit: limit,
      );

  @override
  Future<LabourContractor> createContractor(CreateContractorRequest request) =>
      _remoteDataSource.createContractor(request);

  @override
  Future<LabourContractor> updateContractor(
    String id,
    Map<String, dynamic> payload,
  ) =>
      _remoteDataSource.updateContractor(id, payload);

  @override
  Future<({List<LabourEngagement> items, String? nextCursor})> listEngagements(
    String labourId, {
    String? cursor,
    int limit = 50,
  }) =>
      _remoteDataSource.listEngagements(
        labourId,
        cursor: cursor,
        limit: limit,
      );

  @override
  Future<LabourEngagement> createEngagement(
    String labourId,
    CreateEngagementRequest request,
  ) =>
      _remoteDataSource.createEngagement(labourId, request);

  @override
  Future<LabourEngagement> endEngagement(
    String labourId,
    String engagementId, {
    required String note,
    required int expectedVersion,
  }) =>
      _remoteDataSource.endEngagement(
        labourId,
        engagementId,
        note: note,
        expectedVersion: expectedVersion,
      );

  @override
  Future<LabourCard> issueCard(String labourId, {required String reason}) =>
      _remoteDataSource.issueCard(labourId, reason: reason);

  @override
  Future<LabourCard?> getActiveCard(String labourId) =>
      _remoteDataSource.getActiveCard(labourId);

  @override
  Future<Uint8List> downloadCardPdfBytes(
    String labourId, {
    bool includeContact = false,
    bool includeAddress = false,
  }) =>
      _remoteDataSource.downloadCardPdfBytes(
        labourId,
        includeContact: includeContact,
        includeAddress: includeAddress,
      );

  @override
  Future<LabourCard> revokeCard(
    String labourId, {
    required String reason,
    required int expectedVersion,
  }) =>
      _remoteDataSource.revokeCard(
        labourId,
        reason: reason,
        expectedVersion: expectedVersion,
      );

  @override
  Future<LabourScanResult> scanQr(String qrValue) =>
      _remoteDataSource.scanQr(qrValue);

  @override
  Future<String?> uploadEmployeePhoto({
    required String employeeId,
    required String filePath,
  }) =>
      _remoteDataSource.uploadEmployeePhoto(
        employeeId: employeeId,
        filePath: filePath,
      );
}
