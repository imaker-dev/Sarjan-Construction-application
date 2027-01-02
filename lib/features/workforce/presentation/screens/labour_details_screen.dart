import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/digital_labour_card_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/edit_labour_profile_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/labour_re_onboarding_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/labour_photo_widget.dart';
import 'package:uuid/uuid.dart';

class LabourDetailsScreen extends StatefulWidget {
  final Labour labour;
  final int initialTab;

  const LabourDetailsScreen({
    super.key,
    required this.labour,
    this.initialTab = 0,
  });

  @override
  State<LabourDetailsScreen> createState() => _LabourDetailsScreenState();
}

class _LabourDetailsScreenState extends State<LabourDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<WorkforceBloc>();
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 4),
    )
      ..addListener(() {
        if (mounted) setState(() {});
      });
    if (bloc.apiRepository != null) {
      bloc.add(LoadLabourDetailApiEvent(widget.labour.id));
      if (bloc.state.sites.isEmpty || bloc.state.eligibleDepartments.isEmpty) {
        bloc.add(const LoadOnboardingDependenciesEvent());
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showDeactivateDialog(BuildContext context) {
    final reasonController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(WorkforceStrings.deactivateLabourCard),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to block access for ${widget.labour.name} (${widget.labour.id})?',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: WorkforceStrings.reasonForDeactivation,
                hintText: WorkforceStrings.eGDisciplinaryContractEndedSafetyViolation,
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(WorkforceStrings.btnCancelDeactivate),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppPalette.danger),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<WorkforceBloc>().add(
                    DeactivateLabourEvent(
                      labourId: widget.labour.id,
                      reason: reasonController.text.trim().isEmpty
                          ? 'Site policy decision'
                          : reasonController.text.trim(),
                    ),
                  );
              Navigator.pop(context);
            },
            child: const Text(WorkforceStrings.btnConfirmDeactivate),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wfBloc = context.watch<WorkforceBloc>();
    final detailRecord = wfBloc.state.selectedLabourRecord;
    final labour =
        (detailRecord != null && detailRecord.id == widget.labour.id)
            ? wfBloc.mapRecordToLabour(
                detailRecord,
                fallback: widget.labour,
                activeCard: wfBloc.state.activeCard,
              )
            : widget.labour;

    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    final topPad = MediaQuery.paddingOf(context).top;
    final isActive = labour.cardStatus == LabourCardStatus.active;
    final isLoadingAny = wfBloc.state.isLoadingDetail ||
        wfBloc.state.isSubmittingOnboarding ||
        wfBloc.state.isLoadingDocuments ||
        wfBloc.state.isUploadingDocument;

    return BlocListener<WorkforceBloc, WorkforceState>(
      listenWhen: (prev, curr) =>
          (curr.successMessage != null &&
              curr.successMessage != prev.successMessage) ||
          (curr.errorMessage != null && curr.errorMessage != prev.errorMessage),
      listener: (context, state) {
        final msg = state.errorMessage ?? state.successMessage;
        if (msg == null || msg.isEmpty) return;
        final isError = state.errorMessage != null;
        if (!isError) {
          PaintingBinding.instance.imageCache.clear();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: isError ? AppPalette.danger : AppPalette.success,
          ),
        );
        context.read<WorkforceBloc>().add(const ClearWorkforceMessagesEvent());
      },
      child: Scaffold(
        body: Column(
          children: [
            // Top primary header bar with translucent rounded-square buttons
            Container(
              color: primary,
              padding: EdgeInsets.fromLTRB(16, topPad + 8, 16, 10),
              child: Row(
                children: [
                  _headerIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      labour.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _headerIconButton(
                    icon: Icons.assignment_ind_outlined,
                    tooltip: WorkforceStrings.digitalLabourCard,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              DigitalLabourCardScreen(labour: labour),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    tooltip: 'More options',
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (val) {
                      if (val == 'card') {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                DigitalLabourCardScreen(labour: labour),
                          ),
                        );
                      } else if (val == 'edit') {
                        if (detailRecord != null &&
                            detailRecord.id == widget.labour.id) {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  EditLabourProfileScreen(record: detailRecord),
                            ),
                          );
                        }
                      } else if (val == 'reonboard') {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                LabourReonboardingScreen(labour: labour),
                          ),
                        );
                      } else if (val == 'deactivate') {
                        _showDeactivateDialog(context);
                      }
                    },
                    itemBuilder: (_) {
                      final access = context.read<AuthBloc>().state.access;
                      final canCard = !access.isLoaded ||
                          access.hasOperation(OperationKeys.labourCardIssue);
                      final canAssign = !access.isLoaded ||
                          access.hasOperation(
                            OperationKeys.labourProjectAssign,
                          );
                      final canEdit = !access.isLoaded ||
                          access.hasOperation(
                            OperationKeys.employeeProfileUpdate,
                          );
                      return [
                        if (canEdit &&
                            wfBloc.apiRepository != null &&
                            detailRecord != null &&
                            detailRecord.id == widget.labour.id)
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 18),
                                SizedBox(width: 8),
                                Text(WorkforceStrings.editProfileAction),
                              ],
                            ),
                          ),
                        if (canCard)
                          const PopupMenuItem(
                            value: 'card',
                            child: Row(
                              children: [
                                Icon(Icons.badge_outlined, size: 18),
                                SizedBox(width: 8),
                                Text(WorkforceStrings.viewLabourCard),
                              ],
                            ),
                          ),
                        if (canAssign)
                          const PopupMenuItem(
                            value: 'reonboard',
                            child: Row(
                              children: [
                                Icon(Icons.replay_rounded, size: 18),
                                SizedBox(width: 8),
                                Text(WorkforceStrings.reOnboardWorker),
                              ],
                            ),
                          ),
                        if (canCard)
                          const PopupMenuItem(
                            value: 'deactivate',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.block_rounded,
                                  color: AppPalette.danger,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  WorkforceStrings.deactivateCard,
                                  style: TextStyle(color: AppPalette.danger),
                                ),
                              ],
                            ),
                          ),
                      ];
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.more_vert_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (isLoadingAny)
              const LinearProgressIndicator(minHeight: 2.5),

            // Curved primary backdrop straddling behind floating profile card
            Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 36,
                  child: Container(
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(20),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withValues(
                          alpha: isDark ? 0.35 : 0.42,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.24 : 0.05,
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        LabourPhotoAvatar(
                          key: ValueKey(
                            '${labour.photoDocumentId ?? ''}|${labour.photoUrl ?? ''}',
                          ),
                          name: labour.name,
                          photoUrl: labour.photoUrl,
                          size: 52,
                          isCircular: true,
                          backgroundColor: primary.withValues(alpha: 0.14),
                          textColor: primary,
                          fontSize: 18,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Text(
                                      labour.idDocNumber.isNotEmpty
                                          ? labour.idDocNumber
                                          : labour.id,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _statusPill(
                                    theme,
                                    labour.cardStatus.label,
                                    isActive
                                        ? AppPalette.success
                                        : AppPalette.danger,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 1.5),
                              Text(
                                labour.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 1.5),
                              Text(
                                [
                                  _humanizeLabel(labour.skillCategory),
                                  if (labour.contractor.isNotEmpty)
                                    _humanizeLabel(labour.contractor),
                                ].join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Scrollable pill tab bar
            const SizedBox(height: 6),
            SizedBox(
              height: 34,
              child: AnimatedBuilder(
                animation: _tabController,
                builder: (context, _) {
                  const labels = [
                    WorkforceStrings.overview,
                    WorkforceStrings.personal,
                    WorkforceStrings.employment,
                    WorkforceStrings.attendance,
                    WorkforceStrings.safetyPpe,
                  ];
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    itemCount: labels.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (context, i) {
                      final selected = _tabController.index == i;
                      return InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _tabController.animateTo(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? primary : theme.cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? primary
                                  : theme.colorScheme.outlineVariant
                                      .withValues(alpha: isDark ? 0.4 : 0.65),
                            ),
                          ),
                          child: Text(
                            labels[i],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 6),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(theme, labour),
                  _buildPersonalTab(theme, labour),
                  _buildEmploymentTab(theme, labour),
                  _buildAttendanceTab(theme, labour),
                  _buildSafetyTab(theme, labour),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(ThemeData theme, Labour labour) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
      children: [
        _sectionCard(
          theme,
          title: 'Site access compliance',
          children: [
            _complianceRow(
              theme,
              'Safety induction',
              labour.inductionStatus.label,
              isOk: labour.inductionStatus == InductionStatus.completed,
            ),
            const SizedBox(height: 8),
            _complianceRow(
              theme,
              'Medical fitness',
              labour.medicalStatus.label,
              isOk: labour.medicalStatus == MedicalStatus.valid,
            ),
            const SizedBox(height: 8),
            _complianceRow(
              theme,
              'PPE compliance',
              labour.ppeCompliance
                  ? WorkforceStrings.compliant
                  : WorkforceStrings.nonCompliant,
              isOk: labour.ppeCompliance,
            ),
            const SizedBox(height: 8),
            _complianceRow(
              theme,
              'Labour card',
              labour.cardStatus.label,
              isOk: labour.cardStatus == LabourCardStatus.active,
            ),
            if (labour.onboardingPendingCount != null) ...[
              const SizedBox(height: 8),
              _complianceRow(
                theme,
                'Onboarding status',
                labour.onboardingPendingCount == 0
                    ? 'Complete'
                    : '${labour.onboardingPendingCount} pending',
                isOk: labour.onboardingPendingCount == 0,
              ),
            ],
          ],
        ),
        if (labour.onboardingMissing.isNotEmpty ||
            (labour.onboardingPendingCount != null &&
                labour.onboardingPendingCount! > 0)) ...[
          const SizedBox(height: 14),
          _buildPendingOnboardingBox(theme, labour),
        ],
        const SizedBox(height: 14),
        _sectionCard(
          theme,
          title: WorkforceStrings.currentSiteAssignment,
          children: [
            _stackedField(
              theme,
              WorkforceStrings.project,
              labour.project,
            ),
            _stackedField(
              theme,
              WorkforceStrings.siteLocation,
              labour.site,
            ),
            _stackedField(
              theme,
              WorkforceStrings.department,
              labour.department,
            ),
            _stackedField(
              theme,
              WorkforceStrings.supervisor,
              labour.assignedSupervisor,
            ),
            _stackedField(
              theme,
              WorkforceStrings.jobRole,
              labour.jobRole,
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPersonalTab(ThemeData theme, Labour labour) {
    final access = context.select((AuthBloc b) => b.state.access);
    final canViewSensitive = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourSensitiveView);
    final canEditProfile = !access.isLoaded ||
        access.hasOperation(OperationKeys.employeeProfileUpdate);
    final canUploadPhoto = !access.isLoaded ||
        access.hasOperation(OperationKeys.employeeProfileUpdate) ||
        access.hasOperation(OperationKeys.labourRecordCreate) ||
        access.hasPermission(PermissionKeys.employeeManage);
    final bloc = context.read<WorkforceBloc>();
    final rawRecord = bloc.state.selectedLabourRecord;
    final record = (rawRecord != null && rawRecord.id == labour.id)
        ? rawRecord
        : null;
    final emergencyContact = labour.emergencyContactName.isEmpty &&
            labour.emergencyContactNumber.isEmpty
        ? ''
        : (labour.emergencyContactNumber.isEmpty
            ? labour.emergencyContactName
            : '${labour.emergencyContactName} (${labour.emergencyContactNumber})');
    final identityDoc = labour.idDocType.isEmpty
        ? labour.idDocNumber
        : '${labour.idDocType}: ${labour.idDocNumber}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
      children: [
        if (canViewSensitive) ...[
          _sectionCard(
            theme,
            title: 'Contact',
            children: [
              _stackedField(
                theme,
                WorkforceStrings.mobileNumber,
                labour.mobileNumber,
              ),
              _stackedField(
                theme,
                WorkforceStrings.emergencyContact,
                emergencyContact,
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        _sectionCard(
          theme,
          title: 'Personal details',
          children: [
            if (canViewSensitive) ...[
              _stackedField(theme, WorkforceStrings.dateOfBirth, labour.dob),
              _stackedField(
                theme,
                WorkforceStrings.gender,
                _humanizeLabel(labour.gender),
              ),
              _stackedField(
                theme,
                WorkforceStrings.bloodGroup,
                labour.bloodGroup,
              ),
            ],
            _stackedField(
              theme,
              WorkforceStrings.identityDocument,
              identityDoc,
              showDivider: false,
            ),
          ],
        ),
        if (canViewSensitive) ...[
          const SizedBox(height: 14),
          _sectionCard(
            theme,
            title: 'Address',
            children: [
              _stackedField(
                theme,
                WorkforceStrings.currentCampAddress,
                labour.currentAddress,
              ),
              _stackedField(
                theme,
                WorkforceStrings.permanentAddress,
                labour.permanentAddress,
                showDivider: false,
              ),
            ],
          ),
        ],
        if (canUploadPhoto &&
            bloc.apiRepository != null &&
            record != null &&
            (record.photoUrl == null || record.photoUrl!.trim().isEmpty) &&
            (labour.photoUrl == null || labour.photoUrl!.trim().isEmpty)) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: bloc.state.isSubmittingOnboarding
                ? null
                : () async {
                    final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 85,
                      maxWidth: 1024,
                    );
                    if (picked != null && mounted) {
                      bloc.add(
                        UploadLabourPhotoApiEvent(record.id, picked.path),
                      );
                    }
                  },
            icon: bloc.state.isSubmittingOnboarding
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_a_photo_outlined, size: 16),
            label: Text(
              bloc.state.isSubmittingOnboarding
                  ? 'Uploading Photo...'
                  : 'Upload Worker Photo',
            ),
          ),
        ],
        if (canEditProfile && bloc.apiRepository != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: record == null
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => EditLabourProfileScreen(record: record),
                      ),
                    );
                  },
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text(WorkforceStrings.editProfileAction),
          ),
        ],
        if (labour.onboardingMissing.isNotEmpty ||
            (labour.onboardingPendingCount != null &&
                labour.onboardingPendingCount! > 0)) ...[
          const SizedBox(height: 14),
          _buildPendingOnboardingBox(theme, labour),
        ],
        if (bloc.apiRepository != null) ...[
          const SizedBox(height: 14),
          _buildDocumentsSection(
            theme: theme,
            labourId: record?.id ?? labour.id,
            canManageDocs: canUploadPhoto || canEditProfile,
          ),
        ],
      ],
    );
  }

  Widget _buildPendingOnboardingBox(ThemeData theme, Labour labour) {
    final pendingCount =
        labour.onboardingPendingCount ?? labour.onboardingMissing.length;
    return Card(
      elevation: 0,
      color: AppPalette.warning.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppPalette.warning.withValues(alpha: 0.35),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.pending_actions_rounded,
                  size: 18,
                  color: AppPalette.warning,
                ),
                const SizedBox(width: 8),
                Text(
                  'Pending Onboarding ($pendingCount)',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppPalette.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (labour.onboardingMissing.isEmpty)
              Text(
                '$pendingCount onboarding item(s) still pending.',
                style: const TextStyle(fontSize: 12.5),
              )
            else
              ...labour.onboardingMissing.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.radio_button_unchecked,
                        size: 14,
                        color: AppPalette.warning,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          m.label,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      if (m.category.isNotEmpty)
                        Text(
                          m.category,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentsSection({
    required ThemeData theme,
    required String labourId,
    required bool canManageDocs,
  }) {
    final wfState = context.watch<WorkforceBloc>().state;
    final docs = wfState.labourDocuments;
    final history = wfState.labourDocumentHistory;
    return Card(
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.folder_copy_outlined,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Documents (${docs.length})',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (canManageDocs)
                  FilledButton.tonalIcon(
                    onPressed: wfState.isUploadingDocument
                        ? null
                        : () => _showUploadDocumentSheet(labourId),
                    icon: const Icon(Icons.upload_file_rounded, size: 16),
                    label: const Text('Upload'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (wfState.isLoadingDocuments && docs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (docs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No documents uploaded yet.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              )
            else
              ...docs.map((doc) {
                final subtitleParts = <String>[
                  LabourDocument.formatType(doc.documentType),
                  if (doc.documentNumber != null &&
                      doc.documentNumber!.isNotEmpty)
                    doc.documentNumber!,
                  if (doc.expiryDate != null && doc.expiryDate!.isNotEmpty)
                    'Exp: ${doc.expiryDate!.split('T').first}',
                ];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.12),
                    child: Icon(
                      doc.isPdf
                          ? Icons.picture_as_pdf_rounded
                          : Icons.description_outlined,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  title: Text(
                    (doc.title != null && doc.title!.trim().isNotEmpty)
                        ? doc.title!
                        : LabourDocument.formatType(doc.documentType),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    subtitleParts.join(' • '),
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'View',
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        onPressed: () => _openDocumentPreview(labourId, doc),
                      ),
                      if (canManageDocs)
                        IconButton(
                          tooltip: 'Update',
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: wfState.isUploadingDocument
                              ? null
                              : () => _showUploadDocumentSheet(
                                    labourId,
                                    existing: doc,
                                  ),
                        ),
                    ],
                  ),
                  onTap: () => _openDocumentPreview(labourId, doc),
                );
              }),
            if (history.isNotEmpty) ...[
              const Divider(height: 16),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  'Document History (${history.length})',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                  ),
                ),
                children: history.map((h) {
                  final date = h.createdAt?.split('T').first ?? '';
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history_rounded, size: 18),
                    title: Text(
                      (h.title != null && h.title!.trim().isNotEmpty)
                          ? h.title!
                          : LabourDocument.formatType(h.documentType),
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    subtitle: Text(
                      '${LabourDocument.formatType(h.documentType)}${date.isNotEmpty ? ' • $date' : ''}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: IconButton(
                      tooltip: 'View',
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      onPressed: () => _openDocumentPreview(labourId, h),
                    ),
                    onTap: () => _openDocumentPreview(labourId, h),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmploymentTab(ThemeData theme, Labour labour) {
    final bloc = context.read<WorkforceBloc>();
    final wfState = context.watch<WorkforceBloc>().state;
    final access = context.select((AuthBloc b) => b.state.access);
    final canAssign = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourProjectAssign);
    final canIssueCard = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourCardIssue);
    final canViewSensitive = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourSensitiveView);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
      children: [
        _sectionCard(
          theme,
          title: 'Organisation',
          children: [
            _stackedField(
              theme,
              WorkforceStrings.contractor,
              _humanizeLabel(labour.contractor),
            ),
            _stackedField(
              theme,
              WorkforceStrings.subcontractor,
              labour.subcontractor.isNotEmpty ? labour.subcontractor : 'N/A',
            ),
            _stackedField(
              theme,
              WorkforceStrings.department,
              labour.department,
            ),
            _stackedField(
              theme,
              WorkforceStrings.assignedSupervisor,
              labour.assignedSupervisor,
              showDivider: false,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _sectionCard(
          theme,
          title: 'Role and skill',
          children: [
            _stackedField(
              theme,
              WorkforceStrings.skillCategory1,
              _humanizeLabel(labour.skillCategory),
            ),
            _stackedField(
              theme,
              WorkforceStrings.skillLevel,
              labour.skillLevel,
            ),
            _stackedField(
              theme,
              WorkforceStrings.jobRole,
              labour.jobRole,
            ),
            _stackedField(
              theme,
              WorkforceStrings.joiningDate,
              labour.joiningDate,
              showDivider: false,
            ),
          ],
        ),
        if (bloc.apiRepository != null) ...[
          const SizedBox(height: 14),
          if (canIssueCard) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (wfState.activeCard == null)
                  OutlinedButton.icon(
                    onPressed: () {
                      bloc.add(
                        IssueLabourCardApiEvent(
                          labourId: labour.id,
                          reason: 'Site card issuance',
                        ),
                      );
                    },
                    icon: const Icon(Icons.badge_outlined, size: 16),
                    label: const Text(WorkforceStrings.issueQrCardAction),
                  )
                else ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      final repo = bloc.apiRepository;
                      if (repo == null) return;
                      final shortId =
                          labour.id.substring(0, labour.id.length.clamp(0, 8));
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => DocumentViewerScreen(
                            title: '${labour.name} – Labour Card',
                            fileName: 'labour_card_$shortId.pdf',
                            isPdf: true,
                            isImage: false,
                            fetchBytes: () => repo.downloadCardPdfBytes(
                              labour.id,
                              includeContact: canViewSensitive,
                              includeAddress: canViewSensitive,
                            ),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                    label: const Text(WorkforceStrings.downloadCardPdfAction),
                  ),
                  TextButton(
                    onPressed: () {
                      bloc.add(
                        RevokeLabourCardApiEvent(
                          labourId: labour.id,
                          reason: 'Revoked by safety',
                          expectedVersion: wfState.activeCard!.version,
                        ),
                      );
                    },
                    child: Text(
                      WorkforceStrings.revokeQrCardAction,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
          ],
          _sectionCard(
            theme,
            title: WorkforceStrings.siteEngagementsTitle,
            children: [
              if (canAssign &&
                  wfState.sites.isNotEmpty &&
                  wfState.eligibleDepartments.isNotEmpty)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      final activeEng = wfState.engagements
                          .where((e) => e.isActive)
                          .firstOrNull;
                      bloc.add(
                        AssignLabourEngagementEvent(
                          labour.id,
                          CreateEngagementRequest(
                            siteId: wfState.sites.first.id,
                            departmentId: wfState.eligibleDepartments.first.id,
                            source: 'INDIVIDUAL',
                            endCurrentEngagementId: activeEng?.id,
                            endReason: activeEng != null ? 'TRANSFER' : null,
                            skillCategory: labour.skillCategory,
                            joiningDate: DateFormat('yyyy-MM-dd')
                                .format(DateTime.now()),
                            idempotencyKey: const Uuid().v4(),
                          ),
                        ),
                      );
                    },
                    child:
                        const Text(WorkforceStrings.assignTransferSiteAction),
                  ),
                ),
              if (wfState.engagements.isEmpty)
                Text(
                  '—',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                )
              else
                for (final eng in wfState.engagements)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${eng.siteName ?? wfState.sites.where((s) => s.id == eng.siteId).map((s) => s.name).firstOrNull ?? eng.siteId ?? ''} · ${eng.departmentName ?? wfState.eligibleDepartments.where((d) => d.id == eng.departmentId).map((d) => d.name).firstOrNull ?? eng.departmentId ?? ''}',
                    ),
                    subtitle: Text(
                      '${_humanizeLabel(eng.source)} · ${_humanizeLabel(eng.status)}',
                    ),
                    trailing: (canAssign && eng.isActive)
                        ? TextButton(
                            onPressed: () {
                              bloc.add(
                                EndLabourEngagementEvent(
                                  labourId: labour.id,
                                  engagementId: eng.id,
                                  note: 'Ended',
                                  expectedVersion: eng.version,
                                ),
                              );
                            },
                            child: Text(
                              WorkforceStrings.endEngagementAction,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          )
                        : null,
                  ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildAttendanceTab(ThemeData theme, Labour labour) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
      children: [
        _sectionCard(
          theme,
          title: WorkforceStrings.attendance,
          children: [
            _stackedField(
              theme,
              WorkforceStrings.todayAttendanceStatus,
              labour.attendanceStatus.label,
              trailingPill: _statusPill(theme, 'Today', AppPalette.warning),
            ),
            _stackedField(
              theme,
              WorkforceStrings.lastTvtSessionTime,
              labour.lastTvTDate,
            ),
            _stackedField(
              theme,
              WorkforceStrings.consecutiveAbsences,
              '${labour.consecutiveAbsences} days',
            ),
            _stackedField(
              theme,
              WorkforceStrings.geofenceVerification,
              '',
            ),
            _stackedField(
              theme,
              WorkforceStrings.txtDefaultTvtWindow,
              '',
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSafetyTab(ThemeData theme, Labour labour) {
    final isDark = theme.brightness == Brightness.dark;
    final inductionDone = labour.inductionStatus == InductionStatus.completed;
    final isMedExpired = _isDateExpired(labour.medicalValidUntil);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
      children: [
        _sectionCard(
          theme,
          title: 'Induction and medical',
          children: [
            _stackedField(
              theme,
              WorkforceStrings.safetyInduction,
              labour.inductionStatus.label,
              trailingPill: inductionDone
                  ? _statusPill(theme, 'Completed', AppPalette.success)
                  : _statusPill(theme, 'Action needed', AppPalette.warning),
            ),
            _stackedField(
              theme,
              WorkforceStrings.medicalExaminationDate,
              labour.medicalExamDate,
            ),
            _stackedField(
              theme,
              WorkforceStrings.medicalCertificateValidUntil,
              labour.medicalValidUntil,
              showDivider: false,
              trailingPill: isMedExpired
                  ? _statusPill(theme, 'Expired', AppPalette.danger)
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _sectionCard(
          theme,
          title: 'Issued PPE',
          children: [
            if (labour.issuedPpeList.isEmpty)
              Text(
                'No PPE issued yet.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (var i = 0; i < labour.issuedPpeList.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 18,
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: isDark ? 0.25 : 0.35,
                    ),
                  ),
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppPalette.success.withValues(
                          alpha: isDark ? 0.22 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: AppPalette.success,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        labour.issuedPpeList[i],
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    _statusPill(theme, 'Issued', AppPalette.success),
                  ],
                ),
              ],
          ],
        ),
      ],
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _statusPill(ThemeData theme, String label, Color tone) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: isDark ? 0.24 : 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: tone,
        ),
      ),
    );
  }

  Widget _sectionCard(
    ThemeData theme, {
    required String title,
    required List<Widget> children,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.35 : 0.42,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.04),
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
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _complianceRow(
    ThemeData theme,
    String title,
    String status, {
    required bool isOk,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    final tone = isOk ? AppPalette.success : AppPalette.warning;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: tone.withValues(alpha: isDark ? 0.22 : 0.13),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isOk ? Icons.check_rounded : Icons.warning_amber_rounded,
            size: 15,
            color: tone,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 6),
        _statusPill(theme, status, tone),
      ],
    );
  }

  Widget _stackedField(
    ThemeData theme,
    String label,
    String rawValue, {
    bool showDivider = true,
    Widget? trailingPill,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    final value = rawValue.trim().isEmpty || rawValue.trim() == '-'
        ? '—'
        : rawValue.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 1.5),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            if (trailingPill != null) ...[
              const SizedBox(width: 6),
              trailingPill,
            ],
          ],
        ),
        if (showDivider)
          Divider(
            height: 14,
            color: theme.colorScheme.outlineVariant.withValues(
              alpha: isDark ? 0.25 : 0.35,
            ),
          ),
      ],
    );
  }

  String _humanizeLabel(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty || cleaned == '-') return cleaned;
    if (cleaned.contains(' ')) return cleaned;
    return cleaned
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  bool _isDateExpired(String rawDate) {
    final trimmed = rawDate.trim();
    if (trimmed.isEmpty || trimmed == '-' || trimmed == '—') return false;
    final parsed = DateTime.tryParse(trimmed.split('T').first);
    if (parsed == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(parsed.year, parsed.month, parsed.day).isBefore(today);
  }

  Future<void> _showUploadDocumentSheet(
    String labourId, {
    LabourDocument? existing,
  }) async {
    String docType = existing?.documentType ?? 'AADHAAR';
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final numberCtrl =
        TextEditingController(text: existing?.documentNumber ?? '');
    final expiryCtrl = TextEditingController(
      text: existing?.expiryDate?.split('T').first ?? '',
    );
    String? pickedPath;
    String? pickedName;
    String? fileError;
    bool submitted = false;

    await AppBottomSheet.show<void>(
      context,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> handlePickImage(ImageSource source) async {
            final picked = await ImagePicker().pickImage(
              source: source,
              imageQuality: 85,
              maxWidth: 1600,
            );
            if (picked == null) return;
            final bytes = await File(picked.path).length();
            if (bytes > 10 * 1024 * 1024) {
              setSheetState(() => fileError = 'File must be <= 10 MB');
              return;
            }
            setSheetState(() {
              pickedPath = picked.path;
              pickedName = picked.name;
              fileError = null;
            });
          }

          Future<void> handlePickFile() async {
            final res = await FilePicker.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
            );
            final file = res?.files.singleOrNull;
            if (file?.path == null) return;
            final bytes = await File(file!.path!).length();
            if (bytes > 10 * 1024 * 1024) {
              setSheetState(() => fileError = 'File must be <= 10 MB');
              return;
            }
            setSheetState(() {
              pickedPath = file.path;
              pickedName = file.name;
              fileError = null;
            });
          }

          Future<void> pickExpiry() async {
            final now = DateTime.now();
            final initial = DateTime.tryParse(expiryCtrl.text.trim()) ?? now;
            final picked = await showDatePicker(
              context: ctx,
              initialDate: initial,
              firstDate: DateTime(2000),
              lastDate: DateTime(2050),
            );
            if (picked != null) {
              final y = picked.year.toString().padLeft(4, '0');
              final m = picked.month.toString().padLeft(2, '0');
              final d = picked.day.toString().padLeft(2, '0');
              setSheetState(() => expiryCtrl.text = '$y-$m-$d');
            }
          }

          return BlocConsumer<WorkforceBloc, WorkforceState>(
            listenWhen: (prev, curr) =>
                submitted &&
                prev.isUploadingDocument &&
                !curr.isUploadingDocument,
            listener: (context, state) {
              submitted = false;
              if (state.errorMessage == null && sheetCtx.mounted) {
                Navigator.pop(sheetCtx);
              }
            },
            builder: (context, wfState) {
              final isUploading = wfState.isUploadingDocument;
              return Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        existing == null
                            ? 'Upload Labour Document'
                            : 'Update Document',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: docType,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Document Type',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: LabourDocument.documentTypes
                            .map(
                              (t) => DropdownMenuItem<String>(
                                value: t,
                                child: Text(LabourDocument.formatType(t)),
                              ),
                            )
                            .toList(),
                        onChanged: isUploading
                            ? null
                            : (v) {
                                if (v != null) setSheetState(() => docType = v);
                              },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Title (Optional)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: numberCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Document Number (Optional)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: expiryCtrl,
                        readOnly: true,
                        onTap: pickExpiry,
                        decoration: const InputDecoration(
                          labelText: 'Expiry Date (Optional)',
                          hintText: 'YYYY-MM-DD',
                          suffixIcon:
                              Icon(Icons.calendar_today_outlined, size: 18),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: isUploading
                                ? null
                                : () => handlePickImage(ImageSource.camera),
                            icon:
                                const Icon(Icons.camera_alt_outlined, size: 16),
                            label: const Text('Camera'),
                          ),
                          OutlinedButton.icon(
                            onPressed: isUploading
                                ? null
                                : () => handlePickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined,
                                size: 16),
                            label: const Text('Gallery'),
                          ),
                          OutlinedButton.icon(
                            onPressed: isUploading ? null : handlePickFile,
                            icon: const Icon(Icons.picture_as_pdf_outlined,
                                size: 16),
                            label: const Text('PDF / File'),
                          ),
                        ],
                      ),
                      if (pickedName != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Selected: $pickedName',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.success,
                          ),
                        ),
                      ],
                      if (fileError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          fileError!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppPalette.danger,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 46,
                        child: FilledButton(
                          onPressed: (isUploading || pickedPath == null)
                              ? null
                              : () {
                                  submitted = true;
                                  context.read<WorkforceBloc>().add(
                                        UploadLabourDocumentApiEvent(
                                          labourId: labourId,
                                          filePath: pickedPath!,
                                          documentType: docType,
                                          title: titleCtrl.text.trim(),
                                          documentNumber:
                                              numberCtrl.text.trim(),
                                          expiryDate: expiryCtrl.text.trim(),
                                        ),
                                      );
                                },
                          child: isUploading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  existing == null
                                      ? 'Upload Document'
                                      : 'Update Document',
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openDocumentPreview(String labourId, LabourDocument doc) async {
    final repo = context.read<WorkforceBloc>().apiRepository;
    if (repo == null) return;
    final docId = doc.documentId ?? doc.id;
    final safeName = (doc.fileName != null && doc.fileName!.isNotEmpty)
        ? doc.fileName!
        : '${doc.documentType}_${docId.substring(0, docId.length.clamp(0, 8))}.${doc.isPdf ? 'pdf' : 'jpg'}';

    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: (doc.title != null && doc.title!.trim().isNotEmpty)
              ? doc.title!
              : LabourDocument.formatType(doc.documentType),
          fileName: safeName,
          isPdf: doc.isPdf,
          isImage: doc.isImage,
          downloadUrl: doc.downloadUrl,
          fetchBytes: () => repo.downloadLabourDocumentBytes(labourId, docId),
        ),
      ),
    );
  }
}
