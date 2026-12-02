import 'package:sarjan_construction/features/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_bloc.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_event.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_state.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_details_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/escalate_hazard_dialog.dart';
import 'package:uuid/uuid.dart';

class ReportHazardScreen extends StatefulWidget {
  final Hazard? initialDraft;

  const ReportHazardScreen({super.key, this.initialDraft});

  @override
  State<ReportHazardScreen> createState() => _ReportHazardScreenState();
}

class _ReportHazardScreenState extends State<ReportHazardScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _pendingIdempotencyKey;
  bool _awaitingSubmitResult = false;

  late final TextEditingController _titleController;
  late final TextEditingController _exactLocationController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _immediateControlsController;
  late final TextEditingController _remarksController;

  HazardCategory _category = HazardCategory.workingAtHeight;
  String _site = 'Sarjan Sky Tower';
  String _workArea = 'Tower A - High Rise Zone';
  HazardSeverity _severity = HazardSeverity.critical;
  HazardPriority _priority = HazardPriority.p1Immediate;
  String _workActivity = 'Concrete Pouring & Stripping';
  bool _workStoppageRequired = true;
  String _assignedEngineer = 'Kunal Dave';
  String _assignedEngineerId = 'eng_001';
  late DateTime _targetResolutionDate;
  final List<String> _selectedImmediateRisks = [
    'Fall from Height',
    'Falling Objects / Debris',
  ];
  final List<String> _attachedPhotos = [
    'assets/images/hazards/camera_capture_1.jpg',
  ];

  final List<String> _availableSites = [
    'Sarjan Sky Tower',
    'Metro Line Phase 4',
    'Riverfront Complex',
  ];

  final Map<String, List<String>> _workAreasBySite = {
    'Sarjan Sky Tower': [
      'Tower A - High Rise Zone',
      'Tower B - Foundation Zone',
      'Basement Excavation Bay',
    ],
    'Metro Line Phase 4': [
      'North Terminal Pier 12',
      'Underground Station Pier 4',
    ],
    'Riverfront Complex': [
      'Commercial Plaza Block 1',
      'Parking Deck Deck C',
    ],
  };

  final List<String> _activities = [
    'Concrete Pouring & Stripping',
    'Scaffolding & Cladding',
    'Steel Fixing & Rebar',
    'Electrical Cabling & Termination',
    'Excavation & Trenching',
    'Crane Lifting & Rigging',
    'Plumbing & Dewatering',
    'Masonry & Brickwork',
    'Housekeeping & Waste Removal',
  ];

  final List<String> _allRisks = [
    'Fall from Height',
    'Electrocution',
    'Structural Collapse',
    'Falling Objects / Debris',
    'Trench / Cave-in',
    'Fire / Explosion Risk',
    'Machinery Entrapment',
    'Chemical / Toxic Fumes',
  ];

  final List<Map<String, String>> _engineers = [
    {'name': 'Kunal Dave', 'id': 'eng_001', 'specialty': 'Civil & Structural'},
    {'name': 'Amit Sharma', 'id': 'eng_002', 'specialty': 'MEP & Electrical'},
    {'name': 'Rahul Verma', 'id': 'eng_003', 'specialty': 'Geotech & Trenching'},
    {'name': 'Pooja Mehta', 'id': 'eng_004', 'specialty': 'QA/QC & Finishing'},
    {'name': 'Unassigned', 'id': '', 'specialty': 'Pending Triage'},
  ];

  @override
  void initState() {
    super.initState();
    final d = widget.initialDraft;
    _titleController = TextEditingController(text: d?.title ?? '');
    _exactLocationController =
        TextEditingController(text: d?.exactLocation ?? 'Level 14 Grid C-12');
    _descriptionController =
        TextEditingController(text: d?.description ?? '');
    _immediateControlsController =
        TextEditingController(text: d?.immediateControls ?? '');
    _remarksController =
        TextEditingController(text: d?.additionalRemarks ?? '');

    if (d != null) {
      _category = d.category;
      _site = d.site;
      _workArea = d.workArea;
      _severity = d.severity;
      _priority = d.priority;
      _workStoppageRequired = d.workStoppageRequired;
      _assignedEngineer = d.assignedSiteEngineer ?? 'Kunal Dave';
      _targetResolutionDate = d.targetResolutionDate;
    } else {
      _targetResolutionDate =
          DateTime.now().add(const Duration(hours: 24));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _exactLocationController.dispose();
    _descriptionController.dispose();
    _immediateControlsController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _onSeverityChanged(HazardSeverity newSev) {
    setState(() {
      _severity = newSev;

      if (_severity == HazardSeverity.critical) {
        _workStoppageRequired = true;
        _priority = HazardPriority.p1Immediate;
        _targetResolutionDate = DateTime.now().add(const Duration(hours: 12));
      } else if (_severity == HazardSeverity.high) {
        _priority = HazardPriority.p2High;
        _targetResolutionDate = DateTime.now().add(const Duration(hours: 24));
      } else if (_severity == HazardSeverity.medium) {
        _priority = HazardPriority.p3Normal;
        _targetResolutionDate = DateTime.now().add(const Duration(days: 2));
      } else {
        _priority = HazardPriority.p4Low;
        _targetResolutionDate = DateTime.now().add(const Duration(days: 5));
      }
    });
  }

  Future<void> _pickTargetDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _targetResolutionDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_targetResolutionDate),
      );
      if (pickedTime != null) {
        setState(() {
          _targetResolutionDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _saveDraft(AuthUser user) {
    final draft = Hazard(
      id: widget.initialDraft?.id ?? '',
      title: _titleController.text.trim().isNotEmpty
          ? _titleController.text.trim()
          : 'Untitled Draft Hazard',
      category: _category,
      site: _site,
      workArea: _workArea,
      exactLocation: _exactLocationController.text.trim(),
      description: _descriptionController.text.trim(),
      severity: _severity,
      priority: _priority,
      immediateRisks: _selectedImmediateRisks,
      workActivity: _workActivity,
      reportedBy: user.name,
      reportedByRole: user.role,
      reportedAt: DateTime.now(),
      attachments: _attachedPhotos,
      immediateControls: _immediateControlsController.text.trim(),
      workStoppageRequired: _workStoppageRequired,
      assignedSiteEngineer:
          _assignedEngineer == 'Unassigned' ? null : _assignedEngineer,
      assignedEngineerId:
          _assignedEngineerId.isNotEmpty ? _assignedEngineerId : null,
      targetResolutionDate: _targetResolutionDate,
      additionalRemarks: _remarksController.text.trim(),
      workflowStatus: HazardWorkflowStatus.draft,
      isDraft: true,
    );

    context.read<HazardBloc>().add(SaveDraftEvent(draft));
    Navigator.of(context).pop();
  }

  void _submitHazard(AuthUser user) {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(SafetyHazardStrings.pleaseCorrectTheHighlightedFieldsBeforeS),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    final anchor = user.resolveAttendanceAnchor();
    final resolvedSiteId =
        anchor.siteId ?? user.siteId ?? user.primaryDepartment?.siteId;
    final resolvedSiteName =
        anchor.siteName ?? user.siteName ?? _site;

    final hazard = Hazard(
      id: widget.initialDraft?.id ?? '',
      title: _titleController.text.trim(),
      category: _category,
      siteId: resolvedSiteId,
      site: resolvedSiteName,
      workArea: _workArea,
      exactLocation: _exactLocationController.text.trim(),
      description: _descriptionController.text.trim(),
      severity: _severity,
      priority: _priority,
      immediateRisks: _selectedImmediateRisks,
      workActivity: _workActivity,
      reportedBy: user.name,
      reportedByRole: user.role,
      reportedAt: DateTime.now(),
      attachments: _attachedPhotos,
      immediateControls: _immediateControlsController.text.trim(),
      workStoppageRequired: _workStoppageRequired,
      assignedSiteEngineer:
          _assignedEngineer == 'Unassigned' ? null : _assignedEngineer,
      assignedEngineerId:
          _assignedEngineerId.isNotEmpty ? _assignedEngineerId : null,
      targetResolutionDate: _targetResolutionDate,
      additionalRemarks: _remarksController.text.trim(),
      workflowStatus: _assignedEngineer != 'Unassigned'
          ? HazardWorkflowStatus.assigned
          : HazardWorkflowStatus.reported,
      resolutionStatus: _assignedEngineer != 'Unassigned'
          ? ResolutionStatus.assigned
          : ResolutionStatus.pendingAssignment,
    );

    _pendingIdempotencyKey ??= const Uuid().v4();
    setState(() => _awaitingSubmitResult = true);
    context.read<HazardBloc>().add(
          ReportHazardEvent(hazard, idempotencyKey: _pendingIdempotencyKey),
        );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppPalette.success.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: AppPalette.success),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                SafetyHazardStrings.hazardSubmitted,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              SafetyHazardStrings.yourSafetyHazardHasBeenLoggedIntoTheRegi,
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Title: ${_titleController.text.trim()}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('Assigned to: $_assignedEngineer',
                      style: const TextStyle(fontSize: 12)),
                  Text(
                    'Target Date: ${DateFormat('dd MMM yyyy, hh:mm a').format(_targetResolutionDate)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text(SafetyHazardStrings.backToRegister),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();

              final state = context.read<HazardBloc>().state;
              if (state.selectedHazard != null) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HazardDetailsScreen(
                      hazardId: state.selectedHazard!.id,
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text(SafetyHazardStrings.viewRecord),
          ),
        ],
      ),
    );
  }

  void _showEscalateDialog(AuthUser user) {
    final tempHazard = Hazard(
      id: 'NEW-HAZARD',
      title: _titleController.text.trim().isNotEmpty
          ? _titleController.text.trim()
          : 'Pending Hazard',
      category: _category,
      site: _site,
      workArea: _workArea,
      exactLocation: _exactLocationController.text.trim(),
      description: _descriptionController.text.trim(),
      severity: _severity,
      priority: _priority,
      reportedBy: user.name,
      reportedByRole: user.role,
      reportedAt: DateTime.now(),
      immediateControls: _immediateControlsController.text.trim(),
      targetResolutionDate: _targetResolutionDate,
    );

    showDialog<void>(
      context: context,
      builder: (_) => EscalateHazardDialog(
        hazard: tempHazard,
        onEscalate: (reason) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Hazard marked for priority management escalation: $reason'),
              backgroundColor: AppPalette.danger,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final nowFormatted =
        DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    return BlocListener<HazardBloc, HazardState>(
      listener: (context, hazardState) {
        if (!_awaitingSubmitResult || hazardState.isSubmitting) return;
        if (hazardState.errorMessage != null) {
          setState(() => _awaitingSubmitResult = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(hazardState.errorMessage!),
              backgroundColor: AppPalette.danger,
            ),
          );
          context.read<HazardBloc>().add(const ClearHazardMessages());
        } else if (hazardState.successMessage != null) {
          setState(() {
            _awaitingSubmitResult = false;
            _pendingIdempotencyKey = null;
          });
          context.read<HazardBloc>().add(const ClearHazardMessages());
          _showSuccessDialog(context);
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          final currentUser = authState.user ?? const AuthUser.empty();

          return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Flexible(
                      child: Text(
                        AppStrings.reportHazardTitle,
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color:
                            theme.colorScheme.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        AppStrings.screenIdSafety024,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const Text(
                  SafetyHazardStrings.safetyHazardIdentificationResolutionLog,
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
            actions: [

              TextButton.icon(
                onPressed: () => _saveDraft(currentUser),
                icon: const Icon(Icons.bookmark_border_rounded, size: 16),
                label: const Text(SafetyHazardStrings.draft, style: TextStyle(fontSize: 12)),
              ),

              IconButton(
                icon: const Icon(Icons.campaign_outlined,
                    color: AppPalette.danger),
                tooltip: SafetyHazardStrings.escalateHazard,
                onPressed: () => _showEscalateDialog(currentUser),
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        child: Text(
                          currentUser.name.isNotEmpty
                              ? currentUser.name[0]
                              : 'S',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    currentUser.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    currentUser.role,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Reported At: $nowFormatted (System-Generated)',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                _buildSectionHeader(
                    '1. Hazard Identification', Icons.warning_amber_rounded),
                const SizedBox(height: 10),

                AppTextField(
                  controller: _titleController,
                  labelText: SafetyHazardStrings.hazardTitle,
                  hintText: SafetyHazardStrings.eGMissingSafetyNetUnderCantileverScaffold,
                  prefixIcon: Icons.title_rounded,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return SafetyHazardStrings.pleaseEnterHazardTitle;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 14),

                _buildFieldLabel(SafetyHazardStrings.hazardCategory),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<HazardCategory>(
                      value: _category,
                      isExpanded: true,
                      items: HazardCategory.values.map((cat) {
                        return DropdownMenuItem<HazardCategory>(
                          value: cat,
                          child: Text(cat.label,
                              style: const TextStyle(fontSize: 13.5)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _category = val);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                AppTextField(
                  controller: _descriptionController,
                  labelText: SafetyHazardStrings.hazardDescription,
                  hintText:
                      SafetyHazardStrings.describeTheUnsafeConditionExposedWorkersAn,
                  maxLines: 4,
                  prefixIcon: Icons.description_outlined,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return SafetyHazardStrings.pleaseProvideADetailedDescription;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                _buildSectionHeader(
                    '2. Site Location & Activity', Icons.location_on_outlined),
                const SizedBox(height: 10),

                _buildFieldLabel(SafetyHazardStrings.authorizedSite),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _site,
                      isExpanded: true,
                      items: _availableSites.map((site) {
                        return DropdownMenuItem<String>(
                          value: site,
                          child: Text(site,
                              style: const TextStyle(fontSize: 13.5)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _site = val;
                            _workArea = _workAreasBySite[_site]?.first ?? '';
                          });
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                _buildFieldLabel(SafetyHazardStrings.workAreaLocation),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _workArea,
                      isExpanded: true,
                      items: (_workAreasBySite[_site] ?? []).map((area) {
                        return DropdownMenuItem<String>(
                          value: area,
                          child: Text(area,
                              style: const TextStyle(fontSize: 13.5)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _workArea = val);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _exactLocationController,
                        labelText: SafetyHazardStrings.exactLocation,
                        hintText: SafetyHazardStrings.eGGridC4NearColumn12,
                        prefixIcon: Icons.pin_drop_outlined,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return SafetyHazardStrings.specifyExactLocation;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: IconButton.filledTonal(
                        icon: const Icon(Icons.my_location_rounded),
                        tooltip: SafetyHazardStrings.captureGpsTagBay,
                        onPressed: () {
                          setState(() {
                            _exactLocationController.text =
                                'Grid C-12 (GPS: 23.0225° N, 72.5714° E)';
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(SafetyHazardStrings.siteBayGpsCoordinatesTagged),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                _buildFieldLabel(SafetyHazardStrings.workActivityOptional),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _workActivity,
                      isExpanded: true,
                      items: _activities.map((act) {
                        return DropdownMenuItem<String>(
                          value: act,
                          child: Text(act,
                              style: const TextStyle(fontSize: 13.5)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _workActivity = val);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                _buildSectionHeader(
                    '3. Risk Assessment & Severity', Icons.shield_outlined),
                const SizedBox(height: 10),

                _buildFieldLabel(SafetyHazardStrings.severitySiteSafetyProcedureStandard),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _severityColor(_severity).withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<HazardSeverity>(
                      value: _severity,
                      isExpanded: true,
                      items: HazardSeverity.values.map((sev) {
                        return DropdownMenuItem<HazardSeverity>(
                          value: sev,
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: _severityColor(sev),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                sev.label,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: _severityColor(sev),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) _onSeverityChanged(val);
                      },
                    ),
                  ),
                ),

                if (_severity == HazardSeverity.critical) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppPalette.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppPalette.danger.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: AppPalette.danger, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            SafetyHazardStrings.policyNoticeCriticalHazardPosesImminentL,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppPalette.danger,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                _buildFieldLabel(SafetyHazardStrings.immediateRisksCheckAllThatApply),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _allRisks.map((risk) {
                    final isChecked = _selectedImmediateRisks.contains(risk);
                    return FilterChip(
                      label: Text(risk, style: const TextStyle(fontSize: 12)),
                      selected: isChecked,
                      selectedColor:
                          theme.colorScheme.primary.withValues(alpha: 0.2),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedImmediateRisks.add(risk);
                          } else {
                            _selectedImmediateRisks.remove(risk);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _workStoppageRequired
                        ? AppPalette.danger.withValues(alpha: 0.08)
                        : Colors.grey.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _workStoppageRequired
                          ? AppPalette.danger.withValues(alpha: 0.4)
                          : Colors.grey.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.front_hand_rounded,
                        color: _workStoppageRequired
                            ? AppPalette.danger
                            : Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              SafetyHazardStrings.workStoppageRequired,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13.5),
                            ),
                            Text(
                              SafetyHazardStrings.suspendZoneActivityUntilEngineerResolves,
                              style: TextStyle(
                                  fontSize: 11.5, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _workStoppageRequired,
                        activeThumbColor: AppPalette.danger,
                        onChanged: (val) {
                          setState(() => _workStoppageRequired = val);
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                _buildSectionHeader(
                    '4. Immediate Controls & Evidence', Icons.camera_alt_outlined),
                const SizedBox(height: 10),

                AppTextField(
                  controller: _immediateControlsController,
                  labelText: SafetyHazardStrings.immediateControlMeasuresTaken,
                  hintText:
                      SafetyHazardStrings.eGCordonedWithRedTapeEvacuatedCrewAppliedL,
                  maxLines: 3,
                  prefixIcon: Icons.handyman_outlined,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return SafetyHazardStrings.documentWhatImmediateActionsSecuredTheSite;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 14),

                _buildFieldLabel(SafetyHazardStrings.photosVideosEvidence),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [

                      InkWell(
                        onTap: () {
                          setState(() {
                            _attachedPhotos.add(
                              'assets/images/hazards/capture_${_attachedPhotos.length + 1}.jpg',
                            );
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(SafetyHazardStrings.photoAttachedFromSiteCamera),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.3),
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined,
                                  color: theme.colorScheme.primary, size: 24),
                              const SizedBox(height: 4),
                              Text(
                                SafetyHazardStrings.addPhoto,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      ..._attachedPhotos.asMap().entries.map((entry) {
                        final idx = entry.key;
                        return Stack(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white10
                                    : Colors.grey.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.image_outlined,
                                      size: 30, color: Colors.grey),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Img #${idx + 1}',
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              top: 2,
                              right: 10,
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _attachedPhotos.removeAt(idx);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      size: 12, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                _buildSectionHeader(SafetyHazardStrings.txt5EngineerAssignmentSla,
                    Icons.engineering_outlined),
                const SizedBox(height: 10),

                _buildFieldLabel(SafetyHazardStrings.assignedSiteEngineer),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _assignedEngineer,
                      isExpanded: true,
                      items: _engineers.map((eng) {
                        return DropdownMenuItem<String>(
                          value: eng['name']!,
                          child: Text(
                            '${eng['name']!} (${eng['specialty']!})',
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final chosen =
                              _engineers.firstWhere((e) => e['name'] == val);
                          setState(() {
                            _assignedEngineer = val;
                            _assignedEngineerId = chosen['id']!;
                          });
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                _buildFieldLabel(SafetyHazardStrings.targetResolutionDateTime),
                InkWell(
                  onTap: _pickTargetDateTime,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_rounded,
                            size: 18, color: theme.colorScheme.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            DateFormat('dd MMMM yyyy, hh:mm a')
                                .format(_targetResolutionDate),
                            style: const TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const Icon(Icons.edit_outlined,
                            size: 16, color: Colors.grey),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                AppTextField(
                  controller: _remarksController,
                  labelText: SafetyHazardStrings.additionalRemarks,
                  hintText:
                      SafetyHazardStrings.specialEquipmentRequiredWeatherConditionsP,
                  maxLines: 2,
                  prefixIcon: Icons.notes_rounded,
                ),

                const SizedBox(height: 30),

                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        onPressed: () => _saveDraft(currentUser),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(SafetyHazardStrings.saveDraft),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        text: SafetyHazardStrings.submitHazard,
                        icon: Icons.send_rounded,
                        isLoading: _awaitingSubmitResult,
                        onPressed: () => _submitHazard(currentUser),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }

  Color _severityColor(HazardSeverity severity) {
    switch (severity) {
      case HazardSeverity.critical:
        return AppPalette.danger;
      case HazardSeverity.high:
        return const Color(0xFFF97316);
      case HazardSeverity.medium:
        return AppPalette.warning;
      case HazardSeverity.low:
        return AppPalette.info;
    }
  }
}
