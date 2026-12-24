import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';

/// Opens [DocumentViewerScreen] for a [MachineDocumentItem] using its signed `doc.url`
/// directly (no Authorization header), re-fetching `GET /machines/:id` if the
/// signed URL is missing or returns 401/403.
Future<void> openMachineDocumentPreview(
  BuildContext context, {
  required String machineId,
  required String siteId,
  required MachineDocumentItem doc,
}) async {
  if (doc.accessCleared == false) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Sensitive document access is restricted for your account.',
        ),
        backgroundColor: AppPalette.warning,
      ),
    );
    return;
  }

  final repo = ServiceLocator.instance.get<MachineryOnboardingRepository>();
  var activeDoc = doc;

  if (activeDoc.url == null || activeDoc.url!.isEmpty) {
    final refreshed = await repo.getMachineDetail(machineId);
    if (!context.mounted) return;
    refreshed.fold((_) {}, (machine) {
      for (final candidate in machine.documents) {
        if (candidate.id == doc.id || candidate.documentId == doc.documentId) {
          activeDoc = candidate;
          break;
        }
      }
    });
  }

  final initialUrl = activeDoc.url;
  if (initialUrl == null || initialUrl.isEmpty) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Preview URL is not available for this document.'),
        backgroundColor: AppPalette.warning,
      ),
    );
    return;
  }

  final title = activeDoc.documentTypeName ?? activeDoc.documentTypeId;
  final fileName = activeDoc.fileName?.trim() ?? '';

  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DocumentViewerScreen(
        title: title,
        fileName: fileName,
        isPdf: activeDoc.isPdf,
        isImage: activeDoc.isImage,
        downloadUrl: initialUrl,
        fetchBytes: () async {
          // Signed /api/v1/media/... URLs must be fetched without Authorization header.
          var res = await http.get(Uri.parse(initialUrl));
          if (res.statusCode == 401 || res.statusCode == 403) {
            final detailRes = await repo.getMachineDetail(machineId);
            String? freshUrl;
            detailRes.fold((_) {}, (machine) {
              for (final candidate in machine.documents) {
                if (candidate.id == activeDoc.id ||
                    candidate.documentId == activeDoc.documentId) {
                  freshUrl = candidate.url;
                  break;
                }
              }
            });
            if (freshUrl != null && freshUrl!.isNotEmpty) {
              res = await http.get(Uri.parse(freshUrl!));
            }
          }
          if (res.statusCode < 200 || res.statusCode >= 300) {
            throw Exception('HTTP ${res.statusCode}');
          }
          return res.bodyBytes;
        },
      ),
    ),
  );
}
