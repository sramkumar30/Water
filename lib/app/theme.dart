import 'package:material_ui/material_ui.dart';

const _seed = Color(0xFF2F80ED);

ThemeData buildLightTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: _seed,
    brightness: Brightness.light,
  ),
  scaffoldBackgroundColor: const Color(0xFFF6FAFE),
  visualDensity: VisualDensity.adaptivePlatformDensity,
);

ThemeData buildDarkTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: _seed,
    brightness: Brightness.dark,
  ),
  visualDensity: VisualDensity.adaptivePlatformDensity,
);
