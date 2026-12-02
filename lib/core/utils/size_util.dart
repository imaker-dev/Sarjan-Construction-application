import 'package:flutter/material.dart';

class SizeUtil {
  SizeUtil._();

  static double width(BuildContext context, [double percentage = 100]) =>
      MediaQuery.sizeOf(context).width * (percentage / 100);

  static double height(BuildContext context, [double percentage = 100]) =>
      MediaQuery.sizeOf(context).height * (percentage / 100);

  static EdgeInsets paddingAll(BuildContext context, double percentage) =>
      EdgeInsets.all(width(context, percentage));

  static EdgeInsets paddingSymmetric(
    BuildContext context, {
    double horizontal = 0,
    double vertical = 0,
  }) =>
      EdgeInsets.symmetric(
        horizontal: width(context, horizontal),
        vertical: height(context, vertical),
      );

  static EdgeInsets marginAll(BuildContext context, double percentage) =>
      EdgeInsets.all(width(context, percentage));

  static EdgeInsets marginSymmetric(
    BuildContext context, {
    double horizontal = 0,
    double vertical = 0,
  }) =>
      EdgeInsets.symmetric(
        horizontal: width(context, horizontal),
        vertical: height(context, vertical),
      );

  static Widget verticalSpace(BuildContext context, double percentage) =>
      SizedBox(height: height(context, percentage));

  static Widget horizontalSpace(BuildContext context, double percentage) =>
      SizedBox(width: width(context, percentage));

  static double scale(double size, BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final factor = screenWidth / 375.0;
    return (size * factor).clamp(size * 0.85, size * 1.3);
  }

  static double getDynamicSpacing(BuildContext context, double baseSpacing) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 360) return baseSpacing * 0.85;
    if (width > 600) return baseSpacing * 1.15;
    return baseSpacing;
  }
}

extension SizeExtension on BuildContext {
  double w(double percentage) => SizeUtil.width(this, percentage);
  double h(double percentage) => SizeUtil.height(this, percentage);
  EdgeInsets pAll(double percentage) => SizeUtil.paddingAll(this, percentage);
  EdgeInsets pSymmetric({double h = 0, double v = 0}) =>
      SizeUtil.paddingSymmetric(this, horizontal: h, vertical: v);
  EdgeInsets mAll(double percentage) => SizeUtil.marginAll(this, percentage);
  EdgeInsets mSymmetric({double h = 0, double v = 0}) =>
      SizeUtil.marginSymmetric(this, horizontal: h, vertical: v);
  Widget vSpace(double percentage) => SizeUtil.verticalSpace(this, percentage);
  Widget hSpace(double percentage) => SizeUtil.horizontalSpace(this, percentage);
  bool get isSmallScreen => MediaQuery.sizeOf(this).width < 380;
}
