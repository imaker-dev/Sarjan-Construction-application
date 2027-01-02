import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_validators.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';

class CreateContractorScreen extends StatefulWidget {
  final String initialType;
  final LabourContractor? contractor;

  const CreateContractorScreen({
    super.key,
    this.initialType = 'CONTRACTOR',
    this.contractor,
  });

  @override
  State<CreateContractorScreen> createState() => _CreateContractorScreenState();
}

class _CreateContractorScreenState extends State<CreateContractorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _workOrderCtrl;
  late final TextEditingController _contactNameCtrl;
  late final TextEditingController _contactPhoneCtrl;
  late final TextEditingController _contactEmailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _pincodeCtrl;
  late final TextEditingController _gstCtrl;
  late final TextEditingController _panCtrl;
  late final TextEditingController _licenceNoCtrl;
  late final TextEditingController _licenceValidCtrl;
  late final TextEditingController _pfCodeCtrl;
  late final TextEditingController _esicCodeCtrl;
  late final TextEditingController _wcPolicyNoCtrl;
  late final TextEditingController _wcPolicyValidCtrl;
  late final TextEditingController _bankAccNameCtrl;
  late final TextEditingController _bankAccNoCtrl;
  late final TextEditingController _bankIfscCtrl;
  late final TextEditingController _bankNameCtrl;
  late final TextEditingController _contractStartCtrl;
  late final TextEditingController _contractEndCtrl;
  late final TextEditingController _contractValueCtrl;
  late final TextEditingController _headcountCtrl;
  late final TextEditingController _paymentTermsCtrl;

  late String _type;
  late String _status;
  String? _parentId;
  late Set<String> _selectedSiteIds;
  late Set<String> _selectedTrades;
  bool _submitted = false;

  static const _tradeOptions = [
    'CIVIL',
    'MASONRY',
    'STEEL',
    'CARPENTRY',
    'ELECTRICAL',
    'PLUMBING',
    'PAINTING',
    'FINISHING',
    'MEP',
  ];

  bool get _isEdit => widget.contractor != null;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<WorkforceBloc>();
    if (bloc.state.sites.isEmpty) {
      bloc.add(const LoadOnboardingDependenciesEvent());
    }
    final c = widget.contractor;
    _type = c?.type ??
        (widget.initialType == 'SUBCONTRACTOR' ? 'SUBCONTRACTOR' : 'CONTRACTOR');
    _status = c?.status ?? 'ACTIVE';
    _parentId = c?.parentContractorId;
    _selectedSiteIds = Set<String>.from(c?.siteIds ?? const []);
    _selectedTrades = Set<String>.from(c?.tradeCategories ?? const []);
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _workOrderCtrl = TextEditingController(text: c?.workOrderRef ?? '');
    _contactNameCtrl = TextEditingController(text: c?.contactName ?? '');
    _contactPhoneCtrl = TextEditingController(text: c?.contactPhone ?? '');
    _contactEmailCtrl = TextEditingController(text: c?.contactEmail ?? '');
    _addressCtrl = TextEditingController(text: c?.address ?? '');
    _cityCtrl = TextEditingController(text: c?.city ?? '');
    _stateCtrl = TextEditingController(text: c?.state ?? '');
    _pincodeCtrl = TextEditingController(text: c?.pincode ?? '');
    _gstCtrl = TextEditingController(text: c?.gstNumber ?? '');
    _panCtrl = TextEditingController(text: c?.panNumber ?? '');
    _licenceNoCtrl = TextEditingController(text: c?.labourLicenceNo ?? '');
    _licenceValidCtrl = TextEditingController(
      text: c?.labourLicenceValidUntil?.split('T').first ?? '',
    );
    _pfCodeCtrl = TextEditingController(text: c?.pfCode ?? '');
    _esicCodeCtrl = TextEditingController(text: c?.esicCode ?? '');
    _wcPolicyNoCtrl = TextEditingController(text: c?.wcPolicyNo ?? '');
    _wcPolicyValidCtrl = TextEditingController(
      text: c?.wcPolicyValidUntil?.split('T').first ?? '',
    );
    _bankAccNameCtrl = TextEditingController(text: c?.bankAccountName ?? '');
    _bankAccNoCtrl = TextEditingController(text: c?.bankAccountNo ?? '');
    _bankIfscCtrl = TextEditingController(text: c?.bankIfscCode ?? '');
    _bankNameCtrl = TextEditingController(text: c?.bankName ?? '');
    _contractStartCtrl = TextEditingController(
      text: c?.contractStartDate?.split('T').first ?? '',
    );
    _contractEndCtrl = TextEditingController(
      text: c?.contractEndDate?.split('T').first ?? '',
    );
    _contractValueCtrl = TextEditingController(text: c?.contractValue ?? '');
    _headcountCtrl = TextEditingController(
      text: c?.approvedHeadcount?.toString() ?? '',
    );
    _paymentTermsCtrl = TextEditingController(
      text: c?.paymentTermsDays?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _workOrderCtrl.dispose();
    _contactNameCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _contactEmailCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _gstCtrl.dispose();
    _panCtrl.dispose();
    _licenceNoCtrl.dispose();
    _licenceValidCtrl.dispose();
    _pfCodeCtrl.dispose();
    _esicCodeCtrl.dispose();
    _wcPolicyNoCtrl.dispose();
    _wcPolicyValidCtrl.dispose();
    _bankAccNameCtrl.dispose();
    _bankAccNoCtrl.dispose();
    _bankIfscCtrl.dispose();
    _bankNameCtrl.dispose();
    _contractStartCtrl.dispose();
    _contractEndCtrl.dispose();
    _contractValueCtrl.dispose();
    _headcountCtrl.dispose();
    _paymentTermsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(ctrl.text.trim()) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (picked != null && mounted) {
      final y = picked.year.toString().padLeft(4, '0');
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      setState(() => ctrl.text = '$y-$m-$d');
    }
  }

  String? _optText(TextEditingController ctrl) {
    final v = ctrl.text.trim();
    return v.isEmpty ? null : v;
  }

  int? _optInt(TextEditingController ctrl) {
    final v = ctrl.text.trim();
    return v.isEmpty ? null : int.tryParse(v);
  }

  String? _deriveProjectId(List<LabourSiteOption> sites) {
    if (_selectedSiteIds.isEmpty) return widget.contractor?.projectId;
    for (final site in sites) {
      if (_selectedSiteIds.contains(site.id) &&
          site.projectId != null &&
          site.projectId!.isNotEmpty) {
        return site.projectId;
      }
    }
    return widget.contractor?.projectId;
  }

  void _submit(List<LabourSiteOption> sites) {
    if (!_formKey.currentState!.validate()) return;
    _submitted = true;
    final bloc = context.read<WorkforceBloc>();
    final projectId = _deriveProjectId(sites);
    final siteIds =
        _selectedSiteIds.isEmpty ? null : _selectedSiteIds.toList();
    final trades = _selectedTrades.isEmpty ? null : _selectedTrades.toList();

    if (_isEdit) {
      final c = widget.contractor!;
      final payload = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'status': _status,
        'expectedVersion': c.version,
        if (_optText(_workOrderCtrl) != null)
          'workOrderRef': _optText(_workOrderCtrl),
        if (_optText(_contactNameCtrl) != null)
          'contactName': _optText(_contactNameCtrl),
        if (_optText(_contactPhoneCtrl) != null)
          'contactPhone': _optText(_contactPhoneCtrl),
        if (_optText(_contactEmailCtrl) != null)
          'contactEmail': _optText(_contactEmailCtrl),
        if (_optText(_addressCtrl) != null) 'address': _optText(_addressCtrl),
        if (_optText(_cityCtrl) != null) 'city': _optText(_cityCtrl),
        if (_optText(_stateCtrl) != null) 'state': _optText(_stateCtrl),
        if (_optText(_pincodeCtrl) != null) 'pincode': _optText(_pincodeCtrl),
        if (_optText(_gstCtrl) != null) 'gstNumber': _optText(_gstCtrl),
        if (_optText(_panCtrl) != null) 'panNumber': _optText(_panCtrl),
        if (trades != null) 'tradeCategories': trades,
        if (projectId != null) 'projectId': projectId,
        if (siteIds != null) 'siteIds': siteIds,
        if (_optText(_licenceNoCtrl) != null)
          'labourLicenceNo': _optText(_licenceNoCtrl),
        if (_optText(_licenceValidCtrl) != null)
          'labourLicenceValidUntil': _optText(_licenceValidCtrl),
        if (_optText(_pfCodeCtrl) != null) 'pfCode': _optText(_pfCodeCtrl),
        if (_optText(_esicCodeCtrl) != null)
          'esicCode': _optText(_esicCodeCtrl),
        if (_optText(_wcPolicyNoCtrl) != null)
          'wcPolicyNo': _optText(_wcPolicyNoCtrl),
        if (_optText(_wcPolicyValidCtrl) != null)
          'wcPolicyValidUntil': _optText(_wcPolicyValidCtrl),
        if (_optText(_bankAccNameCtrl) != null)
          'bankAccountName': _optText(_bankAccNameCtrl),
        if (_optText(_bankAccNoCtrl) != null)
          'bankAccountNo': _optText(_bankAccNoCtrl),
        if (_optText(_bankIfscCtrl) != null)
          'bankIfscCode': _optText(_bankIfscCtrl),
        if (_optText(_bankNameCtrl) != null)
          'bankName': _optText(_bankNameCtrl),
        if (_optText(_contractStartCtrl) != null)
          'contractStartDate': _optText(_contractStartCtrl),
        if (_optText(_contractEndCtrl) != null)
          'contractEndDate': _optText(_contractEndCtrl),
        if (_optText(_contractValueCtrl) != null)
          'contractValue': _optText(_contractValueCtrl),
        if (_optInt(_headcountCtrl) != null)
          'approvedHeadcount': _optInt(_headcountCtrl),
        if (_optInt(_paymentTermsCtrl) != null)
          'paymentTermsDays': _optInt(_paymentTermsCtrl),
      };
      bloc.add(UpdateLabourContractorEvent(c.id, payload));
      return;
    }

    bloc.add(
      CreateLabourContractorEvent(
        CreateContractorRequest(
          name: _nameCtrl.text.trim(),
          type: _type,
          workOrderRef: _optText(_workOrderCtrl),
          contactName: _optText(_contactNameCtrl),
          contactPhone: _optText(_contactPhoneCtrl),
          contactEmail: _optText(_contactEmailCtrl),
          address: _optText(_addressCtrl),
          city: _optText(_cityCtrl),
          state: _optText(_stateCtrl),
          pincode: _optText(_pincodeCtrl),
          gstNumber: _optText(_gstCtrl),
          panNumber: _optText(_panCtrl),
          tradeCategories: trades,
          projectId: projectId,
          siteIds: siteIds,
          contractStartDate: _optText(_contractStartCtrl),
          contractEndDate: _optText(_contractEndCtrl),
          contractValue: _optText(_contractValueCtrl),
          approvedHeadcount: _optInt(_headcountCtrl),
          labourLicenceNo: _optText(_licenceNoCtrl),
          labourLicenceValidUntil: _optText(_licenceValidCtrl),
          pfCode: _optText(_pfCodeCtrl),
          esicCode: _optText(_esicCodeCtrl),
          wcPolicyNo: _optText(_wcPolicyNoCtrl),
          wcPolicyValidUntil: _optText(_wcPolicyValidCtrl),
          bankAccountName: _optText(_bankAccNameCtrl),
          bankAccountNo: _optText(_bankAccNoCtrl),
          bankIfscCode: _optText(_bankIfscCtrl),
          bankName: _optText(_bankNameCtrl),
          paymentTermsDays: _optInt(_paymentTermsCtrl),
          parentContractorId: _type == 'SUBCONTRACTOR' ? _parentId : null,
        ),
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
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
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(
                    alpha: isDark ? 0.22 : 0.12,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(
            height: 1,
            color: theme.colorScheme.outlineVariant.withValues(
              alpha: isDark ? 0.25 : 0.35,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  String _humanize(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return cleaned;
    return cleaned
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  Widget _field(
    TextEditingController ctrl,
    String label, {
    TextInputType? keyboardType,
    String? hint,
    String? helperText,
    bool readOnly = false,
    bool required = false,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
    VoidCallback? onTap,
    Widget? suffixIcon,
  }) {
    final effectiveValidator = validator ??
        (required
            ? (v) => AppValidators.requiredField(v, label: label)
            : null);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        controller: ctrl,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        autovalidateMode: effectiveValidator != null
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helperText,
          suffixIcon: suffixIcon,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        validator: effectiveValidator,
      ),
    );
  }

  Widget _dateField(TextEditingController ctrl, String label) {
    return _field(
      ctrl,
      label,
      hint: 'YYYY-MM-DD',
      readOnly: true,
      onTap: () => _pickDate(ctrl),
      suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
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
          final resultId = _isEdit
              ? widget.contractor!.id
              : (state.contractors.isNotEmpty
                  ? state.contractors.first.id
                  : null);
          Navigator.pop(context, resultId);
        }
      },
      builder: (context, state) {
        final isSaving = state.isSubmittingOnboarding;
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final primary = theme.colorScheme.primary;
        final topPad = MediaQuery.paddingOf(context).top;
        final parentContractors =
            state.contractors.where((c) => c.type == 'CONTRACTOR').toList();

        return Scaffold(
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: isDark ? 0.3 : 0.45,
                  ),
                ),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: SizedBox(
                  height: 44,
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onPressed: isSaving ? null : () => _submit(state.sites),
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEdit
                                ? WorkforceStrings.save
                                : WorkforceStrings.createAction,
                          ),
                  ),
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              // Primary header bar with curved bottom
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(22),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(14, topPad + 6, 14, 10),
                child: Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEdit
                                ? 'Edit Contractor'
                                : WorkforceStrings.newContractorTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          Text(
                            _isEdit
                                ? 'Update contractor profile & compliance'
                                : 'Register contractor & compliance details',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                    children: [
                  _sectionCard(
                    icon: Icons.business_outlined,
                    title: 'Basic Information',
                    children: [
                      _field(
                        _nameCtrl,
                        WorkforceStrings.contractorNameLabel,
                        required: true,
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: _type,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: WorkforceStrings.contractorTypeLabel,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'CONTRACTOR',
                            child: Text('Contractor'),
                          ),
                          DropdownMenuItem(
                            value: 'SUBCONTRACTOR',
                            child: Text('Subcontractor'),
                          ),
                        ],
                        onChanged: _isEdit
                            ? null
                            : (v) {
                                if (v != null) setState(() => _type = v);
                              },
                      ),
                      if (!_isEdit &&
                          _type == 'SUBCONTRACTOR' &&
                          parentContractors.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _parentId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: WorkforceStrings.parentContractorLabel,
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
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
                      if (_isEdit) ...[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _status,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Status',
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'ACTIVE',
                              child: Text('Active'),
                            ),
                            DropdownMenuItem(
                              value: 'INACTIVE',
                              child: Text('Inactive'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _status = v);
                          },
                        ),
                      ],
                      const SizedBox(height: 12),
                      _field(_workOrderCtrl, WorkforceStrings.workOrderRefLabel),
                    ],
                  ),
                  _sectionCard(
                    icon: Icons.location_city_outlined,
                    title: 'Assigned Sites & Trades',
                    children: [
                      if (state.sites.isNotEmpty) ...[
                        const Text(
                          'Sites',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: state.sites.map((site) {
                            final selected = _selectedSiteIds.contains(site.id);
                            return FilterChip(
                              label: Text(site.name),
                              selected: selected,
                              onSelected: (val) {
                                setState(() {
                                  if (val) {
                                    _selectedSiteIds.add(site.id);
                                  } else {
                                    _selectedSiteIds.remove(site.id);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                      ],
                      const Text(
                        'Trade Categories',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: _tradeOptions.map((trade) {
                          final selected = _selectedTrades.contains(trade);
                          return FilterChip(
                            label: Text(_humanize(trade)),
                            selected: selected,
                            onSelected: (val) {
                              setState(() {
                                if (val) {
                                  _selectedTrades.add(trade);
                                } else {
                                  _selectedTrades.remove(trade);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  _sectionCard(
                    icon: Icons.contact_phone_outlined,
                    title: 'Contact & Address',
                    children: [
                      _field(_contactNameCtrl, WorkforceStrings.contactNameLabel),
                      _field(
                        _contactPhoneCtrl,
                        WorkforceStrings.contactPhoneLabel,
                        keyboardType: TextInputType.phone,
                        validator: (v) => AppValidators.phone(
                          v,
                          label: WorkforceStrings.contactPhoneLabel,
                        ),
                      ),
                      _field(
                        _contactEmailCtrl,
                        'Contact Email',
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => AppValidators.email(
                          v,
                          label: 'Contact Email',
                        ),
                      ),
                      _field(_addressCtrl, 'Address'),
                      Row(
                        children: [
                          Expanded(child: _field(_cityCtrl, 'City')),
                          const SizedBox(width: 10),
                          Expanded(child: _field(_stateCtrl, 'State')),
                        ],
                      ),
                      _field(
                        _pincodeCtrl,
                        'Pincode',
                        keyboardType: TextInputType.number,
                        validator: AppValidators.pincode,
                      ),
                    ],
                  ),
                  _sectionCard(
                    icon: Icons.verified_user_outlined,
                    title: 'Compliance & Licences',
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              _gstCtrl,
                              'GST Number',
                              textCapitalization: TextCapitalization.characters,
                              validator: AppValidators.gst,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _field(
                              _panCtrl,
                              'PAN Number',
                              textCapitalization: TextCapitalization.characters,
                              validator: AppValidators.pan,
                            ),
                          ),
                        ],
                      ),
                      _field(_licenceNoCtrl, 'Labour Licence No'),
                      _dateField(
                        _licenceValidCtrl,
                        'Labour Licence Valid Until',
                      ),
                      Row(
                        children: [
                          Expanded(child: _field(_pfCodeCtrl, 'PF Code')),
                          const SizedBox(width: 10),
                          Expanded(child: _field(_esicCodeCtrl, 'ESIC Code')),
                        ],
                      ),
                      _field(_wcPolicyNoCtrl, 'WC Policy No'),
                      _dateField(_wcPolicyValidCtrl, 'WC Policy Valid Until'),
                    ],
                  ),
                  _sectionCard(
                    icon: Icons.account_balance_outlined,
                    title: 'Bank & Contract Terms',
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _dateField(
                              _contractStartCtrl,
                              'Contract Start',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _dateField(_contractEndCtrl, 'Contract End'),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              _contractValueCtrl,
                              'Contract Value',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: (v) => AppValidators.positiveNumber(
                                v,
                                allowZero: true,
                                label: 'Contract value',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _field(
                              _headcountCtrl,
                              'Approved Headcount',
                              keyboardType: TextInputType.number,
                              validator: (v) => AppValidators.integer(
                                v,
                                min: 1,
                                label: 'Headcount',
                              ),
                            ),
                          ),
                        ],
                      ),
                      _field(
                        _paymentTermsCtrl,
                        'Payment Terms (Days)',
                        keyboardType: TextInputType.number,
                        validator: (v) => AppValidators.integer(
                          v,
                          min: 0,
                          max: 365,
                          label: 'Payment terms',
                        ),
                      ),
                      _field(_bankAccNameCtrl, 'Bank Account Name'),
                      _field(
                        _bankAccNoCtrl,
                        'Bank Account No',
                        keyboardType: TextInputType.number,
                        validator: AppValidators.bankAccount,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              _bankIfscCtrl,
                              'Bank IFSC Code',
                              textCapitalization: TextCapitalization.characters,
                              validator: AppValidators.ifsc,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: _field(_bankNameCtrl, 'Bank Name')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
      },
    );
  }
}
