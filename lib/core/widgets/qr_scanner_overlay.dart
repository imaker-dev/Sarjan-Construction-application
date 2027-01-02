import 'package:flutter/material.dart';

/// Shared modern QR scanner overlay matching the dark rounded-frame design.
/// Works identically for both Machinery and Safety/Workforce QR scanners while
/// keeping each screen's scanning logic untouched.
class QrScannerOverlay extends StatefulWidget {
  final String title;
  final String hintText;
  final bool torchOn;
  final VoidCallback onBack;
  final VoidCallback onToggleTorch;
  final Widget? loadingOverlay;

  const QrScannerOverlay({
    super.key,
    required this.title,
    required this.hintText,
    required this.torchOn,
    required this.onBack,
    required this.onToggleTorch,
    this.loadingOverlay,
  });

  @override
  State<QrScannerOverlay> createState() => _QrScannerOverlayState();
}

class _QrScannerOverlayState extends State<QrScannerOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final accent = Color.lerp(primary, Colors.white, 0.42) ?? primary;
    final topPad = MediaQuery.paddingOf(context).top;
    const double frameSize = 236;

    return Stack(
      children: [
        // Darkened mask with rounded-square cutout
        Positioned.fill(
          child: CustomPaint(
            painter: _ScannerCutoutPainter(
              frameSize: frameSize,
              borderRadius: 24,
              overlayColor: const Color(0xFF14111F).withValues(alpha: 0.72),
            ),
          ),
        ),

        // Corner brackets + animated scan line + hint text
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: frameSize,
                height: frameSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(frameSize, frameSize),
                      painter: _CornerBracketsPainter(
                        color: accent,
                        cornerLength: 36,
                        strokeWidth: 4,
                        radius: 24,
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _animController,
                      builder: (context, _) {
                        final top = 28 + (_animController.value * (frameSize - 56));
                        return Positioned(
                          top: top,
                          left: 22,
                          right: 22,
                          child: Container(
                            height: 2.5,
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(2),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.55),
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
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Text(
                  widget.hintText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),

        // Top controls bar (Back, Title, Flash)
        Positioned(
          top: topPad + 10,
          left: 16,
          right: 16,
          child: Row(
            children: [
              _TopCircleButton(
                icon: Icons.arrow_back_rounded,
                onTap: widget.onBack,
              ),
              Expanded(
                child: Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _TopCircleButton(
                icon: widget.torchOn
                    ? Icons.flash_on_rounded
                    : Icons.bolt_rounded,
                iconColor: widget.torchOn ? const Color(0xFFFACC15) : Colors.white,
                onTap: widget.onToggleTorch,
              ),
            ],
          ),
        ),

        if (widget.loadingOverlay != null) widget.loadingOverlay!,
      ],
    );
  }
}

class _TopCircleButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _TopCircleButton({
    required this.icon,
    this.iconColor = Colors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }
}

class _ScannerCutoutPainter extends CustomPainter {
  final double frameSize;
  final double borderRadius;
  final Color overlayColor;

  const _ScannerCutoutPainter({
    required this.frameSize,
    required this.borderRadius,
    required this.overlayColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 - 42),
      width: frameSize,
      height: frameSize,
    );
    final cutout = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(borderRadius)));
    final mask = Path.combine(PathOperation.difference, full, cutout);
    canvas.drawPath(mask, Paint()..color = overlayColor);
  }

  @override
  bool shouldRepaint(covariant _ScannerCutoutPainter oldDelegate) =>
      oldDelegate.frameSize != frameSize ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.overlayColor != overlayColor;
}

class _CornerBracketsPainter extends CustomPainter {
  final Color color;
  final double cornerLength;
  final double strokeWidth;
  final double radius;

  const _CornerBracketsPainter({
    required this.color,
    required this.cornerLength,
    required this.strokeWidth,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;
    final r = radius;
    final len = cornerLength;

    final path = Path()
      // Top-left
      ..moveTo(0, len)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(len, 0)
      // Top-right
      ..moveTo(w - len, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, len)
      // Bottom-left
      ..moveTo(0, h - len)
      ..lineTo(0, h - r)
      ..quadraticBezierTo(0, h, r, h)
      ..lineTo(len, h)
      // Bottom-right
      ..moveTo(w - len, h)
      ..lineTo(w - r, h)
      ..quadraticBezierTo(w, h, w, h - r)
      ..lineTo(w, h - len);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CornerBracketsPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.cornerLength != cornerLength ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.radius != radius;
}

/// Safe manual code entry dialog that owns and disposes its
/// [TextEditingController] strictly after the closing route animation ends,
/// preventing `_dependents.isEmpty` / `Duplicate GlobalKeys` assertions.
Future<String?> showManualQrCodeDialog(
  BuildContext context, {
  required String title,
  required String hintText,
  required String confirmLabel,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _ManualQrCodeDialog(
      title: title,
      hintText: hintText,
      confirmLabel: confirmLabel,
    ),
  );
}

class _ManualQrCodeDialog extends StatefulWidget {
  final String title;
  final String hintText;
  final String confirmLabel;

  const _ManualQrCodeDialog({
    required this.title,
    required this.hintText,
    required this.confirmLabel,
  });

  @override
  State<_ManualQrCodeDialog> createState() => _ManualQrCodeDialogState();
}

class _ManualQrCodeDialogState extends State<_ManualQrCodeDialog> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(_ctrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: widget.hintText,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
