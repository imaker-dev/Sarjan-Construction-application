import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/qr_scanner_overlay.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fleet_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fleet_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fleet_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_details_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machine_qr_card_widget.dart';

class MachineQrScannerScreen extends StatefulWidget {
  const MachineQrScannerScreen({super.key});

  @override
  State<MachineQrScannerScreen> createState() => _MachineQrScannerScreenState();
}

class _MachineQrScannerScreenState extends State<MachineQrScannerScreen> {
  final MobileScannerController _cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  late final MachineryFleetBloc _bloc;
  bool _isHandlingScan = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    _bloc = MachineryFleetBloc(
      repository: ServiceLocator.instance.get<MachineryOnboardingRepository>(),
    );
  }

  @override
  void dispose() {
    _cameraController.dispose();
    _bloc.close();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isHandlingScan) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue?.trim())
        .whereType<String>()
        .firstWhere((v) => v.isNotEmpty, orElse: () => '');
    if (raw.isEmpty) return;

    setState(() => _isHandlingScan = true);
    await _cameraController.stop();
    _bloc.add(ScanMachineQrRequested(raw));
  }

  Future<void> _resumeScanner() async {
    _bloc.add(const ClearMachineryFleetMessage());
    setState(() => _isHandlingScan = false);
    await _cameraController.start();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<MachineryFleetBloc, MachineryFleetState>(
        listener: (context, state) {
          final machine = state.scannedMachine;
          if (machine != null) {
            AppBottomSheet.showContent<void>(
              context,
              title: machine.name,
              subtitle: machine.code,
              icon: Icons.qr_code_2_rounded,
              isDismissible: false,
              enableDrag: false,
              showCloseButton: false,
              builder: (ctx) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MachineQrCardWidget(
                    card: MachineQrCard.fromMachine(machine),
                    photoUrl: machine.primaryPhotoUrl,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            AppBottomSheet.pop<void>(ctx);
                            _resumeScanner();
                          },
                          child: const Text('Scan Another'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) => MachineDetailsScreen(
                                    machineId: machine.id,
                                    initialRecord: machine,
                                  ),
                                ),
                              );
                            },
                            child: const Text('Open Machine'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            );
          } else if (state.errorMessage != null && !state.isScanning) {
            AppBottomSheet.showContent<void>(
              context,
              title: 'Scan Failed',
              icon: Icons.error_outline_rounded,
              iconColor: AppPalette.danger,
              isDismissible: false,
              enableDrag: false,
              showCloseButton: false,
              builder: (ctx) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(state.errorMessage!),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            AppBottomSheet.pop<void>(ctx);
                            Navigator.of(context).pop();
                          },
                          child: const Text('Close'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            AppBottomSheet.pop<void>(ctx);
                            _resumeScanner();
                          },
                          child: const Text('Scan Again'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              children: [
                MobileScanner(
                  controller: _cameraController,
                  onDetect: _onDetect,
                ),
                QrScannerOverlay(
                  title: 'Scan Machine QR',
                  hintText: "Place the machine's QR code inside the frame",
                  torchOn: _torchOn,
                  onBack: () => Navigator.of(context).maybePop(),
                  onToggleTorch: () async {
                    await _cameraController.toggleTorch();
                    if (mounted) setState(() => _torchOn = !_torchOn);
                  },
                  loadingOverlay: state.isScanning
                      ? Container(
                          color: Colors.black54,
                          child: const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(color: Colors.white),
                                SizedBox(height: 12),
                                Text(
                                  'Looking up machine...',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
