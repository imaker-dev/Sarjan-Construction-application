import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';

class QrAttendanceScannerScreen extends StatefulWidget {
  const QrAttendanceScannerScreen({super.key});

  @override
  State<QrAttendanceScannerScreen> createState() =>
      _QrAttendanceScannerScreenState();
}

class _QrAttendanceScannerScreenState extends State<QrAttendanceScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scannerAnimController;
  final MobileScannerController _cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  bool _isTorchOn = false;
  bool _isHandlingScan = false;

  @override
  void initState() {
    super.initState();
    _scannerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scannerAnimController.dispose();
    _cameraController.dispose();
    super.dispose();
  }

  Future<void> _onQrDetected(BarcodeCapture capture) async {
    if (_isHandlingScan) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue?.trim())
        .whereType<String>()
        .firstWhere((v) => v.isNotEmpty, orElse: () => '');
    if (raw.isEmpty) return;

    setState(() => _isHandlingScan = true);
    await _cameraController.stop();
    if (!mounted) return;

    final bloc = context.read<WorkforceBloc>();
    bloc.add(const ClearWorkforceMessagesEvent());
    bloc.add(VerifyQrEvent(raw));

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => BlocProvider.value(
        value: bloc,
        child: BlocBuilder<WorkforceBloc, WorkforceState>(
          builder: (context, state) {
            final res = state.qrVerificationResult;
            final err = state.errorMessage;
            final isWaiting = res == null && err == null;
            final isValid = res?['valid'] == true;
            return AlertDialog(
              title: const Text(WorkforceStrings.verifyGateQrTitle),
              content: isWaiting
                  ? const SizedBox(
                      height: 60,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          err ?? res?['message']?.toString() ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: (err == null && isValid)
                                ? AppPalette.success
                                : AppPalette.danger,
                          ),
                        ),
                        if (err == null) ...[
                          const SizedBox(height: 8),
                          if ((res?['name'] ?? '').toString().isNotEmpty)
                            Text('${res!['name']} (${res['code'] ?? ''})'),
                          if ((res?['site'] ?? '').toString().isNotEmpty)
                            Text('Site: ${res!['site']}'),
                          if ((res?['status'] ?? '').toString().isNotEmpty)
                            Text('Status: ${res!['status']}'),
                        ],
                      ],
                    ),
              actions: [
                TextButton(
                  onPressed: () {
                    bloc.add(const ClearWorkforceMessagesEvent());
                    Navigator.pop(ctx);
                  },
                  child: const Text('Done'),
                ),
              ],
            );
          },
        ),
      ),
    );

    if (mounted) {
      setState(() => _isHandlingScan = false);
      await _cameraController.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text(WorkforceStrings.verifyGateQrTitle),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _isTorchOn ? Colors.amber : Colors.white,
            ),
            tooltip: WorkforceStrings.flashlight,
            onPressed: () async {
              await _cameraController.toggleTorch();
              if (mounted) {
                setState(() {
                  _isTorchOn = !_isTorchOn;
                });
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            MobileScanner(
              controller: _cameraController,
              onDetect: _onQrDetected,
            ),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white54, width: 1.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    child: _bracketCorner(theme, true, true),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: _bracketCorner(theme, true, false),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: _bracketCorner(theme, false, true),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: _bracketCorner(theme, false, false),
                  ),
                  AnimatedBuilder(
                    animation: _scannerAnimController,
                    builder: (context, child) {
                      return Positioned(
                        top: 25 + (_scannerAnimController.value * 200),
                        child: Container(
                          width: 230,
                          height: 2.5,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                theme.colorScheme.primary
                                    .withValues(alpha: 0.1),
                                theme.colorScheme.primary,
                                theme.colorScheme.primary
                                    .withValues(alpha: 0.1),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 32,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  WorkforceStrings.alignWorkerLabourCardQrCodeWithinFrame,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bracketCorner(ThemeData theme, bool isTop, bool isLeft) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        border: Border(
          top: isTop
              ? BorderSide(color: theme.colorScheme.primary, width: 3.5)
              : BorderSide.none,
          bottom: !isTop
              ? BorderSide(color: theme.colorScheme.primary, width: 3.5)
              : BorderSide.none,
          left: isLeft
              ? BorderSide(color: theme.colorScheme.primary, width: 3.5)
              : BorderSide.none,
          right: !isLeft
              ? BorderSide(color: theme.colorScheme.primary, width: 3.5)
              : BorderSide.none,
        ),
      ),
    );
  }
}
