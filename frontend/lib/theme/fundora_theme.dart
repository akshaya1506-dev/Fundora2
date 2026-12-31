import 'package:material_ui/material_ui.dart';

/// Brand color tokens for Fundora.
abstract final class FundoraColors {
  static const Color royalPurple = Color(0xFF35205B);
  static const Color lavender = Color(0xFFA78BFA);
  static const Color coral = Color(0xFFFF8066);
  static const Color warmIvory = Color(0xFFFFF9F2);

  // Supporting shades derived from the core palette
  static const Color deepPurpleSurface = Color(0xFF1F1336);
  static const Color darkCardSurface = Color(0xFF2B1B4A);
  static const Color ivoryCardSurface = Color(0xFFFFFFFF);
  static const Color ivoryContainer = Color(0xFFF6EDE3);
  static const Color lavenderTint = Color(0xFFEDE7FF);
  static const Color coralTint = Color(0xFFFFEAE5);
  static const Color purpleOutline = Color(0xFFD6CBE9);
  static const Color textPrimary = Color(0xFF22153B);
  static const Color textMuted = Color(0xFF6B5D82);
}

/// Centralized Material 3 light and dark themes for Fundora.
abstract final class FundoraTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: FundoraColors.royalPurple,
      onPrimary: FundoraColors.warmIvory,
      primaryContainer: FundoraColors.lavenderTint,
      onPrimaryContainer: FundoraColors.royalPurple,
      secondary: FundoraColors.lavender,
      onSecondary: FundoraColors.royalPurple,
      secondaryContainer: FundoraColors.lavenderTint,
      onSecondaryContainer: FundoraColors.royalPurple,
      tertiary: FundoraColors.coral,
      onTertiary: Colors.white,
      tertiaryContainer: FundoraColors.coralTint,
      onTertiaryContainer: FundoraColors.royalPurple,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: FundoraColors.warmIvory,
      onSurface: FundoraColors.textPrimary,
      surfaceContainerHighest: FundoraColors.ivoryContainer,
      onSurfaceVariant: FundoraColors.textMuted,
      outline: FundoraColors.purpleOutline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FundoraColors.warmIvory,
      appBarTheme: const AppBarTheme(
        backgroundColor: FundoraColors.royalPurple,
        foregroundColor: FundoraColors.warmIvory,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: FundoraColors.ivoryCardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: FundoraColors.purpleOutline),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FundoraColors.royalPurple,
          foregroundColor: FundoraColors.warmIvory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FundoraColors.coral,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FundoraColors.royalPurple,
          side: const BorderSide(color: FundoraColors.lavender, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: FundoraColors.coral,
        foregroundColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: FundoraColors.warmIvory,
        indicatorColor: FundoraColors.lavender.withValues(alpha: 0.35),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: FundoraColors.royalPurple);
          }
          return const IconThemeData(color: FundoraColors.textMuted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: FundoraColors.royalPurple,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: FundoraColors.textMuted,
            fontSize: 12,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: FundoraColors.lavenderTint,
        selectedColor: FundoraColors.royalPurple,
        labelStyle: const TextStyle(color: FundoraColors.royalPurple),
        secondaryLabelStyle: const TextStyle(color: FundoraColors.warmIvory),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FundoraColors.purpleOutline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FundoraColors.purpleOutline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FundoraColors.lavender, width: 2),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: FundoraColors.purpleOutline,
        thickness: 1,
      ),
    );
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: FundoraColors.lavender,
      onPrimary: FundoraColors.royalPurple,
      primaryContainer: FundoraColors.royalPurple,
      onPrimaryContainer: FundoraColors.warmIvory,
      secondary: FundoraColors.coral,
      onSecondary: FundoraColors.royalPurple,
      secondaryContainer: FundoraColors.darkCardSurface,
      onSecondaryContainer: FundoraColors.warmIvory,
      tertiary: FundoraColors.coral,
      onTertiary: Colors.white,
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      surface: FundoraColors.deepPurpleSurface,
      onSurface: FundoraColors.warmIvory,
      surfaceContainerHighest: FundoraColors.darkCardSurface,
      onSurfaceVariant: FundoraColors.lavenderTint,
      outline: Color(0xFF4A3670),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FundoraColors.deepPurpleSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: FundoraColors.royalPurple,
        foregroundColor: FundoraColors.warmIvory,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: FundoraColors.darkCardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF4A3670)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: FundoraColors.coral,
        foregroundColor: FundoraColors.royalPurple,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: FundoraColors.royalPurple,
        indicatorColor: FundoraColors.lavender.withValues(alpha: 0.25),
      ),
    );
  }
}
