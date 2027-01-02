import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

/// Displays a user's profile photo (from [memoryBytes] or cached [photoUrl])
/// and cleanly falls back to the uppercase first letter of [name].
///
/// Renders as a circle by default (using [radius]), or as a rounded square when
/// [borderRadius] is provided.
class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final Uint8List? memoryBytes;
  final String name;
  final String fallbackInitial;
  final double radius;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? textColor;
  final double? fontSize;
  final FontWeight fontWeight;

  const UserAvatar({
    super.key,
    this.photoUrl,
    this.memoryBytes,
    required this.name,
    this.fallbackInitial = 'U',
    this.radius = 20,
    this.borderRadius,
    this.backgroundColor,
    this.textColor,
    this.fontSize,
    this.fontWeight = FontWeight.w800,
  });

  String get _initial {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) return trimmed[0].toUpperCase();
    return fallbackInitial;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = radius * 2;
    final bg = backgroundColor ?? theme.colorScheme.primary;
    final fg = textColor ?? Colors.white;
    final effectiveFontSize = fontSize ?? (radius * 0.8);

    final fallback = Container(
      width: size,
      height: size,
      color: bg,
      alignment: Alignment.center,
      child: Text(
        _initial,
        style: TextStyle(
          color: fg,
          fontSize: effectiveFontSize,
          fontWeight: fontWeight,
        ),
      ),
    );

    Widget content;
    final bytes = memoryBytes;
    final url = photoUrl?.trim();

    if (bytes != null && bytes.isNotEmpty) {
      content = Image.memory(
        bytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else if (url != null && url.isNotEmpty) {
      content = AppCachedImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: fallback,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else {
      content = fallback;
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: SizedBox(
          width: size,
          height: size,
          child: content,
        ),
      );
    }

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: content,
      ),
    );
  }
}
