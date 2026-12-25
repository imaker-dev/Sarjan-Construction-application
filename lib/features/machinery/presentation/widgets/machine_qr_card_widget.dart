import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class MachineQrCardWidget extends StatefulWidget {
  final MachineQrCard card;
  final String? photoUrl;
  final VoidCallback? onPrintPressed;

  const MachineQrCardWidget({
    super.key,
    required this.card,
    this.photoUrl,
    this.onPrintPressed,
  });

  @override
  State<MachineQrCardWidget> createState() => _MachineQrCardWidgetState();
}

class _MachineQrCardWidgetState extends State<MachineQrCardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  late final Animation<double> _flipAnimation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_isFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    setState(() => _isFront = !_isFront);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: _flipCard,
          child: AnimatedBuilder(
            animation: _flipAnimation,
            builder: (context, _) {
              final angle = _flipAnimation.value * pi;
              final showFront = angle <= pi / 2;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angle),
                child: showFront
                    ? _buildFront(theme)
                    : Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(pi),
                        child: _buildBack(theme),
                      ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _isFront
                  ? 'Tap card to flip for QR'
                  : 'Tap card to flip to front',
              style: TextStyle(
                fontSize: 11,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
            if (widget.onPrintPressed != null)
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: widget.onPrintPressed,
                icon: const Icon(Icons.print_outlined, size: 15),
                label: const Text(
                  'Refresh / Print',
                  style: TextStyle(fontSize: 11),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildCardShell(
    ThemeData theme, {
    required Widget body,
    required String headerBadge,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    final accent = widget.card.isRevoked
        ? AppPalette.danger
        : theme.colorScheme.primary;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final statusLabel = widget.card.isRevoked
        ? 'REVOKED'
        : (widget.card.cardStatus ?? 'ACTIVE');
    final statusColor = widget.card.isRevoked
        ? AppPalette.danger
        : AppPalette.success;

    return AspectRatio(
      aspectRatio: 1.586,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            children: [
              Positioned(
                right: -18,
                bottom: -18,
                child: Icon(
                  Icons.precision_manufacturing_rounded,
                  size: 110,
                  color: accent.withValues(alpha: 0.04),
                ),
              ),
              Row(
                children: [
                  Container(width: 6, color: accent),
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.08),
                            border: Border(
                              bottom: BorderSide(
                                color: accent.withValues(alpha: 0.15),
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.precision_manufacturing_rounded,
                                color: accent,
                                size: 17,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'SARJAN CONSTRUCTION · $headerBadge',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                    color: accent,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  statusLabel,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                            child: body,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFront(ThemeData theme) {
    final textColor = theme.colorScheme.onSurface;
    final subTextColor = textColor.withValues(alpha: 0.65);
    final primary = theme.colorScheme.primary;
    final c = widget.card;

    return _buildCardShell(
      theme,
      headerBadge: 'MACHINE ID',
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 66,
            height: 82,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: primary.withValues(alpha: 0.25)),
            ),
            child: (widget.photoUrl != null && widget.photoUrl!.isNotEmpty)
                ? MachineryImageThumbnail(
                    imagePath: widget.photoUrl!,
                    width: 66,
                    height: 82,
                    borderRadius: BorderRadius.circular(9),
                    fit: BoxFit.cover,
                  )
                : Icon(
                    Icons.precision_manufacturing_rounded,
                    color: primary,
                    size: 34,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.machineName.isNotEmpty ? c.machineName : c.machineCode,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${c.machineCode.isNotEmpty ? c.machineCode : c.machineId}'
                  '${c.ownershipType != null ? ' · ${c.ownershipType!.label}' : ''}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                _soberRow(
                  'Make / Model',
                  '${c.manufacturer ?? '-'} ${c.model ?? ''}'.trim(),
                  subTextColor,
                  textColor,
                ),
                _soberRow(
                  'Serial No.',
                  c.serialNumber?.isNotEmpty == true ? c.serialNumber! : '-',
                  subTextColor,
                  textColor,
                ),
                _soberRow(
                  'Category',
                  c.categoryName?.isNotEmpty == true ? c.categoryName! : '-',
                  subTextColor,
                  textColor,
                ),
                _soberRow(
                  'Site',
                  c.siteName?.isNotEmpty == true ? c.siteName! : '-',
                  subTextColor,
                  textColor,
                ),
                const Spacer(),
                Text(
                  c.registerState != null
                      ? 'Register: ${c.registerState!.label}'
                      : 'Tap to view QR code',
                  style: TextStyle(fontSize: 8.5, color: subTextColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBack(ThemeData theme) {
    final textColor = theme.colorScheme.onSurface;
    final subTextColor = textColor.withValues(alpha: 0.65);
    final primary = widget.card.isRevoked
        ? AppPalette.danger
        : theme.colorScheme.primary;
    final c = widget.card;

    return _buildCardShell(
      theme,
      headerBadge: 'QR VERIFICATION',
      body: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _soberRow(
                  'Machine',
                  c.machineCode.isNotEmpty ? c.machineCode : c.machineId,
                  subTextColor,
                  textColor,
                ),
                _soberRow(
                  'QR Card ID',
                  c.qrCardId.isNotEmpty ? c.qrCardId : '-',
                  subTextColor,
                  textColor,
                ),
                _soberRow(
                  'Issued At',
                  c.issuedAt?.isNotEmpty == true
                      ? c.issuedAt!.split('T').first
                      : '-',
                  subTextColor,
                  textColor,
                ),
                _soberRow(
                  'Ownership',
                  c.ownershipType?.label ?? '-',
                  subTextColor,
                  textColor,
                ),
                _soberRow(
                  'Register',
                  c.registerState?.label ?? '-',
                  subTextColor,
                  textColor,
                ),
                const Spacer(),
                Text(
                  'Property of Sarjan Construction ERP',
                  style: TextStyle(fontSize: 8, color: subTextColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: primary.withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                ),
                child: _buildQrVisual(primary),
              ),
              const SizedBox(height: 4),
              Text(
                c.machineCode.isNotEmpty ? c.machineCode : c.qrCardId,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                  color: primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQrVisual(Color accent) {
    final url = widget.card.qrImageUrl;
    if (url != null && url.startsWith('data:image/') && url.contains(',')) {
      try {
        final bytes = base64Decode(url.split(',').last);
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(
            bytes,
            width: 84,
            height: 84,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) =>
                Icon(Icons.qr_code_2_rounded, color: accent, size: 74),
          ),
        );
      } catch (_) {}
    }
    if (url != null && url.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          url,
          width: 84,
          height: 84,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              Icon(Icons.qr_code_2_rounded, color: accent, size: 74),
        ),
      );
    }
    return Icon(Icons.qr_code_2_rounded, color: accent, size: 74);
  }

  Widget _soberRow(
    String label,
    String value,
    Color labelColor,
    Color valueColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 1.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 68,
            child: Text(
              label,
              style: TextStyle(fontSize: 9, color: labelColor),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: valueColor,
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
