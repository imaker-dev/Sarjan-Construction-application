import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sarjan_construction/core/config/app_flavor.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/core/services/device_info_service.dart';
import 'package:sarjan_construction/core/services/package_info_service.dart';
import 'package:sarjan_construction/core/storage/secure_storage_service.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_onboarding_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fleet_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fleet_event.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSecureStorage extends SecureStorageService {
  @override
  Future<String?> getToken() async => 'test-token';

  @override
  Future<String?> getCompanyId() async => 'comp-uuid-1';
}

class _FakeDeviceInfo extends DeviceInfoService {
  _FakeDeviceInfo(SharedPreferences prefs) : super(prefs: prefs);

  @override
  Future<String> getDeviceId() async => 'device-1';

  @override
  String getPlatformName() => 'android';
}

class _FakePackageInfo extends PackageInfoService {
  @override
  String get appVersion => '1.0.0';
}

Future<ApiClient> _buildApiClient(MockClient mockHttp) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ApiClient(
    client: mockHttp,
    secureStorage: _FakeSecureStorage(),
    deviceInfoService: _FakeDeviceInfo(prefs),
    packageInfoService: _FakePackageInfo(),
  );
}

void main() {
  setUpAll(() {
    AppConfig.initialize(
      const AppConfig(
        flavor: Flavor.dev,
        appTitle: 'Test',
        apiBaseUrl: 'http://localhost:3000/api/v1',
        enableLogging: false,
      ),
    );
  });

  group('MachineryRemoteDataSourceImpl', () {
    test('createMachineDraft sends POST /machines with idempotencyKey and owned block', () async {
      late http.Request captured;
      final mockHttp = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'machine': {
              'id': 'm-1',
              'code': 'MCH-00001',
              'status': 'DRAFT',
              'version': 0,
              'departmentId': 'dept-1',
              'siteId': 'site-1',
              'categoryId': 'cat-1',
              'ownershipType': 'COMPANY_OWNED',
              'name': 'CAT 320 Excavator',
              'manufacturer': 'Caterpillar',
              'model': '320D',
              'serialNumber': 'SN-123',
              'energyType': 'DIESEL',
              'hasHourMeter': true,
            },
          }),
          201,
        );
      });

      final client = await _buildApiClient(mockHttp);
      final ds = MachineryRemoteDataSourceImpl(apiClient: client);

      final result = await ds.createMachineDraft(
        const CreateMachinePayload(
          idempotencyKey: 'idem-1',
          departmentId: 'dept-1',
          siteId: 'site-1',
          categoryId: 'cat-1',
          ownershipType: MachineOwnershipType.companyOwned,
          name: 'CAT 320 Excavator',
          manufacturer: 'Caterpillar',
          model: '320D',
          manufacturingYear: 2019,
          serialNumber: 'SN-123',
          energyType: MachineEnergyType.diesel,
          hasHourMeter: true,
          initialHourMeterReading: '1250.5',
          receivedAt: '2027-01-28',
          receiptSource: MachineReceiptSource.purchase,
          initialCondition: MachineCondition.good,
          owned: MachineOwnedTerms(
            purchaseDate: '2027-01-20',
            supplierId: 'sup-1',
            invoiceNumber: 'INV-1',
            purchaseAmount: '8500000.00',
          ),
        ),
      );

      expect(captured.method, 'POST');
      expect(captured.url.path.endsWith('/machines'), isTrue);
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['idempotencyKey'], 'idem-1');
      expect(body['ownershipType'], 'COMPANY_OWNED');
      expect(body['owned']['invoiceNumber'], 'INV-1');
      expect(result.code, 'MCH-00001');
      expect(result.status, MachineStatus.draft);
    });

    test('CLIENT_PROVIDED serializes provided block with responsibilities', () {
      const payload = CreateMachinePayload(
        idempotencyKey: 'idem-2',
        departmentId: 'dept-1',
        siteId: 'site-1',
        categoryId: 'cat-1',
        ownershipType: MachineOwnershipType.clientProvided,
        name: 'Tower Crane',
        manufacturer: 'Potain',
        model: 'MC85',
        manufacturingYear: 2021,
        serialNumber: 'SN-999',
        energyType: MachineEnergyType.electric,
        hasHourMeter: false,
        receivedAt: '2027-02-01',
        receiptSource: MachineReceiptSource.clientHandover,
        initialCondition: MachineCondition.newCondition,
        provided: MachineProvidedTerms(
          providerId: 'prov-client-1',
          fuelResponsibility: MachineResponsibility.owner,
          operatorResponsibility: MachineResponsibility.vendor,
        ),
      );
      final json = payload.toJson();
      expect(json['ownershipType'], 'CLIENT_PROVIDED');
      expect(json['receiptSource'], 'CLIENT_HANDOVER');
      expect(json['initialCondition'], 'NEW');
      expect(json['provided']['providerId'], 'prov-client-1');
      expect(json['provided']['fuelResponsibility'], 'OWNER');
      expect(json['provided']['operatorResponsibility'], 'VENDOR');
    });

    test('listCategories & listProviders parse paginated items with query params', () async {
      final capturedPaths = <String>[];
      final mockHttp = MockClient((request) async {
        capturedPaths.add(request.url.toString());
        if (request.url.path.endsWith('/machinery-categories')) {
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'id': 'a1b2c3d4-1111-4222-8333-444455556666',
                  'key': 'excavator',
                  'name': 'Excavator',
                  'status': 'PUBLISHED',
                },
              ],
              'nextCursor': null,
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'c3d4e5f6-1111-4222-8333-444455556666',
                'code': 'PROV-001',
                'name': 'Apex Earthmovers Pvt Ltd',
                'roles': ['SUPPLIER', 'RENTAL_VENDOR'],
                'status': 'ACTIVE',
              },
            ],
            'nextCursor': null,
          }),
          200,
        );
      });

      final client = await _buildApiClient(mockHttp);
      final ds = MachineryRemoteDataSourceImpl(apiClient: client);

      final categories = await ds.listCategories();
      final providers = await ds.listProviders();

      expect(capturedPaths[0], contains('/machinery-categories?status=PUBLISHED&limit=50'));
      expect(capturedPaths[1], contains('/machinery-providers?status=ACTIVE&limit=50'));
      expect(categories.single.name, 'Excavator');
      expect(providers.single.code, 'PROV-001');
      expect(providers.single.roles, [
        MachineryProviderRole.supplier,
        MachineryProviderRole.rentalVendor,
      ]);
    });

    test('listDepartments filters to category == MACHINERY with siteId and status=ACTIVE', () async {
      late Uri capturedUrl;
      final mockHttp = MockClient((request) async {
        capturedUrl = request.url;
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': '66020ef8-1590-4fd1-92fe-9ac0740b5f7c',
                'name': 'Safety',
                'category': 'SAFETY',
              },
              {
                'id': 'cc1202a4-1676-4bee-b2a7-31927fa5e21f',
                'code': 'DEPT-001',
                'name': 'Machinary',
                'category': 'MACHINERY',
              },
            ],
          }),
          200,
        );
      });

      final client = await _buildApiClient(mockHttp);
      final ds = MachineryRemoteDataSourceImpl(apiClient: client);
      final depts = await ds.listDepartments(
        siteId: 'e9842d9f-54f4-4191-9bf2-6f3f8faa8c4e',
      );

      expect(capturedUrl.path.endsWith('/departments'), isTrue);
      expect(capturedUrl.queryParameters['status'], 'ACTIVE');
      expect(
        capturedUrl.queryParameters['siteId'],
        'e9842d9f-54f4-4191-9bf2-6f3f8faa8c4e',
      );
      expect(depts.length, 1);
      expect(depts.single.id, 'cc1202a4-1676-4bee-b2a7-31927fa5e21f');
      expect(depts.single.name, 'Machinary');
    });

    test('MachineRecord.fromJson parses flat owned fields from GET /machines/:id', () {
      final record = MachineRecord.fromJson(const <String, dynamic>{
        'machine': <String, dynamic>{
          'id': 'aa9ad6d2-8a87-48f9-989a-34eb4c48b009',
          'code': 'MCH-00001',
          'departmentId': 'cc1202a4-1676-4bee-b2a7-31927fa5e21f',
          'siteId': 'e9842d9f-54f4-4191-9bf2-6f3f8faa8c4e',
          'categoryId': '1e4113cf-5781-46af-a381-4b0571391305',
          'ownershipType': 'COMPANY_OWNED',
          'name': 'CAT 320',
          'manufacturer': 'Tester',
          'model': '320D',
          'serialNumber': 'GJ24CJ2440',
          'energyType': 'HYBRID',
          'hasHourMeter': true,
          'status': 'DRAFT',
          'version': 1,
          'purchaseDate': '2026-12-22T00:00:00.000Z',
          'supplierId': 'f1129668-e5f9-432c-a6ab-c71ec127dd18',
          'invoiceNumber': 'INV-0001',
          'purchaseAmount': '25000',
          'purchaseCurrency': 'INR',
        },
        'photos': <dynamic>[],
        'documents': <dynamic>[],
      });

      expect(record.owned, isNotNull);
      expect(record.owned!.purchaseDate, '2026-12-22T00:00:00.000Z');
      expect(record.owned!.supplierId, 'f1129668-e5f9-432c-a6ab-c71ec127dd18');
      expect(record.owned!.invoiceNumber, 'INV-0001');
      expect(record.owned!.purchaseAmount, '25000');
    });

    test('listDocumentTypes parses top-level array from /machinery-document-types', () async {
      final mockHttp = MockClient((request) async {
        expect(request.url.path.endsWith('/machinery-document-types'), isTrue);
        return http.Response(
          jsonEncode([
            {
              'id': 'a825144b-866d-48b9-bb83-e1bcaf781ce0',
              'key': 'rcbook',
              'name': 'Registration Certificate (RC)',
              'status': 'ACTIVE',
            },
          ]),
          200,
        );
      });

      final client = await _buildApiClient(mockHttp);
      final ds = MachineryRemoteDataSourceImpl(apiClient: client);
      final docTypes = await ds.listDocumentTypes();

      expect(docTypes.length, 1);
      expect(docTypes.single.id, 'a825144b-866d-48b9-bb83-e1bcaf781ce0');
      expect(docTypes.single.name, 'Registration Certificate (RC)');
    });

    test('scanMachineQr sends qrValue in POST body and never in URL', () async {
      late http.Request captured;
      final mockHttp = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'machine': {
              'id': 'm-1',
              'code': 'MCH-00001',
              'status': 'REGISTERED',
              'version': 2,
              'departmentId': 'dept-1',
              'siteId': 'site-1',
              'categoryId': 'cat-1',
              'ownershipType': 'COMPANY_OWNED',
              'name': 'CAT 320',
              'manufacturer': 'Caterpillar',
              'model': '320D',
              'serialNumber': 'SN-123',
              'energyType': 'DIESEL',
              'hasHourMeter': true,
            },
          }),
          200,
        );
      });

      final client = await _buildApiClient(mockHttp);
      final ds = MachineryRemoteDataSourceImpl(apiClient: client);
      final machine = await ds.scanMachineQr('opaque-qr-token');

      expect(captured.method, 'POST');
      expect(captured.url.path.endsWith('/machines/scan'), isTrue);
      expect(captured.url.query, isEmpty);
      expect(jsonDecode(captured.body), {'qrValue': 'opaque-qr-token'});
      expect(machine.code, 'MCH-00001');
    });

    test('submitMachine throws ServerException with 409 on VERSION_CONFLICT', () async {
      final mockHttp = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'VERSION_CONFLICT',
              'message': 'Stale expectedVersion',
              'requestId': 'req-1',
            },
          }),
          409,
        );
      });

      final client = await _buildApiClient(mockHttp);
      final ds = MachineryRemoteDataSourceImpl(apiClient: client);

      expect(
        () => ds.submitMachine('m-1', expectedVersion: 0),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'statusCode', 409),
        ),
      );
    });
  });

  group('MachineryFleetBloc & MachineOnboardingBloc', () {
    test('MachineryFleetBloc loads paginated machines and lookup', () async {
      final mockHttp = MockClient((request) async {
        if (request.url.path.endsWith('/org/sites')) {
          return http.Response(
            jsonEncode([
              {'id': 'site-1', 'name': 'Site A', 'status': 'ACTIVE'},
            ]),
            200,
          );
        }
        if (request.url.path.endsWith('/machines/lookup')) {
          return http.Response(
            jsonEncode({
              'machine': {
                'id': 'm-1',
                'code': 'MCH-00001',
                'status': 'REGISTERED',
                'version': 1,
                'departmentId': 'dept-1',
                'siteId': 'site-1',
                'categoryId': 'cat-1',
                'ownershipType': 'COMPANY_OWNED',
                'name': 'CAT 320',
                'manufacturer': 'CAT',
                'model': '320D',
                'serialNumber': 'SN-1',
                'energyType': 'DIESEL',
                'hasHourMeter': true,
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'm-1',
                'code': 'MCH-00001',
                'status': 'DRAFT',
                'version': 0,
                'departmentId': 'dept-1',
                'siteId': 'site-1',
                'categoryId': 'cat-1',
                'ownershipType': 'COMPANY_OWNED',
                'name': 'CAT 320',
                'manufacturer': 'CAT',
                'model': '320D',
                'serialNumber': 'SN-1',
                'energyType': 'DIESEL',
                'hasHourMeter': true,
              },
            ],
            'nextCursor': 'cursor-2',
          }),
          200,
        );
      });

      final client = await _buildApiClient(mockHttp);
      final repo = MachineryOnboardingRepositoryImpl(
        remoteDataSource: MachineryRemoteDataSourceImpl(apiClient: client),
      );
      final bloc = MachineryFleetBloc(repository: repo);

      bloc.add(const LoadMachineryFleetRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.machines.length, 1);
      expect(bloc.state.nextCursor, 'cursor-2');
      expect(bloc.state.sites.length, 1);

      bloc.add(const LookupMachineByCodeRequested('MCH-00001'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.machines.first.status, MachineStatus.registered);

      await bloc.close();
    });

    test('MachineOnboardingBloc surfaces 409 statusCode on conflict', () async {
      final mockHttp = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'VERSION_CONFLICT',
              'message': 'Stale expectedVersion',
            },
          }),
          409,
        );
      });

      final client = await _buildApiClient(mockHttp);
      final repo = MachineryOnboardingRepositoryImpl(
        remoteDataSource: MachineryRemoteDataSourceImpl(apiClient: client),
      );
      final bloc = MachineOnboardingBloc(repository: repo);

      bloc.add(const SubmitMachineRequested(machineId: 'm-1', expectedVersion: 0));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.errorStatusCode, 409);
      expect(bloc.state.errorMessage, contains('Stale'));

      await bloc.close();
    });
  });
}
