import 'package:flutter/material.dart';

class MachinePhotoThumb extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final double borderRadius;
  final bool enablePreview;
  final String? previewTitle;

  const MachinePhotoThumb({
    super.key,
    required this.imageUrl,
    this.size = 56,
    this.borderRadius = 12,
    this.enablePreview = false,
    this.previewTitle,
  });

  void _openPreview(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(previewTitle ?? 'Machine Photo'),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            InteractiveViewer(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Padding(
                    padding: EdgeInsets.all(32),
                    child: Icon(Icons.broken_image_outlined, size: 48),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final cardBg = theme.brightness == Brightness.dark
        ? Colors.black
        : Colors.white;
    final url = imageUrl?.trim();
    final hasUrl = url != null && url.isNotEmpty;

    final box = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasUrl
          ? Image.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: cs.primary,
                    ),
                  ),
                );
              },
              errorBuilder: (_, __, ___) => Icon(
                Icons.precision_manufacturing_rounded,
                size: size * 0.45,
                color: cs.primary,
              ),
            )
          : Icon(
              Icons.precision_manufacturing_rounded,
              size: size * 0.45,
              color: cs.primary,
            ),
    );

    if (!enablePreview || !hasUrl) return box;
    return GestureDetector(onTap: () => _openPreview(context), child: box);
  }
}
