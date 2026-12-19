import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The text styles of both themes, in [defaultColor].
TextTheme buildAppTextTheme(Color defaultColor) {
  return TextTheme(
    displayLarge: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 57.sp,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.25,
      color: defaultColor,
    ),
    displayMedium: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 45.sp,
      fontWeight: FontWeight.w400,
      color: defaultColor,
    ),
    displaySmall: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 36.sp,
      fontWeight: FontWeight.w400,
      color: defaultColor,
    ),
    headlineLarge: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 32.sp,
      fontWeight: FontWeight.w400,
      color: defaultColor,
    ),
    headlineMedium: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 28.sp,
      fontWeight: FontWeight.w400,
      color: defaultColor,
    ),
    headlineSmall: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 24.sp,
      fontWeight: FontWeight.w400,
      color: defaultColor,
    ),
    titleLarge: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 22.sp,
      fontWeight: FontWeight.w500,
      color: defaultColor,
    ),
    titleMedium: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 16.sp,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
      color: defaultColor,
    ),
    titleSmall: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 14.sp,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      color: defaultColor,
    ),
    bodyLarge: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 16.sp,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
      color: defaultColor,
    ),
    bodyMedium: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 14.sp,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
      color: defaultColor,
    ),
    bodySmall: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 12.sp,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
      color: defaultColor,
    ),
    labelLarge: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 14.sp,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      color: defaultColor,
    ),
    labelMedium: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 12.sp,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      color: defaultColor,
    ),
    labelSmall: TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 11.sp,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      color: defaultColor,
    ),
  );
}
