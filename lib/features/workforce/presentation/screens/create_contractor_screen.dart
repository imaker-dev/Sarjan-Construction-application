import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';

class CreateContractorScreen extends StatefulWidget {
  final String initialType;

  const CreateContractorScreen({
    super.key,
    this.initialType = 'CONTRACTOR',
  });

  @override
  State<CreateContractorScreen> createState() => _CreateContractorScreenState();
}

class _CreateContractorScreenState extends State<CreateContractorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _workOrderCtrl = TextEditingController();
  final _contactNameCtrl = TextEditingController();
  final _contactPhoneCtrl = TextEditingController();

  late String _type;
  String? _parentId;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType == 'SUBCONTRACTOR'
        ? 'SUBCONTRACTOR'
        : 'CONTRACTOR';
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _workOrderCtrl.dispose();
    _contactNameCtrl.dispose();
    _contactPhoneCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _submitted = true;
    context.read<WorkforceBloc>().add(
          CreateLabourContractorEvent(
            CreateContractorRequest(
              code: _codeCtrl.text.trim(),
              name: _nameCtrl.text.trim(),
              type: _type,
              workOrderRef: _workOrderCtrl.text.trim().isEmpty
                  ? null
                  : _workOrderCtrl.text.trim(),
              contactName: _contactNameCtrl.text.trim().isEmpty
                  ? null
                  : _contactNameCtrl.text.trim(),
              contactPhone: _contactPhoneCtrl.text.trim().isEmpty
                  ? null
                  : _contactPhoneCtrl.text.trim(),
              parentContractorId: _type == 'SUBCONTRACTOR' ? _parentId : null,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WorkforceBloc, WorkforceState>(
      listenWhen: (prev, curr) =>
          _submitted &&
          prev.isSubmittingOnboarding &&
          !curr.isSubmittingOnboarding,
      listener: (context, state) {
        _submitted = false;
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppPalette.danger,
            ),
          );
          context
              .read<WorkforceBloc>()
              .add(const ClearWorkforceMessagesEvent());
          return;
        }
        if (mounted) {
          final createdId =
              state.contractors.isNotEmpty ? state.contractors.first.id : null;
          Navigator.pop(context, createdId);
        }
      },
      builder: (context, state) {
        final isSaving = state.isSubmittingOnboarding;
        final parentContractors =
            state.contractors.where((c) => c.type == 'CONTRACTOR').toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text(WorkforceStrings.newContractorTitle),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _codeCtrl,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.contractorCodeLabel,
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.contractorNameLabel,
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _type,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.contractorTypeLabel,
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'CONTRACTOR',
                        child: Text('CONTRACTOR'),
                      ),
                      DropdownMenuItem(
                        value: 'SUBCONTRACTOR',
                        child: Text('SUBCONTRACTOR'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _type = v);
                    },
                  ),
                  if (_type == 'SUBCONTRACTOR' &&
                      parentContractors.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _parentId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.parentContractorLabel,
                        border: OutlineInputBorder(),
                      ),
                      items: parentContractors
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
                      onChanged: (v) => setState(() => _parentId = v),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _workOrderCtrl,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.workOrderRefLabel,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contactNameCtrl,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.contactNameLabel,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contactPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.contactPhoneLabel,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: isSaving ? null : _submit,
                      child: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(WorkforceStrings.createAction),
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
