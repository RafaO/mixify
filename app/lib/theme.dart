import 'package:flutter/material.dart';

const _accent = Color(0xFF2EDB7F);
const _background = Color(0xFF0E1110);
const _surface = Color(0xFF181D1A);
const _surfaceHigh = Color(0xFF232A26);

const screenPadding = 20.0;

ThemeData buildAppTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: _accent,
    brightness: Brightness.dark,
  ).copyWith(
    primary: _accent,
    onPrimary: const Color(0xFF00210F),
    surface: _background,
    surfaceContainerLow: _surface,
    surfaceContainer: _surface,
    surfaceContainerHigh: _surfaceHigh,
    surfaceContainerHighest: _surfaceHigh,
  );
  final text = ThemeData(brightness: Brightness.dark).textTheme;
  final cardShape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  const buttonSize = Size.fromHeight(56);
  final buttonText =
      text.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w700);

  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: _background,
    textTheme: text.copyWith(
      headlineMedium: text.headlineMedium
          ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: _background,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleSpacing: screenPadding,
      titleTextStyle: text.titleLarge?.copyWith(
          fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5),
    ),
    cardTheme: CardThemeData(
      color: _surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: cardShape,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: _surface,
      selectedColor: _accent,
      showCheckmark: false,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      labelStyle: text.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: WidgetStateColor.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? colors.onPrimary
                : colors.onSurface),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        textStyle: buttonText,
        shape: const StadiumBorder(),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: _surface,
      showDragHandle: true,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: _surfaceHigh,
      contentTextStyle:
          text.bodyLarge?.copyWith(color: colors.onSurface, fontSize: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _surfaceHigh,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.label,
      labelColor: colors.onSurface,
      unselectedLabelColor: colors.onSurfaceVariant,
      labelStyle: buttonText,
      unselectedLabelStyle: buttonText,
    ),
  );
}
