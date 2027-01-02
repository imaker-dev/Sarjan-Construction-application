import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/enums/blood_group.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/create_contractor_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/labour_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_validators.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:uuid/uuid.dart';

class NewLabourRegistrationScreen extends StatefulWidget {
  const NewLabourRegistrationScreen({super.key});

  @override
  State<NewLabourRegistrationScreen> createState() =>
      _NewLabourRegistrationScreenState();
}

class _NewLabourRegistrationScreenState
    extends State<NewLabourRegistrationScreen> {
  int _currentStep = 0;
  String? _navigatedRecordId;

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _dobController = TextEditingController();
  final _genderController = TextEditingController(text: WorkforceStrings.male);
  BloodGroup? _selectedBloodGroup;
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _currentAddressController = TextEditingController();
  final _permAddressController = TextEditingController();
  final _idTypeController = TextEditingController(text: WorkforceStrings.aadhaarCard);
  final _idNumberController = TextEditingController();

  String _selectedSkill = 'SKILLED';
  String _selectedSkillLevel = 'Skilled / Grade A';
  String _selectedEngagementType = 'DAILY_WAGE';
  String _selectedSource = 'INDIVIDUAL';
  String? _selectedSiteId;
  String? _selectedDepartmentId;
  String? _selectedContractorId;
  XFile? _pickedPhoto;
  String _idempotencyKey = const Uuid().v4();
  String _selectedGender = 'MALE';
  final _departmentController = TextEditingController();
  final _tradeController = TextEditingController();
  final _jobRoleController = TextEditingController();
  final _supervisorController = TextEditingController();
  final _joiningDateController = TextEditingController(
    text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
  );

  @override
  void initState() {
    super.initState();
    final bloc = context.read<WorkforceBloc>();
    if (bloc.apiRepository != null) {
      bloc.add(const LoadOnboardingDependenciesEvent());
    }
  }

  bool _medicalExamRequired = true;
  String _medicalFitnessStatus = 'Valid';
  final _medicalValidUntilController = TextEditingController(text: WorkforceStrings.txt20271028);

  bool _inductionRequired = true;
  final Map<String, bool> _ppeChecklist = {
    'Safety Helmet': true,
    'High-vis Reflective Vest': true,
    'Safety Shoes (Steel Toe)': true,
    'Work Gloves': true,
    'Safety Goggles': false,
    'Full Body Harness': false,
  };

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _currentAddressController.dispose();
    _permAddressController.dispose();
    _idTypeController.dispose();
    _idNumberController.dispose();
    _departmentController.dispose();
    _tradeController.dispose();
    _jobRoleController.dispose();
    _supervisorController.dispose();
    _joiningDateController.dispose();
    _medicalValidUntilController.dispose();
    super.dispose();
  }

  void _submitRegistration() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(WorkforceStrings.pleaseEnterWorkerFullName),
          backgroundColor: AppPalette.danger,
        ),
      );
      setState(() => _currentStep = 0);
      return;
    }

    final bloc = context.read<WorkforceBloc>();
    if (bloc.apiRepository != null) {
      if (_selectedSiteId == null || _selectedDepartmentId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(WorkforceStrings.selectSiteAndDeptPrompt),
            backgroundColor: AppPalette.danger,
          ),
        );
        setState(() => _currentStep = 1);
        return;
      }
      if (_selectedSource != 'INDIVIDUAL' && _selectedContractorId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(WorkforceStrings.selectContractorPrompt),
            backgroundColor: AppPalette.danger,
          ),
        );
        setState(() => _currentStep = 1);
        return;
      }

      final profile = LabourProfilePayload(
        dateOfBirth: _dobController.text.trim().isEmpty
            ? null
            : _dobController.text.trim(),
        gender: _selectedGender,
        bloodGroup: _selectedBloodGroup?.apiValue,
        currentAddress: _currentAddressController.text.trim().isEmpty
            ? null
            : _currentAddressController.text.trim(),
        permanentAddress: _permAddressController.text.trim().isEmpty
            ? null
            : _permAddressController.text.trim(),
      );

      final request = RegisterLabourRequest(
        siteId: _selectedSiteId!,
        departmentId: _selectedDepartmentId!,
        source: _selectedSource,
        contractorId:
            _selectedSource == 'INDIVIDUAL' ? null : _selectedContractorId,
        displayName: _nameController.text.trim(),
        engagementType: _selectedEngagementType,
        skillCategory: _selectedSkill,
        skillLevel: _selectedSkillLevel,
        tradeCategory: _tradeController.text.trim().isEmpty
            ? null
            : _tradeController.text.trim(),
        jobRole: _jobRoleController.text.trim().isEmpty
            ? null
            : _jobRoleController.text.trim(),
        joiningDate: _joiningDateController.text.trim(),
        contactPhone: _mobileController.text.trim().isEmpty
            ? null
            : _mobileController.text.trim(),
        emergencyContactName: _emergencyNameController.text.trim().isEmpty
            ? null
            : _emergencyNameController.text.trim(),
        emergencyContactPhone: _emergencyPhoneController.text.trim().isEmpty
            ? null
            : _emergencyPhoneController.text.trim(),
        profile: profile.isEmpty ? null : profile,
        idempotencyKey: _idempotencyKey,
      );

      bloc.add(
        SubmitRegisterLabourEvent(
          request,
          photoFilePath: _pickedPhoto?.path,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('API repository unavailable'),
        backgroundColor: AppPalette.danger,
      ),
    );
  }

  static const List<String> _stepTitles = [
    'Personal Information',
    'Employment & Contractor',
    'Medical Fitness',
    'Safety & PPE',
    'Review & Submit',
  ];

  static const List<String> _apiStepTitles = [
    'Personal Info',
    'Site, Dept & Role',
    'Review & Submit',
  ];

  bool _validatePhone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10 && digits.length <= 15;
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppPalette.danger,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool _validateStep(int step, {required bool hasApi}) {
    if (!hasApi) return true;
    if (step == 0) {
      final name = _nameController.text.trim();
      if (name.length < 2) {
        _showValidationError('Please enter worker full name (min 2 characters).');
        return false;
      }
      final mobile = _mobileController.text.trim();
      if (mobile.isNotEmpty && !_validatePhone(mobile)) {
        _showValidationError('Please enter a valid mobile number (10–15 digits).');
        return false;
      }
      final emergName = _emergencyNameController.text.trim();
      final emergPhone = _emergencyPhoneController.text.trim();
      if ((emergName.isEmpty) != (emergPhone.isEmpty)) {
        _showValidationError(
          'Enter both emergency contact name and phone number, or leave both empty.',
        );
        return false;
      }
      if (emergPhone.isNotEmpty && !_validatePhone(emergPhone)) {
        _showValidationError(
          'Please enter a valid emergency phone number (10–15 digits).',
        );
        return false;
      }
      return true;
    }
    if (step == 1) {
      if (_selectedSiteId == null || _selectedDepartmentId == null) {
        _showValidationError(WorkforceStrings.selectSiteAndDeptPrompt);
        return false;
      }
      if (_selectedSource != 'INDIVIDUAL' && _selectedContractorId == null) {
        _showValidationError(WorkforceStrings.selectContractorPrompt);
        return false;
      }
      if (_joiningDateController.text.trim().isEmpty) {
        _showValidationError('Please select a joining date.');
        return false;
      }
      return true;
    }
    return true;
  }

  Widget _buildCurrentStep(
    ThemeData theme, {
    required bool hasApi,
    required AccessController access,
    required WorkforceState wfState,
  }) {
    if (hasApi) {
      switch (_currentStep) {
        case 0:
          return _buildPersonalStep(theme, access: access, wfState: wfState);
        case 1:
          return _buildEmploymentStep(theme, access: access, wfState: wfState);
        case 2:
        default:
          return _buildReviewStep(theme, wfState: wfState);
      }
    }
    switch (_currentStep) {
      case 0:
        return _buildPersonalStep(theme, access: access, wfState: wfState);
      case 1:
        return _buildEmploymentStep(theme, access: access, wfState: wfState);
      case 2:
        return _buildMedicalStep(theme);
      case 3:
        return _buildSafetyStep(theme);
      case 4:
        return _buildReviewStep(theme, wfState: wfState);
      default:
        return _buildPersonalStep(theme, access: access, wfState: wfState);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final access = context.watch<AuthBloc>().state.access;
    final wfState = context.watch<WorkforceBloc>().state;
    final hasApi = context.read<WorkforceBloc>().apiRepository != null;
    final titles = hasApi ? _apiStepTitles : _stepTitles;
    final totalSteps = titles.length;
    final lastStepIndex = totalSteps - 1;

    return BlocListener<WorkforceBloc, WorkforceState>(
      listenWhen: (prev, curr) =>
          prev.lastRegisteredRecord != curr.lastRegisteredRecord ||
          prev.sites != curr.sites ||
          prev.eligibleDepartments != curr.eligibleDepartments,
      listener: (context, state) {
        if (_selectedSiteId == null && state.sites.isNotEmpty) {
          setState(() => _selectedSiteId = state.sites.first.id);
        }
        if (_selectedDepartmentId == null &&
            state.eligibleDepartments.isNotEmpty) {
          setState(
            () => _selectedDepartmentId = state.eligibleDepartments.first.id,
          );
        } else if (_selectedDepartmentId != null &&
            state.eligibleDepartments
                .every((d) => d.id != _selectedDepartmentId)) {
          setState(() {
            _selectedDepartmentId = state.eligibleDepartments.isNotEmpty
                ? state.eligibleDepartments.first.id
                : null;
          });
        }

        final created = state.lastRegisteredRecord;
        if (created != null && created.id != _navigatedRecordId) {
          _navigatedRecordId = created.id;
          _idempotencyKey = const Uuid().v4();
          final wfBloc = context.read<WorkforceBloc>();
          final mapped = state.allLabours
                  .where((l) => l.id == created.id)
                  .firstOrNull ??
              wfBloc.mapRecordToLabour(created);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => LabourDetailsScreen(labour: mapped),
            ),
          );
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _RegistrationHeader(
                title: WorkforceStrings.newLabourRegistration,
                subtitle: 'Add a new labour to the site',
                onBack: () => Navigator.of(context).pop(),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                color: theme.colorScheme.surface,
                child: Row(
                  children: List.generate(totalSteps * 2 - 1, (idx) {
                    if (idx.isOdd) {
                      final leftStep = idx ~/ 2;
                      final done = leftStep < _currentStep;
                      return Expanded(
                        child: Container(
                          height: 2.5,
                          margin: const EdgeInsets.only(bottom: 18),
                          color: done
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant
                                  .withValues(alpha: 0.7),
                        ),
                      );
                    }
                    final stepIndex = idx ~/ 2;
                    final isCompleted = stepIndex < _currentStep;
                    final isCurrent = stepIndex == _currentStep;
                    final active = isCompleted || isCurrent;
                    return GestureDetector(
                      onTap: () {
                        if (stepIndex < _currentStep ||
                            _validateStep(_currentStep, hasApi: hasApi)) {
                          setState(() => _currentStep = stepIndex);
                        }
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: active
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.surfaceContainerHighest,
                              border: Border.all(
                                color: active
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.outlineVariant,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: isCompleted
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : Text(
                                    '${stepIndex + 1}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: isCurrent
                                          ? Colors.white
                                          : theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            titles[stepIndex],
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                              color: active
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
              const Divider(height: 1),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _buildCurrentStep(
                      theme,
                      hasApi: hasApi,
                      access: access,
                      wfState: wfState,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        offset: const Offset(0, -2),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      if (_currentStep > 0) ...[
                        OutlinedButton(
                          onPressed: wfState.isSubmittingOnboarding
                              ? null
                              : () {
                                  setState(() => _currentStep -= 1);
                                },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(WorkforceStrings.back),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: wfState.isSubmittingOnboarding
                              ? null
                              : () {
                                  if (_currentStep < lastStepIndex) {
                                    if (!_validateStep(_currentStep,
                                        hasApi: hasApi)) {
                                      return;
                                    }
                                    setState(() => _currentStep += 1);
                                  } else {
                                    if (!_validateStep(0, hasApi: hasApi)) {
                                      setState(() => _currentStep = 0);
                                      return;
                                    }
                                    if (!_validateStep(1, hasApi: hasApi)) {
                                      setState(() => _currentStep = 1);
                                      return;
                                    }
                                    _submitRegistration();
                                  }
                                },
                          icon: wfState.isSubmittingOnboarding &&
                                  _currentStep == lastStepIndex
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  _currentStep == lastStepIndex
                                      ? Icons.check_rounded
                                      : Icons.arrow_forward_rounded,
                                  size: 18,
                                ),
                          iconAlignment: _currentStep == lastStepIndex
                              ? IconAlignment.start
                              : IconAlignment.end,
                          label: Text(
                            _currentStep == lastStepIndex
                                ? (wfState.isSubmittingOnboarding
                                    ? 'Registering...'
                                    : 'Submit Registration')
                                : 'Continue to Step ${_currentStep + 2}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      ),
      ),
    );
  }

  Widget _buildPersonalStep(
    ThemeData theme, {
    required AccessController access,
    required WorkforceState wfState,
  }) {
    final canLookup = !access.isLoaded ||
        access.hasOperation(OperationKeys.employeeDirectoryView);
    final canAssignProject = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourProjectAssign);
    final hasApi = context.read<WorkforceBloc>().apiRepository != null;
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    Future<void> pickWorkerPhoto() async {
      final source = await AppBottomSheet.showOptions<ImageSource>(
        context,
        title: 'Upload Photo',
        subtitle: 'Take a photo or choose from gallery',
        icon: Icons.add_a_photo_outlined,
        options: const [
          AppBottomSheetOption(
            value: ImageSource.camera,
            label: 'Take Photo',
            icon: Icons.camera_alt_outlined,
          ),
          AppBottomSheetOption(
            value: ImageSource.gallery,
            label: 'Choose from Gallery',
            icon: Icons.photo_library_outlined,
          ),
        ],
      );
      if (source == null) return;
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
      );
      if (picked != null && mounted) {
        setState(() => _pickedPhoto = picked);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionCard(
          title: 'Personal Information',
          icon: Icons.work_outline_rounded,
          children: [
            Text(
              'Worker Photo',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                GestureDetector(
                  onTap: pickWorkerPhoto,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 88,
                        height: 98,
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: isDark ? 0.16 : 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: primary.withValues(alpha: 0.35),
                            width: 1.4,
                          ),
                          image: _pickedPhoto != null
                              ? DecorationImage(
                                  image: FileImage(File(_pickedPhoto!.path)),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: _pickedPhoto == null
                            ? Icon(
                                Icons.person_outline_rounded,
                                size: 38,
                                color: primary.withValues(alpha: 0.7),
                              )
                            : null,
                      ),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.cardColor,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _pickedPhoto != null
                            ? 'Photo selected — ready to upload after registration.'
                            : 'Upload a clear passport-style photo (Max 2 MB, JPG/PNG)',
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.35,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          OutlinedButton.icon(
                            onPressed: pickWorkerPhoto,
                            icon: Icon(
                              Icons.add_a_photo_outlined,
                              size: 16,
                              color: primary,
                            ),
                            label: Text(
                              'Capture / Upload',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: primary,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: primary
                                  .withValues(alpha: isDark ? 0.14 : 0.06),
                              side: BorderSide(
                                color: primary.withValues(alpha: 0.45),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          if (_pickedPhoto != null)
                            IconButton(
                              onPressed: () =>
                                  setState(() => _pickedPhoto = null),
                              icon: const Icon(Icons.close_rounded, size: 18),
                              tooltip: 'Remove photo',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onChanged: (_) => _idempotencyKey = const Uuid().v4(),
              validator: (v) {
                if (v == null || v.trim().length < 2) {
                  return 'Enter full name (min 2 characters)';
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: WorkforceStrings.fullNameOfWorker,
                hintText: WorkforceStrings.eGSureshKumar,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            if (canLookup && hasApi) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: wfState.isLookingUp
                      ? null
                      : () {
                          context.read<WorkforceBloc>().add(
                                LookupDuplicateLaboursEvent(
                                  displayName: _nameController.text,
                                  contactPhone: _mobileController.text,
                                ),
                              );
                        },
                  icon: wfState.isLookingUp
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.person_search_rounded,
                          size: 17, color: primary),
                  label: Text(
                    WorkforceStrings.checkDuplicates,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor:
                        primary.withValues(alpha: isDark ? 0.14 : 0.06),
                    side: BorderSide(color: primary.withValues(alpha: 0.45)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              if (wfState.hasRunLookup && wfState.lookupMatches.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppPalette.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppPalette.warning.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        WorkforceStrings.duplicateWorkersFound,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      for (final match in wfState.lookupMatches)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(match.displayName),
                          subtitle: Text(
                            '${match.employeeCode ?? ''} · ${match.contactPhone ?? ''}',
                          ),
                          trailing: canAssignProject
                              ? TextButton(
                                  onPressed: () {
                                    if (_selectedSiteId == null ||
                                        _selectedDepartmentId == null) {
                                      setState(() => _currentStep = 1);
                                      return;
                                    }
                                    context.read<WorkforceBloc>().add(
                                          AssignLabourEngagementEvent(
                                            match.id,
                                            CreateEngagementRequest(
                                              siteId: _selectedSiteId!,
                                              departmentId:
                                                  _selectedDepartmentId!,
                                              source: _selectedSource,
                                              contractorId:
                                                  _selectedSource ==
                                                          'INDIVIDUAL'
                                                      ? null
                                                      : _selectedContractorId,
                                              skillCategory: _selectedSkill,
                                              joiningDate:
                                                  _joiningDateController.text
                                                      .trim(),
                                              idempotencyKey:
                                                  const Uuid().v4(),
                                            ),
                                          ),
                                        );
                                    Navigator.pop(context);
                                  },
                                  child: const Text(
                                    WorkforceStrings.addEngagement,
                                  ),
                                )
                              : null,
                        ),
                    ],
                  ),
                ),
              ],
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (v) => AppValidators.phone(
                      v,
                      label: WorkforceStrings.mobileNumber,
                    ),
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.mobileNumber,
                      hintText: WorkforceStrings.txt919876500000,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _dobController,
                    readOnly: true,
                    onTap: () async {
                      final initial =
                          DateTime.tryParse(_dobController.text.trim()) ??
                              DateTime(1995, 5, 15);
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: initial,
                        firstDate: DateTime(1940),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null && mounted) {
                        setState(() {
                          _dobController.text =
                              DateFormat('yyyy-MM-dd').format(picked);
                        });
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.dateOfBirth,
                      hintText: WorkforceStrings.yyyyMmDd,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: hasApi
                      ? DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _selectedGender,
                          decoration: const InputDecoration(
                            labelText: WorkforceStrings.gender,
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.wc_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'MALE',
                              child:
                                  Text('Male', overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'FEMALE',
                              child: Text('Female',
                                  overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'OTHER',
                              child: Text('Other',
                                  overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'PREFER_NOT_SAY',
                              child: Text(
                                'Prefer Not to Say',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedGender = v);
                          },
                        )
                      : TextField(
                          controller: _genderController,
                          decoration: const InputDecoration(
                            labelText: WorkforceStrings.gender,
                            border: OutlineInputBorder(),
                          ),
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<BloodGroup>(
                    initialValue: _selectedBloodGroup,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.bloodGroup,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.bloodtype_outlined),
                    ),
                    items: BloodGroup.values
                        .map(
                          (bg) => DropdownMenuItem<BloodGroup>(
                            value: bg,
                            child: Text(bg.label),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedBloodGroup = val),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        _sectionCard(
          title: 'Emergency Contact',
          icon: Icons.contact_phone_outlined,
          children: [
            TextField(
              controller: _emergencyNameController,
              decoration: const InputDecoration(
                labelText: WorkforceStrings.emergencyContactPersonName,
                hintText: WorkforceStrings.eGGeetaKumarWife,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.contact_emergency_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emergencyPhoneController,
              keyboardType: TextInputType.phone,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (v) => AppValidators.phone(
                v,
                label: WorkforceStrings.emergencyContactPhoneNumber,
              ),
              decoration: const InputDecoration(
                labelText: WorkforceStrings.emergencyContactPhoneNumber,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone_in_talk_outlined),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _sectionCard(
          title: 'Address',
          icon: Icons.location_on_outlined,
          children: [
            if (!hasApi) ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _idTypeController,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.idDocumentType,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _idNumberController,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.nationalIdAadhaarLast4,
                        hintText: WorkforceStrings.eG8421,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _currentAddressController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: WorkforceStrings.currentCampSiteAddress,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            if (hasApi) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _permAddressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.permanentAddress,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home_outlined),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<void> _openCreateContractorScreen(BuildContext context) async {
    final createdId = await Navigator.push<String?>(
      context,
      MaterialPageRoute<String?>(
        builder: (_) => CreateContractorScreen(
          initialType:
              _selectedSource == 'SUBCONTRACTOR' ? 'SUBCONTRACTOR' : 'CONTRACTOR',
        ),
      ),
    );
    if (createdId != null && createdId.isNotEmpty && mounted) {
      setState(() {
        _selectedContractorId = createdId;
        _idempotencyKey = const Uuid().v4();
      });
    }
  }

  String _formatHumanDate(String raw) {
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw.trim().isEmpty ? 'N/A' : raw.trim();
    return DateFormat('dd MMM yyyy').format(parsed);
  }

  String _humanGender(String value) {
    switch (value) {
      case 'MALE':
        return 'Male';
      case 'FEMALE':
        return 'Female';
      case 'OTHER':
        return 'Other';
      case 'PREFER_NOT_SAY':
        return 'Prefer Not to Say';
      default:
        return value;
    }
  }

  String _humanSource(String value) {
    switch (value) {
      case 'INDIVIDUAL':
        return 'Individual';
      case 'CONTRACTOR':
        return 'Contractor';
      case 'SUBCONTRACTOR':
        return 'Subcontractor';
      default:
        return value;
    }
  }

  String _humanEngagementType(String value) {
    switch (value) {
      case 'CONTRACTOR_WORKER':
        return 'Contractor Worker';
      case 'DAILY_WAGE':
        return 'Daily Wage';
      case 'DIRECT_EMPLOYEE':
        return 'Direct Employee';
      case 'APPRENTICE':
        return 'Apprentice';
      case 'CONSULTANT':
        return 'Consultant';
      case 'OTHER':
        return 'Other';
      default:
        return value;
    }
  }

  String _humanSkill(String value) {
    switch (value) {
      case 'SKILLED':
        return 'Skilled';
      case 'UNSKILLED':
        return 'Unskilled';
      case 'ALL_ROUNDER':
        return 'All Rounder';
      default:
        return value;
    }
  }

  Widget _buildEmploymentStep(
    ThemeData theme, {
    required AccessController access,
    required WorkforceState wfState,
  }) {
    final bloc = context.read<WorkforceBloc>();
    final canLinkContractor = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourContractorLink);
    final canManageContractor = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourContractorManage);
    final hasApi = bloc.apiRepository != null;

    return _sectionCard(
      title: 'Employment & Contractor Assignment',
      icon: Icons.work_outline_rounded,
      children: [
        if (hasApi) ...[
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _selectedSiteId,
            decoration: const InputDecoration(
              labelText: WorkforceStrings.selectSite,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_city_outlined),
            ),
            items: wfState.sites
                .map(
                  (s) => DropdownMenuItem<String>(
                    value: s.id,
                    child: Text(s.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v == null) return;
              setState(() {
                _selectedSiteId = v;
                _selectedDepartmentId = null;
                _idempotencyKey = const Uuid().v4();
              });
              bloc.add(LoadSiteEligibleDepartmentsEvent(v));
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _selectedDepartmentId,
            decoration: const InputDecoration(
              labelText: WorkforceStrings.selectWorkDepartment,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: wfState.eligibleDepartments
                .map(
                  (d) => DropdownMenuItem<String>(
                    value: d.id,
                    child: Text(
                      '${d.name} (${d.category})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              setState(() {
                _selectedDepartmentId = v;
                _idempotencyKey = const Uuid().v4();
              });
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _selectedSource,
                  decoration: const InputDecoration(
                    labelText: WorkforceStrings.workerSourceLabel,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.groups_outlined),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: 'INDIVIDUAL',
                      child: Text('Individual', overflow: TextOverflow.ellipsis),
                    ),
                    if (canLinkContractor) ...const [
                      DropdownMenuItem(
                        value: 'CONTRACTOR',
                        child: Text(
                          'Contractor',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'SUBCONTRACTOR',
                        child: Text(
                          'Subcontractor',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _selectedSource = v;
                      _idempotencyKey = const Uuid().v4();
                      if (v == 'INDIVIDUAL') {
                        _selectedContractorId = null;
                        _selectedEngagementType = 'DAILY_WAGE';
                      } else {
                        _selectedEngagementType = 'CONTRACTOR_WORKER';
                      }
                    });
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _selectedEngagementType,
                  decoration: const InputDecoration(
                    labelText: WorkforceStrings.engagementTypeLabel,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.handshake_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'CONTRACTOR_WORKER',
                      child: Text(
                        'Contractor Worker',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'DAILY_WAGE',
                      child: Text(
                        'Daily Wage',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'DIRECT_EMPLOYEE',
                      child: Text(
                        'Direct Employee',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'APPRENTICE',
                      child: Text(
                        'Apprentice',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'CONSULTANT',
                      child: Text(
                        'Consultant',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'OTHER',
                      child: Text('Other', overflow: TextOverflow.ellipsis),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedEngagementType = v);
                  },
                ),
              ),
            ],
          ),
          if (_selectedSource != 'INDIVIDUAL' && canLinkContractor) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedContractorId,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.contractorAgency1,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.business_outlined),
                    ),
                    items: wfState.contractors
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c.id,
                            child: Text(
                              '${c.name} (${c.code})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedContractorId = v;
                        _idempotencyKey = const Uuid().v4();
                      });
                    },
                  ),
                ),
                if (canManageContractor) ...[
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: WorkforceStrings.newContractorTitle,
                    onPressed: () => _openCreateContractorScreen(context),
                    icon: const Icon(Icons.add_business_rounded),
                  ),
                ],
              ],
            ),
          ],
        ] else ...[
          const Text(
            'API repository unavailable',
            style: TextStyle(color: AppPalette.danger, fontSize: 12),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedSkill,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.skillCategory,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.build_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'SKILLED',
                    child: Text('Skilled', overflow: TextOverflow.ellipsis),
                  ),
                  DropdownMenuItem(
                    value: 'UNSKILLED',
                    child: Text('Unskilled', overflow: TextOverflow.ellipsis),
                  ),
                  DropdownMenuItem(
                    value: 'ALL_ROUNDER',
                    child: Text('All Rounder', overflow: TextOverflow.ellipsis),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSkill = val);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedSkillLevel,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.skillLevel,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.signal_cellular_alt_rounded),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Skilled / Grade A',
                    child: Text(
                      WorkforceStrings.skilledGradeA,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Semi-Skilled',
                    child: Text(
                      WorkforceStrings.semiSkilled,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'General / Helper',
                    child: Text(
                      WorkforceStrings.general,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSkillLevel = val);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: hasApi
                  ? TextField(
                      controller: _tradeController,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.tradeCategoryLabel,
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.handyman_outlined),
                      ),
                    )
                  : TextField(
                      controller: _departmentController,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.department,
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _jobRoleController,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.specificJobRole,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
            ),
          ],
        ),
        if (hasApi) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _joiningDateController,
            readOnly: true,
            onTap: () async {
              final initial =
                  DateTime.tryParse(_joiningDateController.text.trim()) ??
                      DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null && mounted) {
                setState(() {
                  _joiningDateController.text =
                      DateFormat('yyyy-MM-dd').format(picked);
                });
              }
            },
            decoration: const InputDecoration(
              labelText: WorkforceStrings.joiningDate,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.calendar_today_outlined),
            ),
          ),
        ] else ...[
          const SizedBox(height: 12),
          TextField(
            controller: _supervisorController,
            decoration: const InputDecoration(
              labelText: WorkforceStrings.assignedSiteSupervisorEngineer,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.supervisor_account_outlined),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMedicalStep(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formHeader('Step 3: Medical Fitness & Records'),
        const SizedBox(height: 12),
        SwitchListTile(
          value: _medicalExamRequired,
          onChanged: (val) => setState(() => _medicalExamRequired = val),
          title: const Text(WorkforceStrings.medicalExamRequired,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
          subtitle: const Text(WorkforceStrings.medicalExamSubtitle,
              style: TextStyle(fontSize: 11)),
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _medicalFitnessStatus,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.medicalFitnessStatus,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.health_and_safety_outlined),
          ),
          items: const [
            DropdownMenuItem(value: 'Valid', child: Text(WorkforceStrings.fitForDutyValid)),
            DropdownMenuItem(
                value: 'Pending Review', child: Text(WorkforceStrings.pendingReview)),
            DropdownMenuItem(value: 'Expired', child: Text(WorkforceStrings.expiredRestricted)),
          ],
          onChanged: (val) {
            if (val != null) setState(() => _medicalFitnessStatus = val);
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _medicalValidUntilController,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.certificateValidUntil,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.event_available_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyStep(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formHeader('Step 4: Safety Induction & PPE Issuance'),
        const SizedBox(height: 12),
        CheckboxListTile(
          value: _inductionRequired,
          onChanged: (val) => setState(() => _inductionRequired = val ?? true),
          title: const Text(WorkforceStrings.completeSiteInduction,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          subtitle: const Text(WorkforceStrings.siteInductionSubtitle,
              style: TextStyle(fontSize: 11)),
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 12),
        const Text(
          WorkforceStrings.mandatoryPpeEquipmentChecklistToIssue,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ..._ppeChecklist.keys.map((ppe) {
          return CheckboxListTile(
            value: _ppeChecklist[ppe],
            onChanged: (val) =>
                setState(() => _ppeChecklist[ppe] = val ?? false),
            title: Text(ppe, style: const TextStyle(fontSize: 12.5)),
            dense: true,
            contentPadding: EdgeInsets.zero,
          );
        }),
      ],
    );
  }

  Widget _buildReviewStep(
    ThemeData theme, {
    required WorkforceState wfState,
  }) {
    final bloc = context.read<WorkforceBloc>();
    final hasApi = bloc.apiRepository != null;
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final siteName = wfState.sites
            .where((s) => s.id == _selectedSiteId)
            .firstOrNull
            ?.name ??
        WorkforceStrings.pending;
    final deptName = wfState.eligibleDepartments
            .where((d) => d.id == _selectedDepartmentId)
            .firstOrNull
            ?.name ??
        WorkforceStrings.pending;
    final contractorName = _selectedSource == 'INDIVIDUAL'
        ? 'Individual'
        : (wfState.contractors
                .where((c) => c.id == _selectedContractorId)
                .firstOrNull
                ?.name ??
            '-');
    final workerName = _nameController.text.trim().isEmpty
        ? WorkforceStrings.pending
        : _nameController.text.trim();
    final skillLabel = _humanSkill(_selectedSkill);
    final emergencyName = _emergencyNameController.text.trim();
    final emergencyPhone = _emergencyPhoneController.text.trim();
    final emergencyDisplay = emergencyName.isEmpty && emergencyPhone.isEmpty
        ? null
        : (emergencyPhone.isEmpty
            ? emergencyName
            : '$emergencyName ($emergencyPhone)');

    final dobSummaryParts = <String>[
      if (_dobController.text.trim().isNotEmpty)
        _formatHumanDate(_dobController.text),
      _humanGender(_selectedGender),
      if (_selectedBloodGroup != null) _selectedBloodGroup!.label,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionCard(
          title: 'Review Captured Information',
          icon: Icons.fact_check_outlined,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: isDark ? 0.12 : 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: primary.withValues(alpha: isDark ? 0.25 : 0.14),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 66,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: primary.withValues(alpha: 0.25),
                      ),
                      image: _pickedPhoto != null
                          ? DecorationImage(
                              image: FileImage(File(_pickedPhoto!.path)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _pickedPhoto == null
                        ? Icon(
                            Icons.person_outline_rounded,
                            size: 30,
                            color: theme.colorScheme.onSurfaceVariant,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                workerName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: primary.withValues(
                                  alpha: isDark ? 0.24 : 0.12,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                skillLabel,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Text(
                              'Labour ID (Auto)',
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              ),
                              child: Text(
                                'AUTO',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _reviewIconRow(
              Icons.phone_outlined,
              'Mobile',
              _mobileController.text.trim().isEmpty
                  ? 'N/A'
                  : _mobileController.text.trim(),
            ),
            _reviewIconRow(
              Icons.calendar_today_outlined,
              'Date of Birth',
              dobSummaryParts.join('  |  '),
            ),
            if (emergencyDisplay != null)
              _reviewIconRow(
                Icons.contact_phone_outlined,
                'Emergency Contact',
                emergencyDisplay,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Divider(
                height: 1,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            if (hasApi) ...[
              _reviewIconRow(Icons.location_city_outlined, 'Site', siteName),
              _reviewIconRow(Icons.category_outlined, 'Department', deptName),
            ],
            _reviewIconRow(
              Icons.groups_outlined,
              'Source',
              _selectedSource == 'INDIVIDUAL'
                  ? _humanSource(_selectedSource)
                  : '${_humanSource(_selectedSource)} · $contractorName',
            ),
            if (hasApi)
              _reviewIconRow(
                Icons.handshake_outlined,
                'Engagement Type',
                _humanEngagementType(_selectedEngagementType),
              ),
            _reviewIconRow(
              Icons.build_outlined,
              'Skill Category',
              '$skillLabel ($_selectedSkillLevel)',
            ),
            if (hasApi && _tradeController.text.trim().isNotEmpty)
              _reviewIconRow(
                Icons.handyman_outlined,
                'Trade Category',
                _tradeController.text.trim(),
              ),
            if (_jobRoleController.text.trim().isNotEmpty)
              _reviewIconRow(
                Icons.badge_outlined,
                'Job Role',
                _jobRoleController.text.trim(),
              ),
            if (hasApi && _joiningDateController.text.trim().isNotEmpty)
              _reviewIconRow(
                Icons.event_outlined,
                'Joining Date',
                _formatHumanDate(_joiningDateController.text),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: AppPalette.success.withValues(alpha: isDark ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppPalette.success.withValues(alpha: 0.35),
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                color: AppPalette.success,
                size: 19,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  WorkforceStrings.duplicateDetectionCheckPassedSubmittingW,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.success,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reviewIconRow(IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.45 : 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: isDark ? 0.16 : 0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
              border: Border(
                bottom: BorderSide(
                  color: primary.withValues(alpha: isDark ? 0.24 : 0.14),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 15, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _formHeader(String title) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: primary.withValues(alpha: isDark ? 0.28 : 0.16),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(7),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.badge_outlined,
              size: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

}

class _RegistrationHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onBack;

  const _RegistrationHeader({
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final secondary = theme.colorScheme.secondary;

    return Container(
      width: double.infinity,
      height: 76,
      decoration: BoxDecoration(
        color: theme.cardColor,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _HeaderWaveCranePainter(
                primary: primary,
                secondary: secondary,
                isDark: isDark,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: isDark ? Colors.white : theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderWaveCranePainter extends CustomPainter {
  final Color primary;
  final Color secondary;
  final bool isDark;

  const _HeaderWaveCranePainter({
    required this.primary,
    required this.secondary,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final wave = Path()
      ..moveTo(w * 0.42, h)
      ..quadraticBezierTo(w * 0.68, h * 0.56, w, h * 0.42)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      wave,
      Paint()..color = secondary.withValues(alpha: isDark ? 0.16 : 0.14),
    );

    final wave2 = Path()
      ..moveTo(w * 0.55, h)
      ..quadraticBezierTo(w * 0.80, h * 0.72, w, h * 0.64)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      wave2,
      Paint()..color = primary.withValues(alpha: isDark ? 0.24 : 0.18),
    );

    final linePaint = Paint()
      ..color = primary.withValues(alpha: isDark ? 0.30 : 0.26)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    // Subtle crane silhouette on the right.
    canvas.drawLine(Offset(w * 0.90, h * 0.85), Offset(w * 0.90, h * 0.18), linePaint);
    canvas.drawLine(Offset(w * 0.80, h * 0.28), Offset(w * 0.98, h * 0.24), linePaint);
    canvas.drawLine(Offset(w * 0.90, h * 0.18), Offset(w * 0.95, h * 0.25), linePaint);
    canvas.drawLine(Offset(w * 0.83, h * 0.27), Offset(w * 0.83, h * 0.54), linePaint);
  }

  @override
  bool shouldRepaint(covariant _HeaderWaveCranePainter oldDelegate) {
    return oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary ||
        oldDelegate.isDark != isDark;
  }
}
