import 'package:flutter/material.dart';

  enum AppColorTheme {
    orange(
      label: 'Orange (Default)',
      primary: Color(0xFFF97316),
      secondary: Color(0xFFF59E0B),
    ),

    blue(
      label: 'Blue',
      primary: Color(0xFF5D87FF),
      secondary: Color(0xFF44B7F7),
    ),
    emerald(
      label: 'Emerald',
      primary: Color(0xFF10B981),
      secondary: Color(0xFF06B6D4),
    ),
    rose(
      label: 'Rose',
      primary: Color(0xFFE11D48),
      secondary: Color(0xFFF43F5E),
    ),
    violet(
      label: 'Violet',
      primary: Color(0xFF753CEF),
      secondary: Color(0xFFB63CEF),
    );

  final String label;
  final Color primary;
  final Color secondary;

  const AppColorTheme({
    required this.label,
    required this.primary,
    required this.secondary,
  });

  Color get color => primary;

  static AppColorTheme fromName(String name) {
    return AppColorTheme.values.firstWhere(
      (t) => t.name.toLowerCase() == name.toLowerCase(),
      orElse: () => AppColorTheme.orange,
    );
  }
}

class AppPalette {
  AppPalette._();

  static const Color primary = Color(0xFF753CEF);
  static const Color success = Color(0xFF22C55E);
  static const Color danger = Color(0xFFEF4444);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  static const Color neutralDark = Color(0xFF29262F);

  static const Color darkBackground = Color(0xFF1C2536);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkSheet = Color(0xFF111827);
  static const Color darkDialog = Color(0xFF202B3E);
  static const Color darkForeground = Color(0xFFF8FAFC);
  static const Color darkMuted = Color(0xFF94A3B8);

  static const Color grey100 = Color(0xFFFAF9FB);
  static const Color grey200 = Color(0xFFF4F2F6);
  static const Color grey300 = Color(0xFFE9E7ED);
  static const Color grey400 = Color(0xFFD4D1DA);
  static const Color grey500 = Color(0xFFAAA6B2);
  static const Color grey600 = Color(0xFF817C8B);
  static const Color grey700 = Color(0xFF625D6B);
  static const Color grey800 = Color(0xFF45414D);
  static const Color grey900 = Color(0xFF29262F);
}

class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
  });

  static const AppSemanticColors light = AppSemanticColors(
    success: AppPalette.success,
    warning: AppPalette.warning,
    danger: AppPalette.danger,
    info: AppPalette.info,
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    info: Color(0xFF60A5FA),
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
    );
  }

  @override
  AppSemanticColors lerp(
    covariant ThemeExtension<AppSemanticColors>? other,
    double t,
  ) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      info: Color.lerp(info, other.info, t) ?? info,
    );
  }
}

extension SemanticColorsExtension on BuildContext {
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}
