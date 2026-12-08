import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/digital_labour_card_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/edit_labour_profile_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/labour_re_onboarding_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/labour_photo_widget.dart';
import 'package:uuid/uuid.dart';

class LabourDetailsScreen extends StatefulWidget {
  final Labour labour;

  const LabourDetailsScreen({
    super.key,
    required this.labour,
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
    _tabController = TabController(length: 5, vsync: this);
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
    final isDark = theme.brightness == Brightness.dark;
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
      appBar: AppBar(
        title: Text(labour.name),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.badge_rounded),
            tooltip: WorkforceStrings.digitalLabourCard,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => DigitalLabourCardScreen(labour: labour),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (val) {
              if (val == 'card') {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => DigitalLabourCardScreen(labour: labour),
                  ),
                );
              } else if (val == 'reonboard') {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => LabourReonboardingScreen(labour: labour),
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
                  access.hasOperation(OperationKeys.labourProjectAssign);
              return [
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
                        Icon(Icons.block_rounded,
                            color: AppPalette.danger, size: 18),
                        SizedBox(width: 8),
                        Text(WorkforceStrings.deactivateCard,
                            style: TextStyle(color: AppPalette.danger)),
                      ],
                    ),
                  ),
              ];
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (wfBloc.state.isLoadingDetail ||
                wfBloc.state.isSubmittingOnboarding)
              const LinearProgressIndicator(minHeight: 3),

            Container(
              padding: const EdgeInsets.all(16),
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              child: Row(
                children: [
                  LabourPhotoAvatar(
                    key: ValueKey(
                        '${labour.photoDocumentId ?? ''}|${labour.photoUrl ?? ''}'),
                    name: labour.name,
                    photoUrl: labour.photoUrl,
                    size: 56,
                    isCircular: true,
                    backgroundColor: theme.colorScheme.primary,
                    textColor: Colors.white,
                    fontSize: 22,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                labour.idDocNumber.isNotEmpty
                                    ? labour.idDocNumber
                                    : labour.id,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: labour.cardStatus == LabourCardStatus.active
                                    ? AppPalette.success.withValues(alpha: 0.12)
                                    : AppPalette.danger.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                labour.cardStatus.label.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color:
                                      labour.cardStatus == LabourCardStatus.active
                                          ? AppPalette.success
                                          : AppPalette.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          labour.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${labour.skillCategory} • ${labour.contractor}',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor:
                  theme.colorScheme.onSurface.withValues(alpha: 0.6),
              indicatorColor: theme.colorScheme.primary,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: const [
                Tab(text: WorkforceStrings.overview),
                Tab(text: WorkforceStrings.personal),
                Tab(text: WorkforceStrings.employment),
                Tab(text: WorkforceStrings.attendance),
                Tab(text: WorkforceStrings.safetyPpe),
              ],
            ),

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
      ),
    );
  }

  Widget _buildOverviewTab(ThemeData theme, Labour labour) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [

        Card(
          elevation: 0,
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  WorkforceStrings.siteAccessComplianceChecks,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _checkRow('Safety Induction', labour.inductionStatus.label,
                    labour.inductionStatus == InductionStatus.completed),
                const SizedBox(height: 8),
                _checkRow('Medical Fitness', labour.medicalStatus.label,
                    labour.medicalStatus == MedicalStatus.valid),
                const SizedBox(height: 8),
                _checkRow('PPE Compliance',
                    labour.ppeCompliance ? WorkforceStrings.compliant : WorkforceStrings.nonCompliant,
                    labour.ppeCompliance),
                const SizedBox(height: 8),
                _checkRow('Labour Card', labour.cardStatus.label,
                    labour.cardStatus == LabourCardStatus.active),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        Card(
          elevation: 0,
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  WorkforceStrings.currentSiteAssignment,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _infoTile(WorkforceStrings.project,
                    labour.project.isNotEmpty ? labour.project : '-'),
                _infoTile(WorkforceStrings.siteLocation,
                    labour.site.isNotEmpty ? labour.site : '-'),
                _infoTile(WorkforceStrings.department,
                    labour.department.isNotEmpty ? labour.department : '-'),
                _infoTile(WorkforceStrings.supervisor,
                    labour.assignedSupervisor.isNotEmpty ? labour.assignedSupervisor : '-'),
                _infoTile(WorkforceStrings.jobRole,
                    labour.jobRole.isNotEmpty ? labour.jobRole : '-'),
              ],
            ),
          ),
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
    final record = bloc.state.selectedLabourRecord;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (canViewSensitive) ...[
          _infoTile(WorkforceStrings.mobileNumber, labour.mobileNumber),
          _infoTile(
            WorkforceStrings.emergencyContact,
            labour.emergencyContactName.isEmpty &&
                    labour.emergencyContactNumber.isEmpty
                ? '-'
                : (labour.emergencyContactNumber.isEmpty
                    ? labour.emergencyContactName
                    : '${labour.emergencyContactName} (${labour.emergencyContactNumber})'),
          ),
          _infoTile(WorkforceStrings.dateOfBirth, labour.dob),
          _infoTile(WorkforceStrings.gender, labour.gender),
          _infoTile(WorkforceStrings.bloodGroup, labour.bloodGroup),
          _infoTile(WorkforceStrings.currentCampAddress, labour.currentAddress),
          _infoTile(WorkforceStrings.permanentAddress, labour.permanentAddress),
        ],
        _infoTile(
          WorkforceStrings.identityDocument,
          labour.idDocType.isEmpty
              ? labour.idDocNumber
              : '${labour.idDocType}: ${labour.idDocNumber}',
        ),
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
        if (canEditProfile && bloc.apiRepository != null && record != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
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
      ],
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
      padding: const EdgeInsets.all(16),
      children: [
        _infoTile(WorkforceStrings.contractor, labour.contractor),
        _infoTile(WorkforceStrings.subcontractor,
            labour.subcontractor.isNotEmpty ? labour.subcontractor : '-'),
        _infoTile(WorkforceStrings.department,
            labour.department.isNotEmpty ? labour.department : '-'),
        _infoTile(WorkforceStrings.skillCategory1, labour.skillCategory),
        _infoTile(WorkforceStrings.skillLevel,
            labour.skillLevel.isNotEmpty ? labour.skillLevel : '-'),
        _infoTile(WorkforceStrings.jobRole,
            labour.jobRole.isNotEmpty ? labour.jobRole : '-'),
        _infoTile(WorkforceStrings.joiningDate,
            labour.joiningDate.isNotEmpty ? labour.joiningDate : '-'),
        _infoTile(WorkforceStrings.assignedSupervisor,
            labour.assignedSupervisor.isNotEmpty ? labour.assignedSupervisor : '-'),
        if (bloc.apiRepository != null) ...[
          const SizedBox(height: 16),
          if (canIssueCard) ...[
            Row(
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
                      bloc.add(
                        DownloadLabourCardPdfApiEvent(
                          labourId: labour.id,
                          includeContact: canViewSensitive,
                          includeAddress: canViewSensitive,
                        ),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                    label: const Text(WorkforceStrings.downloadCardPdfAction),
                  ),
                  const SizedBox(width: 8),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  WorkforceStrings.siteEngagementsTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (canAssign && wfState.sites.isNotEmpty && wfState.eligibleDepartments.isNotEmpty)
                TextButton(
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
                          joiningDate:
                              DateFormat('yyyy-MM-dd').format(DateTime.now()),
                          idempotencyKey: const Uuid().v4(),
                        ),
                      ),
                    );
                  },
                  child: const Text(WorkforceStrings.assignTransferSiteAction),
                ),
            ],
          ),
          for (final eng in wfState.engagements)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${eng.siteName ?? wfState.sites.where((s) => s.id == eng.siteId).map((s) => s.name).firstOrNull ?? eng.siteId ?? ''} · ${eng.departmentName ?? wfState.eligibleDepartments.where((d) => d.id == eng.departmentId).map((d) => d.name).firstOrNull ?? eng.departmentId ?? ''}',
              ),
              subtitle: Text('${eng.source} · ${eng.status}'),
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
      ],
    );
  }

  Widget _buildAttendanceTab(ThemeData theme, Labour labour) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoTile(WorkforceStrings.todayAttendanceStatus, labour.attendanceStatus.label),
        _infoTile(WorkforceStrings.lastTvtSessionTime,
            labour.lastTvTDate.isNotEmpty ? labour.lastTvTDate : '-'),
        _infoTile(WorkforceStrings.consecutiveAbsences, '${labour.consecutiveAbsences} Days'),
        _infoTile(WorkforceStrings.geofenceVerification, '-'),
        _infoTile(WorkforceStrings.txtDefaultTvtWindow, '-'),
      ],
    );
  }

  Widget _buildSafetyTab(ThemeData theme, Labour labour) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoTile(
          WorkforceStrings.safetyInduction,
          labour.inductionStatus.label,
        ),
        _infoTile(WorkforceStrings.medicalExaminationDate,
            labour.medicalExamDate.isNotEmpty ? labour.medicalExamDate : '-'),
        _infoTile(WorkforceStrings.medicalCertificateValidUntil,
            labour.medicalValidUntil.isNotEmpty ? labour.medicalValidUntil : '-'),
        const SizedBox(height: 12),
        const Text(
          WorkforceStrings.issuedPersonalProtectiveEquipmentPpe,
          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (labour.issuedPpeList.isEmpty)
          const Text('-', style: TextStyle(fontSize: 12.5))
        else
          ...labour.issuedPpeList.map(
            (ppe) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      size: 16, color: AppPalette.success),
                  const SizedBox(width: 8),
                  Text(ppe, style: const TextStyle(fontSize: 12.5)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _checkRow(String title, String status, bool isValid) {
    final color = isValid ? AppPalette.success : AppPalette.warning;
    return Row(
      children: [
        Icon(isValid ? Icons.check_circle_rounded : Icons.warning_rounded,
            size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 12.5)),
        ),
        Text(
          status,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(height: 16),
        ],
      ),
    );
  }
}
