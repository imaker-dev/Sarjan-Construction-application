import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

class MachineryImageThumbnail extends StatelessWidget {
  final String imagePath;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final IconData fallbackIcon;
  final BoxFit fit;

  const MachineryImageThumbnail({
    super.key,
    required this.imagePath,
    this.width = 64,
    this.height = 64,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.fallbackIcon = Icons.precision_manufacturing_rounded,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget fallback() => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: borderRadius,
      ),
      child: Icon(
        fallbackIcon,
        size: width * 0.45,
        color: theme.colorScheme.primary.withValues(alpha: 0.65),
      ),
    );

    if (imagePath.trim().isEmpty) {
      return fallback();
    }

    Widget imageWidget;
    if (kIsWeb ||
        imagePath.startsWith('http://') ||
        imagePath.startsWith('https://')) {
      imageWidget = AppCachedImage(imageUrl: 
        imagePath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback(),
      );
    } else if (imagePath.startsWith('assets/')) {
      imageWidget = Image.asset(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback(),
      );
    } else {
      imageWidget = Image.file(
        File(imagePath),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback(),
      );
    }

    return ClipRRect(borderRadius: borderRadius, child: imageWidget);
  }
}

void showFullScreenImageGallery(
  BuildContext context,
  List<String> imagePaths, {
  int initialIndex = 0,
}) {
  if (imagePaths.isEmpty) return;
  final safeInitial = initialIndex.clamp(0, imagePaths.length - 1);
  final controller = PageController(initialPage: safeInitial);
  int currentIndex = safeInitial;

  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.92),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: SafeArea(
            child: Stack(
              children: [
                PageView.builder(
                  controller: controller,
                  itemCount: imagePaths.length,
                  onPageChanged: (index) {
                    setDialogState(() => currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    final size = MediaQuery.of(context).size;
                    return Center(
                      child: InteractiveViewer(
                        minScale: 0.8,
                        maxScale: 4.0,
                        child: MachineryImageThumbnail(
                          imagePath: imagePaths[index],
                          width: size.width,
                          height: size.height * 0.78,
                          borderRadius: BorderRadius.zero,
                          fit: BoxFit.contain,
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${currentIndex + 1} / ${imagePaths.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
