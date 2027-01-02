import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/user_avatar.dart';
import 'package:sarjan_construction/features/auth/domain/models/my_document.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/constants/auth_strings.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/employee_document_upload_screen.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/profile_access_list_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authRepo = ServiceLocator.instance.get<AuthRepository>();

  bool _loadingDocs = true;
  bool _uploadingPhoto = false;
  String? _docsError;
  List<MyDocument> _documents = const [];
  String _selectedDocStatus = 'ALL';

  MyDocument? _latestPhotoDoc;
  Uint8List? _photoBytes;
  String? _loadedPhotoDocId;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw.trim();
    return DateFormat('dd MMM yyyy').format(parsed.toLocal());
  }

  String _formatBytes(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _humanize(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return s;
    return s
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'VERIFIED':
        return AppPalette.success;
      case 'REJECTED':
        return AppPalette.danger;
      default:
        return AppPalette.warning;
    }
  }

  IconData _docIcon(MyDocument doc) {
    if (doc.isPhoto) return Icons.account_circle_outlined;
    if (doc.isPdf) return Icons.picture_as_pdf_outlined;
    if (doc.isImage) return Icons.image_outlined;
    return Icons.description_outlined;
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _loadingDocs = true;
      _docsError = null;
    });
    try {
      final docs = await _authRepo.listMyDocuments();
      docs.sort((a, b) {
        final da = DateTime.tryParse(a.createdAt ?? '') ?? DateTime(2000);
        final db = DateTime.tryParse(b.createdAt ?? '') ?? DateTime(2000);
        return db.compareTo(da);
      });
      final latestPhoto =
          docs.where((d) => d.isPhoto && d.id.isNotEmpty).firstOrNull;
      if (!mounted) return;
      setState(() {
        _loadingDocs = false;
        _documents = docs;
        _latestPhotoDoc = latestPhoto;
      });
      if (latestPhoto != null && latestPhoto.id != _loadedPhotoDocId) {
        await _loadPhotoBytes(latestPhoto.id);
      } else if (latestPhoto == null) {
        setState(() {
          _photoBytes = null;
          _loadedPhotoDocId = null;
        });
      }
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingDocs = false;
        _docsError = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingDocs = false;
        _docsError = e.toString();
      });
    }
  }

  Future<void> _loadPhotoBytes(String docId) async {
    try {
      final bytes = await _authRepo.downloadMyDocument(docId);
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _loadedPhotoDocId = docId;
      });
    } catch (_) {
      // Keep fallback initial letter if download fails.
    }
  }

  Future<void> _showPhotoActionsSheet() async {
    await AppBottomSheet.showContent<void>(
      context,
      title: 'Profile Picture',
      subtitle: 'Upload a new photo or view current picture',
      icon: Icons.camera_alt_outlined,
      builder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take Photo'),
            onTap: () {
              Navigator.of(sheetCtx).pop();
              _pickAndUploadPhoto(ImageSource.camera);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from Gallery'),
            onTap: () {
              Navigator.of(sheetCtx).pop();
              _pickAndUploadPhoto(ImageSource.gallery);
            },
          ),
          if (_latestPhotoDoc != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.visibility_outlined),
              title: const Text('View Current Photo'),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _openDocumentViewer(_latestPhotoDoc!);
              },
            ),
        ],
      ),
    );
  }

  Future<void> _pickAndUploadPhoto(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (picked == null || !mounted) return;

    setState(() => _uploadingPhoto = true);
    try {
      final created = await _authRepo.uploadMyDocument(
        filePath: picked.path,
        documentType: 'PHOTO',
        title: 'Profile Picture',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile picture updated.'),
          backgroundColor: AppPalette.success,
        ),
      );
      if (created.id.isNotEmpty) {
        await _loadPhotoBytes(created.id);
      }
      if (mounted) {
        context
            .read<AuthBloc>()
            .add(const AccessContextRefreshRequested(force: true));
      }
      await _loadDocuments();
    } on ServerException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppPalette.danger,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppPalette.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _openDocumentViewer(MyDocument doc) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => DocumentViewerScreen(
          title: doc.title,
          fileName: doc.displayFileName,
          isPdf: doc.isPdf,
          isImage: doc.isImage || doc.isPhoto,
          fetchBytes: () => _authRepo.downloadMyDocument(doc.id),
        ),
      ),
    );
  }

  Future<void> _openUploadScreen(
    AuthUser user, {
    MyDocument? editDoc,
  }) async {
    final uploaded = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => EmployeeDocumentUploadScreen(
          employeeId: user.employeeId ?? '',
          employeeName: user.name,
          useSelfEndpoint: true,
          initialDocumentType: editDoc?.documentType,
          initialTitle: editDoc?.title,
          initialDocumentNumber: editDoc?.documentNumber,
          initialIssuingAuthority: editDoc?.issuingAuthority,
          initialIssueDate: editDoc?.issueDate,
          initialExpiryDate: editDoc?.expiryDate,
          screenTitle:
              editDoc != null ? 'Update / Replace Document' : null,
        ),
      ),
    );
    if (uploaded == true && mounted) {
      context
          .read<AuthBloc>()
          .add(const AccessContextRefreshRequested(force: true));
      await _loadDocuments();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    final topPad = MediaQuery.paddingOf(context).top;
    final user =
        context.select((AuthBloc b) => b.state.user) ?? const AuthUser.empty();

    final deptChip = (user.primaryDepartment?.departmentName.isNotEmpty ?? false)
        ? user.primaryDepartment!.departmentName
        : (user.department.isNotEmpty
            ? user.department
            : (user.functionalRoleKey ?? ''));

    final filteredDocs = _selectedDocStatus == 'ALL'
        ? _documents
        : _documents
            .where((d) => d.verificationStatus == _selectedDocStatus)
            .toList();

    return Scaffold(
      body: Column(
        children: [
          Container(height: topPad, color: primary),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadDocuments,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                // Hero header
                Container(
                  width: double.infinity,
                  color: primary,
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => Navigator.of(context).maybePop(),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            AuthStrings.profileTitle,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _uploadingPhoto ? null : _showPhotoActionsSheet,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.35),
                              ),
                              child: UserAvatar(
                                photoUrl: user.photoUrl,
                                memoryBytes: _photoBytes,
                                name: user.name,
                                radius: 30,
                                backgroundColor: Colors.white,
                                textColor: primary,
                                fontSize: 22,
                              ),
                            ),
                            if (_uploadingPhoto)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.4),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            else
                              Positioned(
                                right: -1,
                                bottom: -1,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: primary,
                                      width: 1.4,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.camera_alt_rounded,
                                    size: 12,
                                    color: primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        user.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        user.designation ?? user.roleName ?? user.role,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        alignment: WrapAlignment.center,
                        children: [
                          if (user.status != null && user.status!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Color.alphaBlend(
                                  AppPalette.success.withValues(alpha: 0.18),
                                  Colors.white,
                                ),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: const BoxDecoration(
                                      color: AppPalette.success,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _humanize(user.status!),
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppPalette.success,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (deptChip.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                deptChip,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Overlapping Employee Code & Joining Date summary cards
                Stack(
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 26,
                      child: Container(
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(22),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 2, 14, 2),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SummaryStatCard(
                              value: user.employeeCode?.isNotEmpty == true
                                  ? user.employeeCode!
                                  : '—',
                              label: 'Employee code',
                              isDark: isDark,
                              primary: primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SummaryStatCard(
                              value: _formatDate(user.joiningDate),
                              label: 'Joining date',
                              isDark: isDark,
                              primary: primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Content body
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
                  child: Column(
                    children: [
                      // Dashed Upload Document card
                      CustomPaint(
                        painter: _DashedRRectPainter(
                          color: primary.withValues(alpha: isDark ? 0.55 : 0.42),
                          radius: 14,
                          strokeWidth: 1.2,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Color.alphaBlend(
                              primary.withValues(alpha: isDark ? 0.14 : 0.05),
                              theme.cardColor,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: theme.cardColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.upload_rounded,
                                  color: primary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AuthStrings.uploadDocument,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      AuthStrings.uploadDocumentSubtitle,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => _openUploadScreen(user),
                                child: const Text(
                                  'Upload',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // My Documents Card
                      _ProfileSectionCard(
                        title: 'My Documents (${_documents.length})',
                        isDark: isDark,
                        children: [
                          if (_documents.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            SizedBox(
                              height: 28,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  for (final entry in const [
                                    ('ALL', 'All'),
                                    ('PENDING', 'Pending'),
                                    ('VERIFIED', 'Verified'),
                                    ('REJECTED', 'Rejected'),
                                  ])
                                    Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(14),
                                        onTap: () => setState(
                                          () => _selectedDocStatus = entry.$1,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _selectedDocStatus ==
                                                    entry.$1
                                                ? primary.withValues(
                                                    alpha: isDark ? 0.25 : 0.12,
                                                  )
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color: _selectedDocStatus ==
                                                      entry.$1
                                                  ? primary
                                                  : theme.colorScheme
                                                      .outlineVariant
                                                      .withValues(alpha: 0.45),
                                            ),
                                          ),
                                          child: Text(
                                            entry.$2,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: _selectedDocStatus ==
                                                      entry.$1
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: _selectedDocStatus ==
                                                      entry.$1
                                                  ? primary
                                                  : theme.colorScheme
                                                      .onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (_loadingDocs && _documents.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            )
                          else if (_docsError != null && _documents.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 16,
                                    color: AppPalette.danger,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      _docsError!,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppPalette.danger,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _loadDocuments,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          else if (filteredDocs.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                _documents.isEmpty
                                    ? 'No documents uploaded yet. Tap Upload to add your profile picture or documents.'
                                    : 'No documents match the selected status filter.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            for (var i = 0; i < filteredDocs.length; i++) ...[
                              if (i > 0) const _ProfileDivider(),
                              Builder(
                                builder: (_) {
                                  final doc = filteredDocs[i];
                                  final sc =
                                      _statusColor(doc.verificationStatus);
                                  final meta = <String>[
                                    _humanize(doc.documentType),
                                    if (doc.documentNumber?.isNotEmpty == true)
                                      doc.documentNumber!,
                                    if (doc.expiryDate?.isNotEmpty == true)
                                      'Exp: ${_formatDate(doc.expiryDate)}',
                                    if (doc.sizeBytes != null &&
                                        doc.sizeBytes! > 0)
                                      _formatBytes(doc.sizeBytes),
                                  ].join(' • ');
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () => _openDocumentViewer(doc),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 34,
                                            height: 34,
                                            decoration: BoxDecoration(
                                              color: primary.withValues(
                                                alpha: isDark ? 0.22 : 0.1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(9),
                                            ),
                                            child: Icon(
                                              _docIcon(doc),
                                              size: 17,
                                              color: primary,
                                            ),
                                          ),
                                          const SizedBox(width: 9),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        doc.title,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 12.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: theme
                                                              .colorScheme
                                                              .onSurface,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 6,
                                                        vertical: 1.5,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: sc.withValues(
                                                          alpha: 0.12,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                      ),
                                                      child: Text(
                                                        _humanize(
                                                          doc.verificationStatus,
                                                        ),
                                                        style: TextStyle(
                                                          fontSize: 9.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: sc,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 1.5),
                                                Text(
                                                  meta,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    color: theme.colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                                ),
                                                if (doc.rejectionReason
                                                        ?.isNotEmpty ==
                                                    true) ...[
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    'Reason: ${doc.rejectionReason}',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 10.2,
                                                      color: AppPalette.danger,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Edit / Replace',
                                            visualDensity:
                                                VisualDensity.compact,
                                            icon: Icon(
                                              Icons.edit_outlined,
                                              size: 17,
                                              color: primary,
                                            ),
                                            onPressed: () => _openUploadScreen(
                                              user,
                                              editDoc: doc,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          const SizedBox(height: 4),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Work Card
                      _ProfileSectionCard(
                        title: 'Work',
                        isDark: isDark,
                        children: [
                          _ProfileInfoRow(
                            icon: Icons.work_outline_rounded,
                            label: AuthStrings.designationLabel,
                            value: user.designation ?? user.roleName ?? '—',
                            isDark: isDark,
                          ),
                          const _ProfileDivider(),
                          _ProfileInfoRow(
                            icon: Icons.category_outlined,
                            label: AuthStrings.tradeCategoryLabel,
                            value: user.tradeCategory?.isNotEmpty == true
                                ? user.tradeCategory!
                                : '—',
                            isDark: isDark,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Contact Card
                      _ProfileSectionCard(
                        title: 'Contact',
                        isDark: isDark,
                        children: [
                          _ProfileInfoRow(
                            icon: Icons.alternate_email_rounded,
                            label: AuthStrings.loginIdLabel,
                            value: user.email.isNotEmpty ? user.email : '—',
                            isDark: isDark,
                          ),
                          const _ProfileDivider(),
                          _ProfileInfoRow(
                            icon: Icons.email_outlined,
                            label: AuthStrings.contactEmailLabel,
                            value: (user.contactEmail?.isNotEmpty == true)
                                ? user.contactEmail!
                                : (user.email.isNotEmpty ? user.email : '—'),
                            isDark: isDark,
                          ),
                          const _ProfileDivider(),
                          _ProfileInfoRow(
                            icon: Icons.phone_outlined,
                            label: AuthStrings.contactPhoneLabel,
                            value: user.contactPhone?.isNotEmpty == true
                                ? user.contactPhone!
                                : '—',
                            isDark: isDark,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Organization Card
                      _ProfileSectionCard(
                        title: AuthStrings.organizationAndDepartment,
                        isDark: isDark,
                        children: [
                          _ProfileInfoRow(
                            icon: Icons.business_outlined,
                            label: AuthStrings.companyLabel,
                            value: user.companyCode != null &&
                                    user.companyCode!.isNotEmpty
                                ? '${user.companyName} (${user.companyCode})'
                                : (user.companyName.isNotEmpty
                                    ? user.companyName
                                    : '—'),
                            isDark: isDark,
                          ),
                          if (user.primaryDepartment != null) ...[
                            const _ProfileDivider(),
                            _ProfileInfoRow(
                              icon: Icons.apartment_outlined,
                              label: AuthStrings.primaryDepartmentLabel,
                              value:
                                  '${user.primaryDepartment!.departmentName} (${user.primaryDepartment!.departmentCode})',
                              isDark: isDark,
                            ),
                          ],
                          if (user.departments.isNotEmpty) ...[
                            const _ProfileDivider(),
                            _ProfileInfoRow(
                              icon: Icons.groups_outlined,
                              label: AuthStrings.departmentsLabel,
                              value: user.departments
                                  .map(
                                    (d) => '${d.departmentName} (${d.category})',
                                  )
                                  .join(', '),
                              isDark: isDark,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Access & Assignments Card
                      _ProfileSectionCard(
                        title: AuthStrings.assignmentsAndAccess,
                        isDark: isDark,
                        children: [
                          _ProfileInfoRow(
                            icon: Icons.security_outlined,
                            label: AuthStrings.roleLabel,
                            value: user.roleName != null &&
                                    user.roleName!.isNotEmpty
                                ? '${user.roleName} (${user.role})'
                                : user.role,
                            isDark: isDark,
                          ),
                          const _ProfileDivider(),
                          _ProfileInfoRow(
                            icon: Icons.verified_user_outlined,
                            label: AuthStrings.functionalRoleLabel,
                            value: user.functionalRoleKey ??
                                user.functionalCategory ??
                                '—',
                            isDark: isDark,
                          ),
                          const _ProfileDivider(),
                          _ProfileInfoRow(
                            icon: Icons.key_outlined,
                            label: AuthStrings.permissionsLabel,
                            value: '${user.permissions.length}',
                            isDark: isDark,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => ProfileAccessListScreen(
                                    title: AuthStrings.permissionsLabel,
                                    items: user.permissions,
                                    icon: Icons.key_outlined,
                                  ),
                                ),
                              );
                            },
                          ),
                          const _ProfileDivider(),
                          _ProfileInfoRow(
                            icon: Icons.checklist_rounded,
                            label: AuthStrings.operationsLabel,
                            value: '${user.operations.length}',
                            isDark: isDark,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => ProfileAccessListScreen(
                                    title: AuthStrings.operationsLabel,
                                    items: user.operations,
                                    icon: Icons.checklist_rounded,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      if (user.assignments.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        for (final a in user.assignments)
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant
                                    .withValues(alpha: isDark ? 0.35 : 0.42),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isDark ? 0.2 : 0.04,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: primary.withValues(
                                      alpha: isDark ? 0.22 : 0.10,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.assignment_ind_outlined,
                                    size: 18,
                                    color: primary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${a.roleName} · ${a.scopeType}'
                                    '${a.siteName != null ? ' · ${a.siteName}' : ''}'
                                    '${a.projectName != null ? ' · ${a.projectName}' : ''}'
                                    '${a.headOfficeName != null ? ' · ${a.headOfficeName}' : ''}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final String value;
  final String label;
  final bool isDark;
  final Color primary;

  const _SummaryStatCard({
    required this.value,
    required this.label,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.35 : 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: primary,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSectionCard extends StatelessWidget {
  final String title;
  final bool isDark;
  final List<Widget> children;

  const _ProfileSectionCard({
    required this.title,
    required this.isDark,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.35 : 0.42),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.045),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          ...children,
        ],
      ),
    );
  }
}

class _ProfileDivider extends StatelessWidget {
  const _ProfileDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.12),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;
  final VoidCallback? onTap;

  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: isDark ? 0.22 : 0.10),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  const _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    for (final ui.PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth;
}
