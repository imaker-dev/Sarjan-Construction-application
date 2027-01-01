import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_date_formatter.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_fuel_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/add_machinery_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/digital_machine_card_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/fuel_fill_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/fuel_issue_actions_sheet.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machine_document_preview.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class MachineDetailsScreen extends StatefulWidget {
  final String machineId;
  final MachineRecord? initialRecord;

  const MachineDetailsScreen({
    super.key,
    required this.machineId,
    this.initialRecord,
  });

  @override
  State<MachineDetailsScreen> createState() => _MachineDetailsScreenState();
}

class _MachineDetailsScreenState extends State<MachineDetailsScreen> {
  late final MachineOnboardingBloc _bloc;
  int _fuelRefreshSeed = 0;

  @override
  void initState() {
    super.initState();
    _bloc = MachineOnboardingBloc(
      repository: ServiceLocator.instance.get<MachineryOnboardingRepository>(),
    )..add(LoadMachineDetailRequested(widget.machineId));
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  Color _statusColor(MachineStatus status) {
    switch (status) {
      case MachineStatus.registered:
        return AppPalette.success;
      case MachineStatus.submitted:
      case MachineStatus.underReview:
        return Colors.blue;
      case MachineStatus.returned:
        return Colors.orange;
      case MachineStatus.cancelled:
        return AppPalette.danger;
      case MachineStatus.draft:
        return Colors.grey;
    }
  }

  Color _outcomeColor(MachineSubmissionOutcome outcome) {
    switch (outcome) {
      case MachineSubmissionOutcome.registered:
        return AppPalette.success;
      case MachineSubmissionOutcome.returned:
        return Colors.orange;
      case MachineSubmissionOutcome.pending:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<MachineOnboardingBloc, MachineOnboardingState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: AppPalette.success,
              ),
            );
            _bloc.add(const ClearMachineOnboardingMessages());
            _bloc.add(LoadMachineDetailRequested(widget.machineId));
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppPalette.danger,
              ),
            );
            _bloc.add(const ClearMachineOnboardingMessages());
          }
        },
        builder: (context, state) {
          final machine = state.machine ?? widget.initialRecord;

          return DefaultTabController(
            length: 2,
            child: Scaffold(
              appBar: AppBar(
                title: Column(
                  children: [
                    Text(
                      machine?.code.isNotEmpty == true
                          ? machine!.code
                          : 'Machine Details',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                        fontSize: 16,
                      ),
                    ),
                    if (machine != null)
                      Text(
                        'v${machine.version} • ${machine.status.label}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                          fontSize: 10.5,
                        ),
                      ),
                  ],
                ),
                centerTitle: true,
                bottom: machine == null
                    ? null
                    : const TabBar(
                        tabs: [
                          Tab(text: 'Details'),
                          Tab(text: 'Fuel History'),
                        ],
                      ),
                actions: [
                  if (machine != null &&
                      machine.status == MachineStatus.registered)
                    IconButton(
                      tooltip: 'Digital Machine Card',
                      icon: const Icon(Icons.badge_outlined),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DigitalMachineCardScreen(
                              machine: machine,
                              initialCard: state.qrCard,
                            ),
                          ),
                        );
                        if (mounted) {
                          _bloc.add(LoadMachineDetailRequested(machine.id));
                        }
                      },
                    ),
                  IconButton(
                    tooltip: 'Refresh',
                    icon: const Icon(Icons.refresh_rounded),
                    onPressed: () {
                      _bloc.add(LoadMachineDetailRequested(widget.machineId));
                      setState(() => _fuelRefreshSeed++);
                    },
                  ),
                ],
              ),
              body: state.isLoadingDetail && machine == null
                  ? const Center(child: CircularProgressIndicator())
                  : machine == null
                  ? Center(
                      child: CommonEmptyState(
                        icon: Icons.precision_manufacturing_outlined,
                        title: 'Machine Not Found',
                        message:
                            state.errorMessage ??
                            'Unable to load machine details.',
                      ),
                    )
                  : TabBarView(
                      children: [
                        RefreshIndicator(
                          onRefresh: () async => _bloc.add(
                            LoadMachineDetailRequested(widget.machineId),
                          ),
                          child: ListView(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.w(4),
                              vertical: 12,
                            ),
                            children: [
                        _buildHeaderCard(context, machine, isDark),
                        if (machine.isReturned &&
                            (machine.returnReason?.isNotEmpty ?? false)) ...[
                          const SizedBox(height: 12),
                          _buildReturnBanner(machine.returnReason!),
                        ],
                        if (machine.photos.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          AppSectionHeader(
                            title: 'Machine Photos',
                            badge: '${machine.photos.length}',
                          ),
                          const SizedBox(height: 8),
                          _buildPhotosGallery(context, machine),
                        ],
                        const SizedBox(height: 16),
                        const AppSectionHeader(
                          title: 'Technical & Registration',
                          badge: 'Details',
                        ),
                        const SizedBox(height: 8),
                        _buildInfoCard(
                          context,
                          children: [
                            _buildInfoRow(
                              'Machine Code',
                              machine.code,
                              isBold: true,
                            ),
                            _buildInfoRow(
                              'Category',
                              machine.categoryName ?? machine.categoryId,
                            ),
                            if (machine.subcategory?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Subcategory',
                                machine.subcategory!,
                              ),
                            if (machine.description?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Description',
                                machine.description!,
                              ),
                            _buildInfoRow(
                              'Department',
                              machine.departmentName ?? machine.departmentId,
                            ),
                            _buildInfoRow(
                              'Site',
                              machine.siteName ?? machine.siteId,
                            ),
                            _buildInfoRow('Manufacturer', machine.manufacturer),
                            _buildInfoRow('Model', machine.model),
                            if (machine.manufacturingYear != null)
                              _buildInfoRow(
                                'Manufacturing Year',
                                '${machine.manufacturingYear}',
                              ),
                            _buildInfoRow(
                              'Serial Number',
                              machine.serialNumber,
                              isBold: true,
                            ),
                            if (machine.registrationNumber?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Registration No.',
                                machine.registrationNumber!,
                              ),
                            if (machine.engineNumber?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Engine No.',
                                machine.engineNumber!,
                              ),
                            if (machine.chassisNumber?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Chassis No.',
                                machine.chassisNumber!,
                              ),
                            if (machine.vendorEquipmentRef?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Vendor Equipment Ref',
                                machine.vendorEquipmentRef!,
                              ),
                            if ((machine.capacityValue?.isNotEmpty ?? false) &&
                                (machine.capacityUnit?.isNotEmpty ?? false))
                              _buildInfoRow(
                                'Capacity',
                                '${machine.capacityValue} ${machine.capacityUnit}',
                              ),
                            if ((machine.ratedPowerValue?.isNotEmpty ??
                                    false) &&
                                (machine.ratedPowerUnit?.isNotEmpty ?? false))
                              _buildInfoRow(
                                'Rated Power',
                                '${machine.ratedPowerValue} ${machine.ratedPowerUnit}',
                              ),
                            _buildInfoRow(
                              'Energy Type',
                              machine.energyType.label,
                            ),
                            _buildInfoRow(
                              'Has Hour Meter',
                              machine.hasHourMeter ? 'Yes' : 'No',
                            ),
                            if (machine.hasHourMeter &&
                                (machine.initialHourMeterReading?.isNotEmpty ??
                                    false))
                              _buildInfoRow(
                                'Initial Hour Meter',
                                machine.initialHourMeterReading!,
                              ),
                            if (machine.hasOdometer == true)
                              _buildInfoRow('Has Odometer', 'Yes'),
                            if (machine.hasOdometer == true &&
                                (machine.initialOdometerReading?.isNotEmpty ??
                                    false))
                              _buildInfoRow(
                                'Initial Odometer',
                                machine.initialOdometerReading!,
                              ),
                            if ((machine.hasHourMeter ||
                                    machine.hasOdometer == true) &&
                                (machine.readingAt?.isNotEmpty ?? false))
                              _buildInfoRow('Reading At', machine.readingAt!),
                            if (machine.tankCapacityLitres?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Tank Capacity',
                                '${machine.tankCapacityLitres} L',
                              ),
                            if (machine.workArea?.isNotEmpty ?? false)
                              _buildInfoRow('Work Area', machine.workArea!),
                            if (machine.zone?.isNotEmpty ?? false)
                              _buildInfoRow('Zone', machine.zone!),
                            if (machine.storageLocation?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Storage Location',
                                machine.storageLocation!,
                              ),
                            if (machine.specifications != null &&
                                machine.specifications!.isNotEmpty)
                              ...machine.specifications!.entries.map(
                                (e) => _buildInfoRow(e.key, '${e.value ?? ''}'),
                              ),
                            if (machine.provenanceExplanation?.isNotEmpty ??
                                false)
                              _buildInfoRow(
                                'Provenance',
                                machine.provenanceExplanation!,
                              ),
                            if (machine.plannedArrivalAt?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Planned Arrival',
                                machine.plannedArrivalAt!,
                              ),
                            if (machine.receivedAt?.isNotEmpty ?? false)
                              _buildInfoRow('Received At', machine.receivedAt!),
                            if (machine.receiptSource != null)
                              _buildInfoRow(
                                'Receipt Source',
                                machine.receiptSource!.label,
                              ),
                            if (machine.receiptReference?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Receipt Reference',
                                machine.receiptReference!,
                              ),
                            if (machine.initialCondition != null)
                              _buildInfoRow(
                                'Initial Condition',
                                machine.initialCondition!.label,
                              ),
                            if (machine.observedDamage?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Observed Damage',
                                machine.observedDamage!,
                              ),
                            if (machine.conditionRemarks?.isNotEmpty ?? false)
                              _buildInfoRow(
                                'Condition Remarks',
                                machine.conditionRemarks!,
                              ),
                            if (machine.registerState != null)
                              _buildInfoRow(
                                'Register State',
                                machine.registerState!.label,
                              ),
                          ],
                        ),
                        if (machine.owned != null ||
                            machine.rented != null ||
                            machine.provided != null) ...[
                          const SizedBox(height: 16),
                          AppSectionHeader(
                            title: 'Ownership Terms',
                            badge: machine.ownershipType.label,
                          ),
                          const SizedBox(height: 8),
                          _buildOwnershipCard(context, machine),
                        ],
                        const SizedBox(height: 16),
                        AppSectionHeader(
                          title: 'Attached Documents',
                          badge: '${machine.documents.length}',
                        ),
                        const SizedBox(height: 8),
                        if (machine.documents.isEmpty)
                          _buildInfoCard(
                            context,
                            children: const [
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  'No documents attached yet.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          ...machine.documents.map(
                            (doc) => _buildDocumentTile(
                              context,
                              machine.id,
                              machine.siteId,
                              doc,
                            ),
                          ),
                        const SizedBox(height: 16),
                        AppSectionHeader(
                          title: 'Submissions',
                          badge: '${state.submissions.length}',
                        ),
                        const SizedBox(height: 8),
                        if (state.submissions.isEmpty)
                          _buildInfoCard(
                            context,
                            children: const [
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  'Not submitted yet.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          ...state.submissions.map(
                            (sub) => _buildSubmissionTile(context, sub),
                          ),
                        const SizedBox(height: 16),
                        AppSectionHeader(
                          title: 'Lifecycle Events',
                          badge: '${state.events.length}',
                        ),
                        const SizedBox(height: 8),
                        if (state.events.isEmpty)
                          _buildInfoCard(
                            context,
                            children: const [
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  'No lifecycle events recorded.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          ...state.events.map(
                            (ev) => _buildEventTile(context, ev),
                          ),
                        if (machine.isEditable) ...[
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  text: 'Edit Draft',
                                  icon: Icons.edit_outlined,
                                  isOutlined: true,
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () async {
                                          await Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  AddMachineryScreen(
                                                    existingMachine: machine,
                                                  ),
                                            ),
                                          );
                                          if (mounted) {
                                            _bloc.add(
                                              LoadMachineDetailRequested(
                                                widget.machineId,
                                              ),
                                            );
                                          }
                                        },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppButton(
                                  text: machine.isReturned
                                      ? 'Resubmit'
                                      : 'Submit',
                                  icon: Icons.send_rounded,
                                  isLoading: state.isSubmitting,
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () {
                                          if (machine.isReturned) {
                                            _bloc.add(
                                              ResubmitMachineRequested(
                                                machineId: machine.id,
                                                expectedVersion:
                                                    machine.version,
                                              ),
                                            );
                                          } else {
                                            _bloc.add(
                                              SubmitMachineRequested(
                                                machineId: machine.id,
                                                expectedVersion:
                                                    machine.version,
                                              ),
                                            );
                                          }
                                        },
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                  _MachineFuelHistoryTab(
                    machine: machine,
                    refreshSeed: _fuelRefreshSeed,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(
    BuildContext context,
    MachineRecord machine,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(machine.status);
    final photoUrl = machine.primaryPhotoUrl;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MachineryImageThumbnail(
            imagePath: photoUrl ?? '',
            width: 60,
            height: 60,
            borderRadius: BorderRadius.circular(12),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        machine.status.label,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.grey.shade800
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        machine.ownershipType.label,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  machine.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${machine.manufacturer} • ${machine.model}',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnBanner(String reason) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.assignment_return_outlined,
            color: Colors.orange,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Returned for Correction',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 2),
                Text(reason, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosGallery(BuildContext context, MachineRecord machine) {
    final theme = Theme.of(context);
    final urls = machine.photos.map((p) => p.url).toList();
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: machine.photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final photo = machine.photos[index];
          return GestureDetector(
            onTap: () =>
                showFullScreenImageGallery(context, urls, initialIndex: index),
            child: Stack(
              children: [
                MachineryImageThumbnail(
                  imagePath: photo.url,
                  width: 96,
                  height: 96,
                  borderRadius: BorderRadius.circular(12),
                ),
                if (photo.isPrimary)
                  Positioned(
                    left: 4,
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'PRIMARY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                else if (machine.isEditable && photo.id.isNotEmpty)
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: InkWell(
                      onTap: () => _bloc.add(
                        SetPrimaryPhotoRequested(
                          machineId: machine.id,
                          photoId: photo.id,
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Set Primary',
                          style: TextStyle(color: Colors.white, fontSize: 9),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOwnershipCard(BuildContext context, MachineRecord machine) {
    if (machine.owned != null) {
      final o = machine.owned!;
      return _buildInfoCard(
        context,
        children: [
          _buildInfoRow('Purchase Date', o.purchaseDate),
          _buildInfoRow('Supplier ID', o.supplierId),
          _buildInfoRow('Invoice Number', o.invoiceNumber),
          _buildInfoRow(
            'Purchase Amount',
            '${o.purchaseCurrency} ${o.purchaseAmount}',
            isBold: true,
          ),
          if (o.assetAccountingRef?.isNotEmpty ?? false)
            _buildInfoRow('Asset Accounting Ref', o.assetAccountingRef!),
          if (o.warrantyStart?.isNotEmpty ?? false)
            _buildInfoRow('Warranty Start', o.warrantyStart!),
          if (o.warrantyEnd?.isNotEmpty ?? false)
            _buildInfoRow('Warranty End', o.warrantyEnd!),
          if (o.serviceContact?.isNotEmpty ?? false)
            _buildInfoRow('Service Contact', o.serviceContact!),
        ],
      );
    }
    if (machine.rented != null) {
      final r = machine.rented!;
      return _buildInfoCard(
        context,
        children: [
          _buildInfoRow('Rental Vendor ID', r.rentalVendorId),
          if (r.agreementReference?.isNotEmpty ?? false)
            _buildInfoRow('Agreement Ref', r.agreementReference!),
          if (r.agreementStart?.isNotEmpty ?? false)
            _buildInfoRow('Agreement Start', r.agreementStart!),
          if (r.agreementEnd?.isNotEmpty ?? false)
            _buildInfoRow('Agreement End', r.agreementEnd!),
          if (r.rateAmount?.isNotEmpty ?? false)
            _buildInfoRow(
              'Rate',
              '${r.rateCurrency} ${r.rateAmount}',
              isBold: true,
            ),
          if (r.billingBasis != null)
            _buildInfoRow('Billing Basis', r.billingBasis!.label),
          if ((r.minimumBillingQuantity?.isNotEmpty ?? false) &&
              (r.minimumBillingUnit?.isNotEmpty ?? false))
            _buildInfoRow(
              'Min Billing',
              '${r.minimumBillingQuantity} ${r.minimumBillingUnit}',
            ),
          if (r.mobilizationCharge?.isNotEmpty ?? false)
            _buildInfoRow('Mobilization Charge', r.mobilizationCharge!),
          if (r.demobilizationCharge?.isNotEmpty ?? false)
            _buildInfoRow('Demobilization Charge', r.demobilizationCharge!),
          if (r.depositAmount?.isNotEmpty ?? false)
            _buildInfoRow('Deposit Amount', r.depositAmount!),
          if (r.overtimeTerms?.isNotEmpty ?? false)
            _buildInfoRow('Overtime Terms', r.overtimeTerms!),
          if (r.includedOperatingLimits?.isNotEmpty ?? false)
            _buildInfoRow('Operating Limits', r.includedOperatingLimits!),
          if (r.fuelResponsibility != null)
            _buildInfoRow('Fuel Resp.', r.fuelResponsibility!.label),
          if (r.operatorResponsibility != null)
            _buildInfoRow('Operator Resp.', r.operatorResponsibility!.label),
          if (r.maintenanceResponsibility != null)
            _buildInfoRow(
              'Maintenance Resp.',
              r.maintenanceResponsibility!.label,
            ),
          if (r.transportResponsibility != null)
            _buildInfoRow('Transport Resp.', r.transportResponsibility!.label),
        ],
      );
    }
    final p = machine.provided!;
    return _buildInfoCard(
      context,
      children: [
        if (p.providingVendorId?.isNotEmpty ?? false)
          _buildInfoRow('Providing Vendor ID', p.providingVendorId!),
        if (p.providingContractorId?.isNotEmpty ?? false)
          _buildInfoRow('Providing Contractor ID', p.providingContractorId!),
        if (p.authorizationReference?.isNotEmpty ?? false)
          _buildInfoRow('Authorization Ref', p.authorizationReference!),
        if (p.availabilityStart?.isNotEmpty ?? false)
          _buildInfoRow('Availability Start', p.availabilityStart!),
        if (p.availabilityEnd?.isNotEmpty ?? false)
          _buildInfoRow('Availability End', p.availabilityEnd!),
        if (p.fuelResponsibility != null)
          _buildInfoRow('Fuel Resp.', p.fuelResponsibility!.label),
        if (p.operatorResponsibility != null)
          _buildInfoRow('Operator Resp.', p.operatorResponsibility!.label),
        if (p.maintenanceResponsibility != null)
          _buildInfoRow(
            'Maintenance Resp.',
            p.maintenanceResponsibility!.label,
          ),
        if (p.transportResponsibility != null)
          _buildInfoRow('Transport Resp.', p.transportResponsibility!.label),
      ],
    );
  }

  Widget _buildDocumentTile(
    BuildContext context,
    String machineId,
    String siteId,
    MachineDocumentItem doc,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRestricted = doc.accessCleared == false;
    final canPreview = !isRestricted && doc.url != null && doc.url!.isNotEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Icon(
            doc.isPdf
                ? Icons.picture_as_pdf_outlined
                : Icons.description_outlined,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.documentTypeName ?? doc.documentTypeId,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (doc.documentNumber != null || doc.issueDate != null)
                  Text(
                    [
                      if (doc.documentNumber != null)
                        'No: ${doc.documentNumber}',
                      if (doc.issueDate != null)
                        'Issued: ${doc.issueDate!.split('T').first}',
                    ].join(' • '),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                if (doc.remarks != null && doc.remarks!.isNotEmpty)
                  Text(
                    doc.remarks!,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: isRestricted ? 'Access restricted' : 'Preview document',
            icon: Icon(
              isRestricted
                  ? Icons.lock_outline_rounded
                  : Icons.visibility_outlined,
              color: canPreview
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
            ),
            onPressed: () => openMachineDocumentPreview(
              context,
              machineId: machineId,
              siteId: siteId,
              doc: doc,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionTile(BuildContext context, MachineSubmission sub) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = _outcomeColor(sub.outcome);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Revision #${sub.revision}',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  sub.outcome.label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (sub.submittedAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Submitted: ${sub.submittedAt}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
          if (sub.reason != null && sub.reason!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Remarks: ${sub.reason}',
              style: const TextStyle(fontSize: 11.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEventTile(BuildContext context, MachineLifecycleEvent ev) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.history_rounded, size: 18, color: Colors.blueGrey),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ev.displayTitle,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (ev.message != null && ev.message!.isNotEmpty)
                  Text(ev.message!, style: const TextStyle(fontSize: 11.5)),
                Text(
                  [
                    if (ev.actorName != null) ev.actorName!,
                    if (ev.createdAt.isNotEmpty) ev.createdAt,
                  ].join(' • '),
                  style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _MachineFuelHistoryTab extends StatefulWidget {
  final MachineRecord machine;
  final int refreshSeed;

  const _MachineFuelHistoryTab({
    required this.machine,
    this.refreshSeed = 0,
  });

  @override
  State<_MachineFuelHistoryTab> createState() => _MachineFuelHistoryTabState();
}

class _MachineFuelHistoryTabState extends State<_MachineFuelHistoryTab> {
  late final MachineryFuelBloc _fuelBloc;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _fuelBloc = MachineryFuelBloc(
      fuelRepository: ServiceLocator.instance.get<MachineryFuelRepository>(),
      onboardingRepository:
          ServiceLocator.instance.get<MachineryOnboardingRepository>(),
      operatorRepository:
          ServiceLocator.instance.get<MachineryOperatorRepository>(),
    )..add(LoadMachineFuelHistoryRequested(machineId: widget.machine.id));
  }

  @override
  void didUpdateWidget(covariant _MachineFuelHistoryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _reload();
    }
  }

  @override
  void dispose() {
    _fuelBloc.close();
    super.dispose();
  }

  void _reload() {
    _fuelBloc.add(
      LoadMachineFuelHistoryRequested(
        machineId: widget.machine.id,
        from: _fromDate != null
            ? AppDateFormatter.formatApiDate(_fromDate!)
            : null,
        to: _toDate != null ? AppDateFormatter.formatApiDate(_toDate!) : null,
      ),
    );
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final initial = isFrom
        ? (_fromDate ?? DateTime.now().subtract(const Duration(days: 30)))
        : (_toDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _fromDate = picked;
      } else {
        _toDate = picked;
      }
    });
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _fuelBloc,
      child: BlocConsumer<MachineryFuelBloc, MachineryFuelState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: AppPalette.success,
              ),
            );
            _fuelBloc.add(const ClearMachineryFuelMessages());
            _reload();
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppPalette.danger,
              ),
            );
            _fuelBloc.add(const ClearMachineryFuelMessages());
          }
        },
        builder: (context, state) {
          final totalLitres = state.machineFills.fold<num>(
            0,
            (sum, f) => sum + f.quantityLitres,
          );
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isFrom: true),
                        icon: const Icon(Icons.date_range_outlined, size: 16),
                        label: Text(
                          _fromDate != null
                              ? 'From: ${AppDateFormatter.formatDisplay(_fromDate!)}'
                              : 'From Date',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isFrom: false),
                        icon: const Icon(Icons.date_range_outlined, size: 16),
                        label: Text(
                          _toDate != null
                              ? 'To: ${AppDateFormatter.formatDisplay(_toDate!)}'
                              : 'To Date',
                        ),
                      ),
                    ),
                    if (_fromDate != null || _toDate != null)
                      IconButton(
                        tooltip: 'Clear Dates',
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          setState(() {
                            _fromDate = null;
                            _toDate = null;
                          });
                          _reload();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Fills: ${state.machineFills.length}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Total Dispensed: $totalLitres L',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppPalette.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (state.isLoadingFills)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.machineFills.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: CommonEmptyState(
                      icon: Icons.local_gas_station_outlined,
                      title: 'No Fuel Fills',
                      message:
                          'No direct issues or fuel fills recorded for this machine.',
                    ),
                  )
                else
                  ...state.machineFills.map(
                    (FuelFillRecord record) => _FuelHistoryCard(
                      record: record,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FuelFillDetailScreen(
                              record: record,
                              machine: widget.machine,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FuelHistoryCard extends StatelessWidget {
  final FuelFillRecord record;
  final VoidCallback onTap;

  const _FuelHistoryCard({
    required this.record,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = theme.colorScheme.onSurfaceVariant;
    final ackColor = FuelIssueActionsSheet.ackColor(record.acknowledgement);
    final subtitleParts = <String>[
      AppDateFormatter.formatDateTimeFromIso(record.dispensedAt),
      if (record.workLocationText?.isNotEmpty ?? false)
        record.workLocationText!,
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppPalette.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.local_gas_station_rounded,
                  color: AppPalette.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${record.quantityLitres} L',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (record.fuelType != null &&
                            record.fuelType!.isNotEmpty)
                          _FuelChip(
                            label: record.fuelType!,
                            color: AppPalette.primary,
                          ),
                        if (record.hasAcknowledgement) ...[
                          const SizedBox(width: 6),
                          _FuelChip(
                            label: record.acknowledgement.label,
                            color: ackColor,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitleParts.join(' • '),
                      style: TextStyle(fontSize: 12, color: muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (record.hourMeterReading != null ||
                        record.odometerReading != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        [
                          if (record.hourMeterReading != null)
                            'Hr: ${record.hourMeterReading}',
                          if (record.odometerReading != null)
                            'Odo: ${record.odometerReading}',
                        ].join(' • '),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _FuelChip extends StatelessWidget {
  final String label;
  final Color color;

  const _FuelChip({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
