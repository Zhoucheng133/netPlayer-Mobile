import 'package:flutter/material.dart';

ThemeData playerTheme(
  Brightness brightness,
  Color seedColor, {
  Color? accentColor,
}) {
  final night = brightness == Brightness.dark;
  final accent = accentColor ?? seedColor;
  final onAccent = ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
      ? Colors.white
      : const Color(0xff222433);
  final surface = night ? const Color(0xff202127) : Colors.white;
  final onSurface = night ? const Color(0xfffafaff) : const Color(0xff222433);
  final colors = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
    primary: accent,
    onPrimary: onAccent,
    primaryContainer: Color.alphaBlend(
      accent.withValues(alpha: night ? 0.24 : 0.12),
      surface,
    ),
    onPrimaryContainer: accent,
    surface: surface,
    onSurface: onSurface,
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
        backgroundColor: accent,
        foregroundColor: onAccent,
        minimumSize: const Size(40, 42),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: shape,
      ),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return night ? Colors.white12 : Colors.black12;
        }
        if (states.contains(WidgetState.selected)) {
          return accent;
        }
        return night ? const Color(0xff3a3b42) : const Color(0xffe3e5ec);
      }),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return night ? Colors.white38 : Colors.black26;
        }
        if (states.contains(WidgetState.selected)) {
          return onAccent;
        }
        return night ? const Color(0xffb1b4c1) : Colors.white;
      }),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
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
