import 'package:material_ui/material_ui.dart';

const petrol = Color(0xFF075E5A);
const orange = Color(0xFFF27742);
const paper = Color(0xFFF6F6F0);
const ink = Color(0xFF153C3A);

const heroForeground = Colors.white;
const heroMuted = Color(0xFFCEE5DE);
const heroAction = Color(0xFFF6E8BC);
const heroOutline = Color(0xFF75A59B);
const heroAccent = Color(0xFFF4CE90);
const welcomeTile = Color(0xFFF9E8B7);
const onOrange = Color(0xFF2C211A);
const sampleLabel = Color(0xFF9A421E);

ThemeData campusTheme(bool dark) {
  final scheme = ColorScheme.fromSeed(
    seedColor: petrol,
    brightness: dark ? Brightness.dark : Brightness.light,
    primary: dark ? const Color(0xFF8BD7C9) : petrol,
    secondary: orange,
    surface: dark ? const Color(0xFF142B2B) : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'IBMPlexSansArabic',
    scaffoldBackgroundColor: dark ? const Color(0xFF0D2020) : paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
    ),
    textTheme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light)
        .textTheme
        .apply(
          fontFamily: 'IBMPlexSansArabic',
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 0,
      highlightElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(
          fontFamily: 'IBMPlexSansArabic',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide.none,
      labelStyle: TextStyle(
        fontFamily: 'IBMPlexSansArabic',
        color: scheme.onSurface,
      ),
      secondaryLabelStyle: TextStyle(
        fontFamily: 'IBMPlexSansArabic',
        color: scheme.onPrimaryContainer,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(
          fontFamily: 'IBMPlexSansArabic',
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
