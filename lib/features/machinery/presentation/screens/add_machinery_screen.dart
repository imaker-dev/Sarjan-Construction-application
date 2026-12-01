import 'package:image_picker/image_picker.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class AddMachineryScreen extends StatefulWidget {
  const AddMachineryScreen({super.key});

  @override
  State<AddMachineryScreen> createState() => _AddMachineryScreenState();
}

class _AddMachineryScreenState extends State<AddMachineryScreen> {
  final _formKey = GlobalKey<FormState>();
  final MachineryRepository _repo = MachineryRepository();

  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _serialController = TextEditingController();
  final _regNoController = TextEditingController();
  final _hourMeterController = TextEditingController(text: MachineryStrings.txt00);
  final _tankCapacityController = TextEditingController(text: MachineryStrings.txt150);
  final _projectController =
      TextEditingController(text: MachineryStrings.sarjanHeightsHighriseTower);
  final _siteController =
      TextEditingController(text: MachineryStrings.towerBFoundationPit);
  final _locationController =
      TextEditingController(text: MachineryStrings.centralPlantYard);

  final _vendorNameController = TextEditingController();
  final _vendorContactController = TextEditingController();
  final _agreementNoController = TextEditingController();
  final _rentalRateController = TextEditingController(text: MachineryStrings.txt50000);

  MachineryCategory _selectedCategory = MachineryCategory.excavator;
  MachineryOwnership _selectedOwnership = MachineryOwnership.company;
  final MachineryCondition _selectedCondition = MachineryCondition.good;
  final ImagePicker _imagePicker = ImagePicker();
  final List<String> _selectedImagePaths = [];

