import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';

class QrAttendanceScannerScreen extends StatefulWidget {
  const QrAttendanceScannerScreen({super.key});

  @override
  State<QrAttendanceScannerScreen> createState() =>
      _QrAttendanceScannerScreenState();
}

class _QrAttendanceScannerScreenState extends State<QrAttendanceScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scannerAnimController;
  bool _isTorchOn = false;
  final TextEditingController _manualIdController = TextEditingController();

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
    _manualIdController.dispose();
    super.dispose();
  }

  void _simulateScan(BuildContext context, [String? mockId]) {
    final state = context.read<WorkforceBloc>().state;
    final labourId = mockId ??
        (_manualIdController.text.trim().isNotEmpty
            ? _manualIdController.text.trim()
            : (state.allLabours.isNotEmpty ? state.allLabours.first.id : 'LBR-1001'));

    final labour = state.allLabours.firstWhere(
      (l) => l.id.toLowerCase() == labourId.toLowerCase(),
      orElse: () => state.allLabours.first,
    );

    final isAlreadyPresent =
        labour.attendanceStatus == LabourAttendanceStatus.present;
    final isInactive = labour.cardStatus != LabourCardStatus.active;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ScanResultSheet(
        labour: labour,
        isAlreadyPresent: isAlreadyPresent,
        isInactive: isInactive,
        onConfirmAttendance: () {
          Navigator.pop(ctx);
          context.read<WorkforceBloc>().add(
                RecordManualAttendanceEvent(
                  labourId: labour.id,
                  eventType: 'TVT QR Verification',
                  reason: 'Scanned via site entrance terminal',
                  time: '08:15 AM',
                ),
              );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Attendance verified for ${labour.name}!'),
              backgroundColor: AppPalette.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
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
        title: const Text(WorkforceStrings.qrAttendanceScanner),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _isTorchOn ? Colors.amber : Colors.white,
            ),
            tooltip: WorkforceStrings.flashlight,
            onPressed: () {
              setState(() {
                _isTorchOn = !_isTorchOn;
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 16, color: Colors.white70),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      WorkforceStrings.sarjanSkyriseTowerTowerBGeofenceOk,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [

                  Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white38, width: 1.5),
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
                                theme.colorScheme.primary.withValues(alpha: 0.1),
                                theme.colorScheme.primary,
                                theme.colorScheme.primary.withValues(alpha: 0.1),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: theme.colorScheme.primary,
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            const Text(
              WorkforceStrings.alignWorkerLabourCardQrCodeWithinFrame,
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),

            const Spacer(),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _manualIdController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: WorkforceStrings.orEnterLabourIdEGLbr1001,
                            hintStyle: const TextStyle(
                                color: Colors.white38, fontSize: 12.5),
                            filled: true,
                            fillColor: Colors.black.withValues(alpha: 0.3),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () => _simulateScan(context),
                        icon: const Icon(Icons.arrow_forward_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => _simulateScan(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: const Text(
                        WorkforceStrings.simulateScanCard,
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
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

class _ScanResultSheet extends StatelessWidget {
  final Labour labour;
  final bool isAlreadyPresent;
  final bool isInactive;
  final VoidCallback onConfirmAttendance;

  const _ScanResultSheet({
    required this.labour,
    required this.isAlreadyPresent,
    required this.isInactive,
    required this.onConfirmAttendance,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isInactive
                      ? AppPalette.danger.withValues(alpha: 0.15)
                      : (isAlreadyPresent
                          ? AppPalette.warning.withValues(alpha: 0.15)
                          : AppPalette.success.withValues(alpha: 0.15)),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isInactive
                      ? Icons.cancel_rounded
                      : (isAlreadyPresent
                          ? Icons.info_outline_rounded
                          : Icons.check_circle_rounded),
                  color: isInactive
                      ? AppPalette.danger
                      : (isAlreadyPresent
                          ? AppPalette.warning
                          : AppPalette.success),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isInactive
                          ? 'Card Blocked / Inactive'
                          : (isAlreadyPresent
                              ? WorkforceStrings.attendanceAlreadyRecorded
                              : WorkforceStrings.validAttendanceVerification),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isInactive
                            ? AppPalette.danger
                            : (isAlreadyPresent
                                ? AppPalette.warning
                                : AppPalette.success),
                      ),
                    ),
                    Text(
                      'Labour ID: ${labour.id}',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.15),
              ),
            ),
            child: Column(
              children: [
                _row('Worker Name', labour.name),
                _row('Contractor', labour.contractor),
                _row('Trade', '${labour.skillCategory} (${labour.skillLevel})'),
                _row('Geofence Check', 'Inside Site Zone (50m radius) - OK'),
                _row('Safety Induction', labour.inductionStatus.label),
                _row('Medical Status', labour.medicalStatus.label),
              ],
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: isInactive
                ? ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppPalette.danger),
                    child: const Text(WorkforceStrings.accessDeniedDismiss),
                  )
                : ElevatedButton(
                    onPressed: onConfirmAttendance,
                    child: Text(
                      isAlreadyPresent
                          ? WorkforceStrings.recordSecondaryTvtCheckIn
                          : WorkforceStrings.confirmTvtCheckIn,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
