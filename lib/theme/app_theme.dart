import 'package:material_ui/material_ui.dart';

/// Consistent 8dp/12dp spacing scale for the Academic Quiz UI.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;

  static const double cardRadius = 14.0;
  static const double minTouchTarget = 48.0;
}

/// Smooth subtle Fade + Slide transition route builder.
Route<T> buildSmoothRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.03, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Strict 3-color brand palette:
/// 1. Navy Blue:     #0B1F4B
/// 2. White:         #FFFFFF
/// 3. Golden Yellow: #F5B700
/// All surface tints, borders, and muted text derive strictly from these 3 colors.
class AppTheme {
  const AppTheme._();

  static const Color navyBlue = Color(0xFF0B1F4B);
  static const Color navyBlueLight = Color(0xFF1A3163);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF3F4F7);
  static const Color goldenYellow = Color(0xFFF5B700);
  static const Color goldenYellowSoft = Color(0xFFFFF4D1);
  static const Color cardBorder = Color(0xFFD6DAE2);
  static const Color mutedNavyText = Color(0xFF47577A);

  // Backward-compatible color aliases
  static const Color primaryBlue = navyBlue;
  static const Color secondaryTeal = navyBlueLight;
  static const Color accentOrange = goldenYellow;
  static const Color lightBackground = pureWhite;
  static const Color lightSurface = pureWhite;
  static const Color darkBackground = navyBlue;

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: navyBlue,
      onPrimary: pureWhite,
      primaryContainer: Color(0xFFE7EAF0),
      onPrimaryContainer: navyBlue,
      secondary: goldenYellow,
      onSecondary: navyBlue,
      secondaryContainer: goldenYellowSoft,
      onSecondaryContainer: navyBlue,
      tertiary: goldenYellow,
      onTertiary: navyBlue,
      tertiaryContainer: goldenYellowSoft,
      onTertiaryContainer: navyBlue,
      error: navyBlue,
      onError: pureWhite,
      errorContainer: goldenYellowSoft,
      onErrorContainer: navyBlue,
      surface: pureWhite,
      onSurface: navyBlue,
      surfaceContainerLowest: pureWhite,
      surfaceContainerLow: offWhite,
      surfaceContainer: Color(0xFFEBEEF3),
      surfaceContainerHigh: Color(0xFFE2E6EE),
      surfaceContainerHighest: Color(0xFFD6DAE2),
      onSurfaceVariant: mutedNavyText,
      outline: Color(0xFF9EA6B9),
      outlineVariant: cardBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: pureWhite,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: navyBlue,
        foregroundColor: pureWhite,
        iconTheme: IconThemeData(color: pureWhite),
        titleTextStyle: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: pureWhite,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: pureWhite,
        elevation: 1,
        shadowColor: navyBlue.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: const BorderSide(color: cardBorder, width: 1.0),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: navyBlue,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: navyBlue,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: navyBlue,
        ),
        titleSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: navyBlue,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.45,
          color: navyBlueLight,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          height: 1.4,
          color: mutedNavyText,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: navyBlue,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: navyBlue,
          foregroundColor: pureWhite,
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: navyBlue,
          side: const BorderSide(color: navyBlue),
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pureWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: navyBlue, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: pureWhite,
        indicatorColor: goldenYellow.withValues(alpha: 0.28),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? navyBlue
                : mutedNavyText,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: pureWhite,
        indicatorColor: goldenYellow.withValues(alpha: 0.28),
        selectedIconTheme: const IconThemeData(color: navyBlue),
        selectedLabelTextStyle: const TextStyle(
          color: navyBlue,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: goldenYellow,
      onPrimary: navyBlue,
      primaryContainer: navyBlueLight,
      onPrimaryContainer: pureWhite,
      secondary: goldenYellow,
      onSecondary: navyBlue,
      secondaryContainer: navyBlueLight,
      onSecondaryContainer: pureWhite,
      tertiary: goldenYellow,
      onTertiary: navyBlue,
      error: goldenYellow,
      onError: navyBlue,
      surface: Color(0xFF102759),
      onSurface: pureWhite,
      surfaceContainerLow: Color(0xFF152E64),
      surfaceContainerHighest: Color(0xFF1D3873),
      onSurfaceVariant: Color(0xFFD6DAE2),
      outline: Color(0xFF47577A),
      outlineVariant: Color(0xFF284073),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: navyBlue,
        foregroundColor: pureWhite,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF102759),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: goldenYellow,
          foregroundColor: navyBlue,
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