  Future<void> _pickMultipleImages() async {
    try {
      final picked = await _imagePicker.pickMultiImage(imageQuality: 85);
      if (picked.isEmpty) return;
      setState(() {
        for (final file in picked) {
          if (!_selectedImagePaths.contains(file.path)) {
            _selectedImagePaths.add(file.path);
          }
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${MachineryStrings.imagePickFailedPrefix}$e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    }
  }

  Future<void> _captureFromCamera() async {
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (photo == null) return;
      setState(() {
        if (!_selectedImagePaths.contains(photo.path)) {
          _selectedImagePaths.add(photo.path);
        }
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(MachineryStrings.cameraUnavailableMsg),
          backgroundColor: AppPalette.warning,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _serialController.dispose();
    _regNoController.dispose();
    _hourMeterController.dispose();
    _tankCapacityController.dispose();
    _projectController.dispose();
    _siteController.dispose();
    _locationController.dispose();
    _vendorNameController.dispose();
    _vendorContactController.dispose();
    _agreementNoController.dispose();
    _rentalRateController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final id = 'MACH-${DateTime.now().millisecondsSinceEpoch % 10000}';
    final code =
        '${_selectedCategory.name.substring(0, 3).toUpperCase()}-${DateTime.now().millisecondsSinceEpoch % 1000}';

    RentedDetails? rented;
    if (_selectedOwnership == MachineryOwnership.rented) {
      rented = RentedDetails(
        vendorName: _vendorNameController.text.trim().isEmpty
            ? 'General Plant Vendor'
            : _vendorNameController.text.trim(),
        vendorContact: _vendorContactController.text.trim(),
        agreementNo: _agreementNoController.text.trim().isEmpty
            ? 'AGR-${DateTime.now().millisecondsSinceEpoch % 10000}'
            : _agreementNoController.text.trim(),
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 90)),
        rentalRate:
            double.tryParse(_rentalRateController.text.trim()) ?? 50000.0,
      );
    }

    final newMachine = MachineryAsset(
      id: id,
      machineCode: code,
      machineName: _nameController.text.trim(),
      category: _selectedCategory,
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      serialNumber: _serialController.text.trim(),
      registrationNumber: _regNoController.text.trim().isEmpty
          ? 'UNREGISTERED'
          : _regNoController.text.trim(),
      ownership: _selectedOwnership,
      condition: _selectedCondition,
      status: MachineryStatus.available,
      currentProject: _projectController.text.trim(),
      currentSite: _siteController.text.trim(),
      currentWorkLocation: _locationController.text.trim(),
      hourMeterReading:
          double.tryParse(_hourMeterController.text.trim()) ?? 0.0,
      fuelTankCapacityLiters:
          double.tryParse(_tankCapacityController.text.trim()) ?? 150.0,
      currentFuelLevelPercent: 100.0,
      rentedDetails: rented,
      imageUrl: _selectedImagePaths.isNotEmpty ? _selectedImagePaths.first : '',
      imagePaths: List.unmodifiable(_selectedImagePaths),
      lastInspectionDate: DateTime.now(),
    );

    _repo.addMachine(newMachine);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Machinery ${newMachine.machineCode} added to Fleet!'),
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
            Text(MachineryStrings.registerMachineryAsset,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(MachineryStrings.mach009NewEquipmentOnboarding,
                style: TextStyle(fontSize: 10, color: Colors.grey)),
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
              title: MachineryStrings.assetIdentification,
              badge: MachineryStrings.step1,
            ),
            const SizedBox(height: 10),

            AppTextField(
              controller: _nameController,
              labelText: MachineryStrings.machineNameDesignation,
              hintText: MachineryStrings.eGCaterpillar320dHydraulicExcavator,
              prefixIcon: Icons.precision_manufacturing_rounded,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter machine name' : null,
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<MachineryCategory>(
              isExpanded: true,
              initialValue: _selectedCategory,
              decoration: InputDecoration(
                labelText: MachineryStrings.machineryCategory1,
                prefixIcon: const Icon(Icons.category_outlined),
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

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _brandController,
                    labelText: MachineryStrings.brandMake,
                    hintText: MachineryStrings.eGCaterpillarJcb,
                    prefixIcon: Icons.business_outlined,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter brand'
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    controller: _modelController,
                    labelText: MachineryStrings.model,
                    hintText: MachineryStrings.eG320d23dx,
                    prefixIcon: Icons.settings_outlined,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter model'
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _serialController,
                    labelText: MachineryStrings.serialNumber,
                    hintText: MachineryStrings.chassisSerialNo,
                    prefixIcon: Icons.numbers_outlined,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter serial number'
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    controller: _regNoController,
                    labelText: MachineryStrings.registrationNoLabel,
                    hintText: MachineryStrings.eGGj06Ex1234,
                    prefixIcon: Icons.badge_outlined,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            const AppSectionHeader(
              title: MachineryStrings.ownershipCondition,
              badge: MachineryStrings.step2,
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _buildChoiceCard(
                    title: MachineryStrings.companyOwned,
                    selected:
                        _selectedOwnership == MachineryOwnership.company,
                    onTap: () => setState(
                        () => _selectedOwnership = MachineryOwnership.company),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildChoiceCard(
                    title: MachineryStrings.rentedMachine,
                    selected: _selectedOwnership == MachineryOwnership.rented,
                    onTap: () => setState(
                        () => _selectedOwnership = MachineryOwnership.rented),
                  ),
                ),
              ],
            ),

            if (_selectedOwnership == MachineryOwnership.rented) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      MachineryStrings.rentedFleetAgreementDetails,
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _vendorNameController,
                      labelText: MachineryStrings.vendorNameLabel,
                      hintText: MachineryStrings.eGShriRamEarthmovers,
                      prefixIcon: Icons.storefront_outlined,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _vendorContactController,
                            labelText: MachineryStrings.vendorPhone,
                            hintText: MachineryStrings.txt9198250Xxxxx,
                            prefixIcon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: AppTextField(
                            controller: _rentalRateController,
                            labelText: MachineryStrings.monthlyRate,
                            hintText: MachineryStrings.txt50000,
                            prefixIcon: Icons.currency_rupee_rounded,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 18),
            const AppSectionHeader(
              title: MachineryStrings.locationInitialReadings,
              badge: MachineryStrings.step3,
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _hourMeterController,
                    labelText: MachineryStrings.currentHourMeter,
                    hintText: MachineryStrings.txt00,
                    prefixIcon: Icons.timer_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter meter reading'
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    controller: _tankCapacityController,
                    labelText: MachineryStrings.fuelTankLiters,
                    hintText: MachineryStrings.txt150,
                    prefixIcon: Icons.local_gas_station_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            AppTextField(
              controller: _projectController,
              labelText: MachineryStrings.assignedProject,
              hintText: MachineryStrings.eGSarjanHeightsHighriseTower,
              prefixIcon: Icons.apartment_outlined,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter project' : null,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _siteController,
                    labelText: MachineryStrings.siteZone,
                    hintText: MachineryStrings.towerBFoundationPit,
                    prefixIcon: Icons.place_outlined,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter site' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    controller: _locationController,
                    labelText: MachineryStrings.initialLocation,
                    hintText: MachineryStrings.centralPlantYard,
                    prefixIcon: Icons.pin_drop_outlined,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            const AppSectionHeader(
              title: MachineryStrings.machineryPhotos,
              badge: MachineryStrings.step4,
            ),
            const SizedBox(height: 10),
            _buildPhotosSection(theme, isDark),

            const SizedBox(height: 24),

            AppButton(
              text: MachineryStrings.registerMachineryAsset,
              icon: Icons.check_circle_outline_rounded,
              onPressed: _submit,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotosSection(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickMultipleImages,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text(
                    MachineryStrings.addPhotosGallery,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _captureFromCamera,
                  icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                  label: const Text(
                    MachineryStrings.takePhotoCamera,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_selectedImagePaths.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? Colors.white10 : Colors.grey.shade200,
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.collections_outlined, size: 20, color: Colors.grey),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      MachineryStrings.noPhotosAddedYet,
                      style: TextStyle(fontSize: 11.5, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedImagePaths.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final path = _selectedImagePaths[index];
                  return Stack(
                    children: [
                      MachineryImageThumbnail(
                        imagePath: path,
                        width: 96,
                        height: 96,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      if (index == 0)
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
                              MachineryStrings.coverPhotoBadge,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        right: 4,
                        top: 4,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedImagePaths.removeAt(index);
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChoiceCard({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : (isDark ? const Color(0xFF1E293B) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : (isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2)),
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
