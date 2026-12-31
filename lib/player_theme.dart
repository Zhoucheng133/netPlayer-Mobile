import 'package:flutter/material.dart';

ThemeData playerTheme(Brightness brightness, Color seedColor) {
  final night = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
    surface: night ? const Color(0xff202127) : Colors.white,
    onSurface: night ? const Color(0xfffafaff) : const Color(0xff222433),
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  return ThemeData(
    brightness: brightness,
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    fontFamily: 'PuHui',
    iconTheme: IconThemeData(color: colors.onSurface, size: 20),
    splashFactory: InkSparkle.splashFactory,
    listTileTheme: const ListTileThemeData(
      mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.basic),
      contentPadding: EdgeInsets.symmetric(horizontal: 12),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(40, 42),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 42),
        shape: shape,
        foregroundColor: colors.onSurface,
        side: BorderSide(
          color: night ? Colors.white24 : const Color(0xffd8dbe5),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(30, 36),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: const TextStyle(fontSize: 13, fontFamily: 'PuHui'),
        shape: shape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: night ? const Color(0xff2a2b31) : const Color(0xfff6f7fa),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: colors.primary),
      ),
    ),
    dividerTheme: DividerThemeData(
      space: 1,
      thickness: 1,
      color: night ? Colors.white12 : const Color(0xffe9eaf0),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: shape,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

BoxDecoration inputContainerDecoration(BuildContext context) => BoxDecoration(
  color: Theme.of(context).brightness == Brightness.dark
      ? const Color(0xff505050)
      : Colors.white,
  borderRadius: BorderRadius.circular(10),
  boxShadow: [
    BoxShadow(color: Colors.grey.withAlpha(2), spreadRadius: 1, blurRadius: 5),
  ],
);
