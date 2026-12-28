import 'package:flutter/material.dart';

import 'models/check.dart' show CheckStatus;

const double mobileBreakpoint = 700;

const double contentWidth = 1120;

ThemeData buildTheme(Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: Colors.deepPurple,
    brightness: brightness,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: 'Roboto',
    visualDensity: VisualDensity.standard,
  );
  final text = base.textTheme;

  const buttonSize = Size(64, 48);
  const buttonPadding = EdgeInsets.symmetric(horizontal: 24);

  OutlineInputBorder inputBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    textTheme: text.copyWith(
      displayMedium: text.displayMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
        height: 1.1,
      ),
      displaySmall: text.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.15,
      ),
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
      ),
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      bodyLarge: text.bodyLarge?.copyWith(letterSpacing: 0.1),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colorScheme.surfaceContainerLow,
      contentPadding: const EdgeInsets.all(20),
      enabledBorder: inputBorder(colorScheme.outlineVariant, 1),
      focusedBorder: inputBorder(colorScheme.primary, 2),
      errorBorder: inputBorder(colorScheme.error, 1),
      focusedErrorBorder: inputBorder(colorScheme.error, 2),
    ),
  );
}

({Color container, Color accent}) statusColors(
  BuildContext context,
  CheckStatus status,
) {
  final cs = Theme.of(context).colorScheme;
  final dark = cs.brightness == Brightness.dark;

  return switch (status) {
    CheckStatus.verified => dark
        ? (container: const Color(0xff3d7131), accent: const Color(0xff7ce265))
        : (container: const Color(0xff95ff7d), accent: const Color(0xff3d7131)),
    CheckStatus.questionable => dark
        ? (container: const Color(0xff743700), accent: const Color(0xfffdba0b))
        : (container: const Color(0xffffdb80), accent: const Color(0xffb46000)),
    CheckStatus.falseInfo => dark
        ? (container: const Color(0xff8b1f12), accent: const Color(0xffec9291))
        : (container: const Color(0xfffcddda), accent: const Color(0xffe43731)),
    CheckStatus.empty => dark
        ? (container: cs.onPrimary, accent: cs.primary)
        : (container: cs.primary, accent: cs.onPrimary),
  };
}

BorderRadius groupRadius({required bool isFirst, required bool isLast}) {
  return BorderRadius.vertical(
    top: Radius.circular(isFirst ? 18 : 4),
    bottom: Radius.circular(isLast ? 18 : 4),
  );
}
