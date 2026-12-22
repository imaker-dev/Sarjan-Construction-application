import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_bloc.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/constants/safety_documents_strings.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_details_screen.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_upload_screen.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/widgets/document_register_card.dart';

class DayDocumentsListScreen extends StatelessWidget {
  final String dateLabel;
  final DateTime date;
  final List<SafetyDocument> documents;
  final RegisterScopeType scopeType;
  final String scopeId;
  final bool canUpload;
  final bool canEditMetadata;

  const DayDocumentsListScreen({
    super.key,
    required this.dateLabel,
    required this.date,
    required this.documents,
    required this.scopeType,
    required this.scopeId,
    required this.canUpload,
    required this.canEditMetadata,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SafetyDocumentsBloc>();

    return Scaffold(
      appBar: AppCommonAppBar(
        title: '$dateLabel • ${SafetyDocumentsStrings.documentsCountLabel}',
      ),
      floatingActionButton: canUpload && scopeId.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () async {
                final uploaded = await Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    builder: (_) => BlocProvider<SafetyDocumentsBloc>.value(
                      value: bloc,
                      child: DocumentUploadScreen(
                        scopeType: scopeType,
                        scopeId: scopeId,
                        initialIssueDate: date,
                      ),
                    ),
                  ),
                );
                if (uploaded == true && context.mounted) {
                  Navigator.of(context).pop(true);
                }
              },
              icon: const Icon(Icons.upload_file_rounded),
              label: const Text(SafetyDocumentsStrings.uploadDocument),
            )
          : null,
      body: documents.isEmpty
          ? const Center(
              child: Text(SafetyDocumentsStrings.noDocumentsFound),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: documents.length,
              itemBuilder: (ctx, index) {
                final doc = documents[index];
                return DocumentRegisterCard(
                  document: doc,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BlocProvider<SafetyDocumentsBloc>.value(
                          value: bloc,
                          child: DocumentDetailsScreen(
                            document: doc,
                            scopeType: scopeType,
                            scopeId: scopeId,
                            canEditMetadata: canEditMetadata,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
