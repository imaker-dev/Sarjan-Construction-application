import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/labour_photo_widget.dart';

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
            final isValid = err == null && res?['valid'] == true;
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: isWaiting
                  ? const Padding(
                      padding: EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 14),
                          Text(
                            WorkforceStrings.verifyGateQrTitle,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    )
                  : _buildScanResultPopup(
                      context: ctx,
                      bloc: bloc,
                      res: res,
                      err: err,
                      isValid: isValid,
                    ),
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

  Widget _buildScanResultPopup({
    required BuildContext context,
    required WorkforceBloc bloc,
    required Map<String, dynamic>? res,
    required String? err,
    required bool isValid,
  }) {
    final theme = Theme.of(context);
    final accent = isValid ? AppPalette.success : AppPalette.danger;
    final name = (res?['name'] ?? '').toString().trim();
    final code = (res?['code'] ?? '').toString().trim();
    final site = (res?['site'] ?? '').toString().trim();
    final contractor = (res?['contractor'] ?? '').toString().trim();
    final status = (res?['status'] ?? '').toString().trim();
    final photoUrl = (res?['photoUrl'] ?? '').toString().trim();
    final jobRole = (res?['jobRole'] ?? '').toString().trim();
    final trade = (res?['tradeCategory'] ?? '').toString().trim();
    final skillCategory = (res?['skillCategory'] ?? '').toString().trim();
    final skillLevel = (res?['skillLevel'] ?? '').toString().trim();
    final fitnessStatus = (res?['fitnessStatus'] ?? '').toString().trim();
    final fitnessUntil = (res?['fitnessUntil'] ?? '').toString().trim();
    final roleSkillText = [
      if (jobRole.isNotEmpty) jobRole,
      if (trade.isNotEmpty && trade != jobRole) trade,
      if (skillCategory.isNotEmpty) skillCategory,
      if (skillLevel.isNotEmpty) skillLevel,
    ].join(' • ');
    final fitnessText = [
      if (fitnessStatus.isNotEmpty) fitnessStatus,
      if (fitnessUntil.isNotEmpty)
        'until ${fitnessUntil.split('T').first}',
    ].join(' ');
    final headerText =
        err ?? res?['message']?.toString() ?? WorkforceStrings.verifyGateQrTitle;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  isValid
                      ? Icons.verified_user_rounded
                      : Icons.error_outline_rounded,
                  color: accent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    headerText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (err == null && name.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                LabourPhotoAvatar(
                  key: ValueKey('scan_${code}_$photoUrl'),
                  name: name,
                  photoUrl: photoUrl.isEmpty ? null : photoUrl,
                  size: 62,
                  backgroundColor:
                      theme.colorScheme.primary.withValues(alpha: 0.12),
                  textColor: theme.colorScheme.primary,
                  border: Border.all(
                    color: accent.withValues(alpha: 0.45),
                    width: 2,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (code.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                code,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          if (status.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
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
            const Divider(height: 20),
            if (site.isNotEmpty)
              _popupDetailRow(Icons.location_on_outlined, 'Site', site),
            if (contractor.isNotEmpty)
              _popupDetailRow(Icons.business_outlined,
                  WorkforceStrings.contractor, contractor),
            if (roleSkillText.isNotEmpty)
              _popupDetailRow(Icons.engineering_outlined,
                  WorkforceStrings.skillCategory1, roleSkillText),
            if (fitnessText.isNotEmpty)
              _popupDetailRow(
                  Icons.health_and_safety_outlined, 'Fitness', fitnessText),
          ],
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: FilledButton(
              onPressed: () {
                bloc.add(const ClearWorkforceMessagesEvent());
                Navigator.pop(context);
              },
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _popupDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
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
