import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/core/theme/app_text_theme.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/theme/tv_focus_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The app's dark theme; see AppTheme.darkTheme.
ThemeData buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: AppTheme.fontFamily,
    colorScheme: ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: const Color(0xFF1E1E1E),
      error: Colors.redAccent,
    ),
    scaffoldBackgroundColor: const Color(0xFF121212),
    focusColor: TvFocusTheme.focusColor,
    textTheme: buildAppTextTheme(Colors.white),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
    iconButtonTheme: TvFocusTheme.iconButtonTheme,
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        textStyle: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      ).copyWith(side: TvFocusTheme.side()),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.bottomGradientConnected,
        textStyle: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ).copyWith(side: TvFocusTheme.side()),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style:
          OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            textStyle: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.1,
            ),
            side: const BorderSide(color: Colors.white70, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          ).copyWith(
            side: TvFocusTheme.side(
              const BorderSide(color: Colors.white70, width: 1.5),
            ),
          ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      labelStyle: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: Colors.white70,
      ),
      hintStyle: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: Colors.white38,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      color: const Color(0xFF1E1E1E),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      titleTextStyle: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 22.sp,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
      contentTextStyle: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: Colors.white70,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: Colors.grey.shade800,
      thickness: 1,
      space: 1,
    ),
  );
}
