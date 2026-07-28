import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// The single entry point for Drape's editorial / minimal design system.
ThemeData buildDrapeTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: DrapeColors.clay,
    brightness: Brightness.light,
  ).copyWith(
    primary: DrapeColors.clay,
    onPrimary: DrapeColors.white,
    secondary: DrapeColors.clay,
    surface: DrapeColors.paper,
    onSurface: DrapeColors.ink,
    surfaceContainerHighest: DrapeColors.linen,
    surfaceContainer: DrapeColors.linen,
    outline: DrapeColors.mist,
    outlineVariant: DrapeColors.line,
    error: DrapeColors.error,
  );

  final textTheme = DrapeTypography.textTheme();

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: DrapeColors.paper,
    splashFactory: InkSparkle.splashFactory,

    // Native page motion: Android's predictive-back transition (back-swipe peeks
    // the previous screen) and a Cupertino slide on iOS.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: DrapeColors.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      foregroundColor: DrapeColors.ink,
      iconTheme: const IconThemeData(color: DrapeColors.ink),
      // Keep transparent, dark-icon system bars on screens with an AppBar.
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    ),

    cardTheme: CardThemeData(
      color: DrapeColors.linen,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: const BorderSide(color: DrapeColors.line),
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: DrapeColors.line,
      thickness: 1,
      space: 1,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: DrapeColors.linen,
      selectedColor: DrapeColors.clayWash,
      side: const BorderSide(color: DrapeColors.line),
      labelStyle: textTheme.labelMedium!.copyWith(color: DrapeColors.slate),
      secondaryLabelStyle: textTheme.labelMedium!.copyWith(color: DrapeColors.clay),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
      showCheckmark: false,
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DrapeColors.clay,
        foregroundColor: DrapeColors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DrapeColors.ink,
        minimumSize: const Size.fromHeight(52),
        textStyle: textTheme.labelLarge,
        side: const BorderSide(color: DrapeColors.ink),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DrapeColors.clay,
        textStyle: textTheme.labelLarge,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DrapeColors.linen,
      contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.md),
      hintStyle: textTheme.bodyMedium!.copyWith(color: DrapeColors.mist),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: const BorderSide(color: DrapeColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: const BorderSide(color: DrapeColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: const BorderSide(color: DrapeColors.clay, width: 1.5),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: DrapeColors.paper,
      surfaceTintColor: Colors.transparent,
      indicatorColor: DrapeColors.clayWash,
      elevation: 0,
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? DrapeColors.clay : DrapeColors.slate, size: 24);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return textTheme.labelSmall!.copyWith(
          color: selected ? DrapeColors.clay : DrapeColors.mist,
          letterSpacing: 0.4,
        );
      }),
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: DrapeColors.ink,
      contentTextStyle: textTheme.bodyMedium!.copyWith(color: DrapeColors.paper),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm)),
    ),
  );
}
