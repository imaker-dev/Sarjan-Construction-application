import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';

class CreateMachineRequestScreen extends StatefulWidget {
  const CreateMachineRequestScreen({super.key});

  @override
  State<CreateMachineRequestScreen> createState() =>
      _CreateMachineRequestScreenState();
}

class _CreateMachineRequestScreenState
    extends State<CreateMachineRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final MachineryRepository _repo = MachineryRepository();

  final _requesterController = TextEditingController(
    text: MachineryStrings.erRajeshSharmaLeadSiteEngineer,
  );
  final _departmentController = TextEditingController(
    text: MachineryStrings.siteEngineering,
  );
  final _projectController = TextEditingController(
    text: MachineryStrings.sarjanHeightsHighriseTower,
  );
  final _siteController = TextEditingController(
    text: MachineryStrings.towerBExcavationZone,
  );
  final _workLocationController = TextEditingController(
    text: MachineryStrings.substructureGrid4,
  );
  final _workDescController = TextEditingController();
  final _durationController = TextEditingController(
    text: MachineryStrings.txt801,
  );
  final _startTimeController = TextEditingController(
    text: MachineryStrings.txt0830Am,
  );
  final _endTimeController = TextEditingController(
    text: MachineryStrings.txt0530Pm,
  );

  MachineryCategory _selectedCategory = MachineryCategory.excavator;
  BookingPriority _selectedPriority = BookingPriority.normal;
  DateTime _requiredDate = DateTime.now().add(const Duration(days: 1));
  bool _operatorRequired = true;

  @override
  void dispose() {
    _requesterController.dispose();
    _departmentController.dispose();
    _projectController.dispose();
    _siteController.dispose();
    _workLocationController.dispose();
    _workDescController.dispose();
    _durationController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final id = 'REQ-${DateTime.now().millisecondsSinceEpoch % 10000}';
    final reqNo = 'REQ-MACH-${DateTime.now().millisecondsSinceEpoch % 1000}';

    final newRequest = MachineBookingRequest(
      id: id,
      requestNo: reqNo,
      requestingDepartment: _departmentController.text.trim(),
      requestedBy: _requesterController.text.trim(),
      project: _projectController.text.trim(),
      site: _siteController.text.trim(),
      machineCategory: _selectedCategory,
      requiredDate: _requiredDate,
      startTime: _startTimeController.text.trim(),
      endTime: _endTimeController.text.trim(),
      expectedDurationHours:
          double.tryParse(_durationController.text.trim()) ?? 8.0,
      workLocation: _workLocationController.text.trim(),
      workDescription: _workDescController.text.trim(),
      operatorRequired: _operatorRequired,
      priority: _selectedPriority,
      status: BookingRequestStatus.pendingReview,
      submissionTime: DateTime.now(),
    );

    _repo.createBookingRequest(newRequest);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Machine Request ${newRequest.requestNo} submitted!'),
        backgroundColor: AppPalette.success,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.createMachineRequest,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.mach022SiteEngineeringBooking,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 14),
          children: [
            const AppSectionHeader(
              title: MachineryStrings.requestingAuthority,
              badge: MachineryStrings.requester,
            ),
            const SizedBox(height: 10),

            AppTextField(
              controller: _requesterController,
              labelText: MachineryStrings.requestedBy,
              hintText: MachineryStrings.engineerName,
              prefixIcon: Icons.person_outline,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _departmentController,
                    labelText: MachineryStrings.department,
                    hintText: MachineryStrings.siteEngineering,
                    prefixIcon: Icons.business_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    controller: _projectController,
                    labelText: MachineryStrings.project,
                    hintText: MachineryStrings.projectName,
                    prefixIcon: Icons.apartment_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _siteController,
                    labelText: MachineryStrings.siteZone,
                    hintText: MachineryStrings.eGTowerBBasin,
                    prefixIcon: Icons.place_outlined,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter site' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    controller: _workLocationController,
                    labelText: MachineryStrings.specificWorkSpot,
                    hintText: MachineryStrings.gridLineArea,
                    prefixIcon: Icons.pin_drop_outlined,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter location'
                        : null,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            const AppSectionHeader(
              title: MachineryStrings.machineryRequirements,
              badge: MachineryStrings.equipment,
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<MachineryCategory>(
              isExpanded: true,
              initialValue: _selectedCategory,
              decoration: InputDecoration(
                labelText: MachineryStrings.txtRequiredMachineCategory,
                prefixIcon: const Icon(Icons.precision_manufacturing_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: MachineryCategory.values.map((c) {
                return DropdownMenuItem(
                  value: c,
                  child: Text(c.label, style: const TextStyle(fontSize: 13)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCategory = val);
              },
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? Colors.white12
                      : Colors.grey.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        color: theme.colorScheme.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            MachineryStrings.requiredDateLabel,
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            DateFormat(
                              'EEEE, dd MMM yyyy',
                            ).format(_requiredDate),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _requiredDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 60)),
                      );
                      if (picked != null) {
                        setState(() => _requiredDate = picked);
                      }
                    },
                    child: const Text(MachineryStrings.btnChange),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _startTimeController,
                    labelText: MachineryStrings.startTime,
                    hintText: MachineryStrings.txt0830Am,
                    prefixIcon: Icons.access_time_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppTextField(
                    controller: _endTimeController,
                    labelText: MachineryStrings.endTime,
                    hintText: MachineryStrings.txt0530Pm,
                    prefixIcon: Icons.access_time_filled_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppTextField(
                    controller: _durationController,
                    labelText: MachineryStrings.durationHrs,
                    hintText: MachineryStrings.txt801,
                    prefixIcon: Icons.timer_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                MachineryStrings.operatorRequiredByDept,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                MachineryStrings.operatorWillBeDispatchedWithMachineryAss,
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              value: _operatorRequired,
              onChanged: (val) => setState(() => _operatorRequired = val),
            ),

            const SizedBox(height: 14),
            const AppSectionHeader(
              title: MachineryStrings.workDescriptionPriority,
              badge: MachineryStrings.details,
            ),
            const SizedBox(height: 10),

            AppTextField(
              controller: _workDescController,
              labelText: MachineryStrings.workDescriptionScope,
              hintText:
                  MachineryStrings.eGDeepBasementFoundationPitDiggingRockClea,
              maxLines: 3,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please describe work scope'
                  : null,
            ),
            const SizedBox(height: 12),

            const Text(
              MachineryStrings.bookingPriorityLabel,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Row(
              children: BookingPriority.values.map((p) {
                final isSelected = _selectedPriority == p;
                Color chipColor;
                switch (p) {
                  case BookingPriority.normal:
                    chipColor = Colors.teal;
                    break;
                  case BookingPriority.high:
                    chipColor = Colors.orange;
                    break;
                  case BookingPriority.urgent:
                    chipColor = AppPalette.danger;
                    break;
                }

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _selectedPriority = p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? chipColor.withValues(alpha: 0.15)
                              : (isDark
                                    ? const Color(0xFF1E293B)
                                    : Colors.white),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? chipColor
                                : (isDark
                                      ? Colors.white12
                                      : Colors.grey.withValues(alpha: 0.2)),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            p.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? chipColor
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            AppButton(
              text: MachineryStrings.submitMachineBooking,
              icon: Icons.send_rounded,
              onPressed: _submit,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
