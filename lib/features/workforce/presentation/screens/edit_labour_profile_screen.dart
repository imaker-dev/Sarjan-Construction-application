import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/enums/blood_group.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_validators.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/labour_photo_widget.dart';

class EditLabourProfileScreen extends StatefulWidget {
  final LabourRecord record;

  const EditLabourProfileScreen({
    super.key,
    required this.record,
  });

  @override
  State<EditLabourProfileScreen> createState() =>
      _EditLabourProfileScreenState();
}

class _EditLabourProfileScreenState extends State<EditLabourProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _designationCtrl;
  late final TextEditingController _tradeCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _emergencyNameCtrl;
  late final TextEditingController _emergencyPhoneCtrl;
  late final TextEditingController _dobCtrl;
  BloodGroup? _bloodGroup;
  late final TextEditingController _currentAddressCtrl;
  late final TextEditingController _permanentAddressCtrl;

  String? _gender;
  bool _submitted = false;
  XFile? _pickedPhoto;

  Future<void> _pickPhoto(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (file != null && mounted) {
      setState(() => _pickedPhoto = file);
    }
  }

  void _uploadPhotoOnly() {
    if (_pickedPhoto == null) return;
    _submitted = true;
    context.read<WorkforceBloc>().add(
          UploadLabourPhotoApiEvent(widget.record.id, _pickedPhoto!.path),
        );
  }

  static const _genderOptions = ['MALE', 'FEMALE', 'OTHER'];

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    final p = r.profile;
    _nameCtrl = TextEditingController(text: r.displayName);
    _designationCtrl = TextEditingController(text: r.jobRole ?? '');
    _tradeCtrl = TextEditingController(text: r.tradeCategory ?? '');
    _phoneCtrl = TextEditingController(text: r.contactPhone ?? '');
    _emailCtrl = TextEditingController(text: r.contactEmail ?? '');
    _emergencyNameCtrl =
        TextEditingController(text: r.emergencyContactName ?? '');
    _emergencyPhoneCtrl =
        TextEditingController(text: r.emergencyContactPhone ?? '');
    _dobCtrl = TextEditingController(
      text: p?.dateOfBirth?.split('T').first ?? '',
    );
    _bloodGroup = BloodGroup.tryFromApi(p?.bloodGroup);
    _currentAddressCtrl = TextEditingController(text: p?.currentAddress ?? '');
    _permanentAddressCtrl =
        TextEditingController(text: p?.permanentAddress ?? '');
    final rawGender = p?.gender?.toUpperCase();
    _gender = _genderOptions.contains(rawGender) ? rawGender : null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _designationCtrl.dispose();
    _tradeCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _emergencyNameCtrl.dispose();
    _emergencyPhoneCtrl.dispose();
    _dobCtrl.dispose();
    _currentAddressCtrl.dispose();
    _permanentAddressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_dobCtrl.text.trim()) ??
        DateTime(now.year - 25, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1940),
      lastDate: now,
    );
    if (picked != null && mounted) {
      final yyyy = picked.year.toString().padLeft(4, '0');
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');
      setState(() => _dobCtrl.text = '$yyyy-$mm-$dd');
    }
  }

  void _save(bool canViewSensitive) {
    if (!_formKey.currentState!.validate()) return;

    final payload = <String, dynamic>{
      'expectedVersion': widget.record.version,
    };
    if (_nameCtrl.text.trim().isNotEmpty) {
      payload['displayName'] = _nameCtrl.text.trim();
    }
    if (_designationCtrl.text.trim().isNotEmpty) {
      payload['designation'] = _designationCtrl.text.trim();
    }
    if (_tradeCtrl.text.trim().isNotEmpty) {
      payload['tradeCategory'] = _tradeCtrl.text.trim();
    }

    if (canViewSensitive) {
      if (_phoneCtrl.text.trim().isNotEmpty) {
        payload['contactPhone'] = _phoneCtrl.text.trim();
      }
      if (_emailCtrl.text.trim().isNotEmpty) {
        payload['contactEmail'] = _emailCtrl.text.trim();
      }
      if (_emergencyNameCtrl.text.trim().isNotEmpty) {
        payload['emergencyContactName'] = _emergencyNameCtrl.text.trim();
      }
      if (_emergencyPhoneCtrl.text.trim().isNotEmpty) {
        payload['emergencyContactPhone'] = _emergencyPhoneCtrl.text.trim();
      }

      final profile = <String, dynamic>{};
      if (_dobCtrl.text.trim().isNotEmpty) {
        profile['dateOfBirth'] = _dobCtrl.text.trim();
      }
      if (_gender != null && _gender!.isNotEmpty) {
        profile['gender'] = _gender;
      }
      if (_bloodGroup != null) {
        profile['bloodGroup'] = _bloodGroup!.apiValue;
      }
      if (_currentAddressCtrl.text.trim().isNotEmpty) {
        profile['currentAddress'] = _currentAddressCtrl.text.trim();
      }
      if (_permanentAddressCtrl.text.trim().isNotEmpty) {
        profile['permanentAddress'] = _permanentAddressCtrl.text.trim();
      }
      if (profile.isNotEmpty) {
        payload['profile'] = profile;
      }
    }

    _submitted = true;
    final bloc = context.read<WorkforceBloc>();
    bloc.add(UpdateLabourProfileApiEvent(widget.record.id, payload));
    if (_pickedPhoto != null) {
      bloc.add(
        UploadLabourPhotoApiEvent(widget.record.id, _pickedPhoto!.path),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final access = context.select((AuthBloc b) => b.state.access);
    final canViewSensitive = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourSensitiveView);

    return BlocConsumer<WorkforceBloc, WorkforceState>(
      listenWhen: (prev, curr) =>
          _submitted &&
          prev.isSubmittingOnboarding &&
          !curr.isSubmittingOnboarding,
      listener: (context, state) {
        if (state.errorMessage == null && mounted) {
          _submitted = false;
          PaintingBinding.instance.imageCache.clear();
          Navigator.pop(context);
        } else {
          _submitted = false;
        }
      },
      builder: (context, state) {
        final isSaving = state.isSubmittingOnboarding;
        return Scaffold(
          appBar: AppBar(
            title: const Text(WorkforceStrings.editProfileAction),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context)
                            .dividerColor
                            .withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            LabourPhotoAvatar(
                              name: widget.record.displayName,
                              photoUrl: widget.record.photoUrl,
                              localFilePath: _pickedPhoto?.path,
                              size: 64,
                              isCircular: true,
                              backgroundColor:
                                  AppPalette.primary.withValues(alpha: 0.14),
                              textColor: AppPalette.primary,
                              fontSize: 24,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Worker Photo',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _pickedPhoto != null
                                        ? _pickedPhoto!.name
                                        : 'Select a new photo to update',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: isSaving
                                    ? null
                                    : () => _pickPhoto(ImageSource.camera),
                                icon: const Icon(Icons.camera_alt_outlined,
                                    size: 18),
                                label: const Text('Camera'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: isSaving
                                    ? null
                                    : () => _pickPhoto(ImageSource.gallery),
                                icon: const Icon(Icons.photo_library_outlined,
                                    size: 18),
                                label: const Text('Gallery'),
                              ),
                            ),
                          ],
                        ),
                        if (_pickedPhoto != null) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.tonalIcon(
                              onPressed: isSaving ? null : _uploadPhotoOnly,
                              icon: const Icon(Icons.cloud_upload_outlined,
                                  size: 18),
                              label: const Text('Update Photo Only'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.fullNameOfWorker,
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _designationCtrl,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.jobRole,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _tradeCtrl,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.tradeCategoryLabel,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (canViewSensitive) ...[
                    const SizedBox(height: 20),
                    Text(
                      WorkforceStrings.personal,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppPalette.primary,
                          ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      validator: (v) => AppValidators.phone(
                        v,
                        label: WorkforceStrings.mobileNumber,
                      ),
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.mobileNumber,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      validator: AppValidators.email,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emergencyNameCtrl,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.emergencyContactPersonName,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emergencyPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      validator: (v) => AppValidators.phone(
                        v,
                        label: WorkforceStrings.emergencyContactPhoneNumber,
                      ),
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.emergencyContactPhoneNumber,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _dobCtrl,
                      readOnly: true,
                      onTap: _pickDob,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.dateOfBirth,
                        hintText: 'YYYY-MM-DD',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _gender,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.gender,
                        border: OutlineInputBorder(),
                      ),
                      items: _genderOptions
                          .map(
                            (g) => DropdownMenuItem(
                              value: g,
                              child: Text(g),
                            ),
                          )
                          .toList(),
                      onChanged: (val) => setState(() => _gender = val),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<BloodGroup>(
                      initialValue: _bloodGroup,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.bloodGroup,
                        border: OutlineInputBorder(),
                      ),
                      items: BloodGroup.values
                          .map(
                            (bg) => DropdownMenuItem<BloodGroup>(
                              value: bg,
                              child: Text(bg.label),
                            ),
                          )
                          .toList(),
                      onChanged: (val) => setState(() => _bloodGroup = val),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _currentAddressCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.currentCampAddress,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _permanentAddressCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.permanentAddress,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: isSaving ? null : () => _save(canViewSensitive),
                      child: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(WorkforceStrings.save),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
