import 'package:flutter/material.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.inkMuted,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.success,
    required this.warning,
    required this.error,
    required this.divider,
    required this.heroStart,
    required this.heroEnd,
    required this.heroText,
    required this.heroMuted,
    required this.heroArc,
    required this.heroArcOver,
    required this.shadow,
  });

  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color inkMuted;
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color success;
  final Color warning;
  final Color error;
  final Color divider;
  final Color heroStart;
  final Color heroEnd;
  final Color heroText;
  final Color heroMuted;
  final Color heroArc;
  final Color heroArcOver;
  final Color shadow;

  static const AppPalette light = AppPalette(
    bg: Color(0xFFF5F1E8),
    surface: Color(0xFFFFFDF9),
    surfaceAlt: Color(0xFFEEE8DC),
    ink: Color(0xFF15231D),
    inkMuted: Color(0xFF5B6962),
    primary: Color(0xFF0E6B55),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFDCEEE6),
    accent: Color(0xFFC4472A),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFF9E2DA),
    success: Color(0xFF1D7A55),
    warning: Color(0xFF94610F),
    error: Color(0xFFB3261E),
    divider: Color(0xFFE4DED2),
    heroStart: Color(0xFF1A4A3D),
    heroEnd: Color(0xFF0B2A22),
    heroText: Color(0xFFF6FBF8),
    heroMuted: Color(0xFFB7D2C6),
    heroArc: Color(0xFFF5B85C),
    heroArcOver: Color(0xFFFF8A68),
    shadow: Color(0xFF0B2A22),
  );

  static const AppPalette dark = AppPalette(
    bg: Color(0xFF09120F),
    surface: Color(0xFF111D18),
    surfaceAlt: Color(0xFF18261F),
    ink: Color(0xFFEAF2ED),
    inkMuted: Color(0xFF9BADA4),
    primary: Color(0xFF70D9B9),
    onPrimary: Color(0xFF04251B),
    primarySoft: Color(0xFF173A2F),
    accent: Color(0xFFFF8A68),
    onAccent: Color(0xFF3D1005),
    accentSoft: Color(0xFF3E2119),
    success: Color(0xFF72D6A7),
    warning: Color(0xFFE7B45B),
    error: Color(0xFFFFB4AB),
    divider: Color(0xFF24362E),
    heroStart: Color(0xFF1B4B3E),
    heroEnd: Color(0xFF0E2B23),
    heroText: Color(0xFFF4FAF7),
    heroMuted: Color(0xFFB7D2C6),
    heroArc: Color(0xFFF5B85C),
    heroArcOver: Color(0xFFFF8A68),
    shadow: Color(0xFF000000),
  );

  @override
  AppPalette copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? ink,
    Color? inkMuted,
    Color? primary,
    Color? onPrimary,
    Color? primarySoft,
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? success,
    Color? warning,
    Color? error,
    Color? divider,
    Color? heroStart,
    Color? heroEnd,
    Color? heroText,
    Color? heroMuted,
    Color? heroArc,
    Color? heroArcOver,
    Color? shadow,
  }) {
    return AppPalette(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySoft: primarySoft ?? this.primarySoft,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      divider: divider ?? this.divider,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      heroText: heroText ?? this.heroText,
      heroMuted: heroMuted ?? this.heroMuted,
      heroArc: heroArc ?? this.heroArc,
      heroArcOver: heroArcOver ?? this.heroArcOver,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppPalette(
      bg: mix(bg, other.bg),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      ink: mix(ink, other.ink),
      inkMuted: mix(inkMuted, other.inkMuted),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primarySoft: mix(primarySoft, other.primarySoft),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentSoft: mix(accentSoft, other.accentSoft),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      error: mix(error, other.error),
      divider: mix(divider, other.divider),
      heroStart: mix(heroStart, other.heroStart),
      heroEnd: mix(heroEnd, other.heroEnd),
      heroText: mix(heroText, other.heroText),
      heroMuted: mix(heroMuted, other.heroMuted),
      heroArc: mix(heroArc, other.heroArc),
      heroArcOver: mix(heroArcOver, other.heroArcOver),
      shadow: mix(shadow, other.shadow),
    );
  }
}

extension AppPaletteAccess on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

ThemeData buildAppTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final palette = isDark ? AppPalette.dark : AppPalette.light;

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: palette.primary,
    onPrimary: palette.onPrimary,
    primaryContainer: palette.primarySoft,
    onPrimaryContainer: palette.ink,
    secondary: palette.accent,
    onSecondary: palette.onAccent,
    secondaryContainer: palette.accentSoft,
    onSecondaryContainer: palette.ink,
    tertiary: palette.warning,
    onTertiary: isDark ? const Color(0xFF2A1C04) : Colors.white,
    tertiaryContainer:
        isDark ? const Color(0xFF3B2B12) : const Color(0xFFF7E7CA),
    onTertiaryContainer: palette.ink,
    error: palette.error,
    onError: isDark ? const Color(0xFF690005) : Colors.white,
    errorContainer: isDark ? const Color(0xFF5A1512) : const Color(0xFFFADAD7),
    onErrorContainer: palette.ink,
    surface: palette.surface,
    onSurface: palette.ink,
    onSurfaceVariant: palette.inkMuted,
    surfaceContainerLowest:
        isDark ? const Color(0xFF0A130F) : const Color(0xFFFFFFFF),
    surfaceContainerLow:
        isDark ? const Color(0xFF0F1A16) : const Color(0xFFFFFDF9),
    surfaceContainer: palette.bg,
    surfaceContainerHigh: palette.surfaceAlt,
    surfaceContainerHighest:
        isDark ? const Color(0xFF203128) : const Color(0xFFE8E1D4),
    outline: isDark ? const Color(0xFF6D7F76) : const Color(0xFF8B958F),
    outlineVariant: palette.divider,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: isDark ? const Color(0xFFEAF2ED) : const Color(0xFF182A23),
    onInverseSurface:
        isDark ? const Color(0xFF15231D) : const Color(0xFFF1F7F3),
    inversePrimary: isDark ? const Color(0xFF0E6B55) : const Color(0xFF7AD9BA),
    surfaceTint: Colors.transparent,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: palette.bg,
  );

  final baseText = base.textTheme;
  final textTheme = baseText
      .copyWith(
        displayLarge: baseText.displayLarge?.copyWith(
          fontSize: 36,
          fontWeight: FontWeight.w800,
          height: 1.18,
          letterSpacing: -0.8,
        ),
        displayMedium: baseText.displayMedium?.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          height: 1.2,
          letterSpacing: -0.6,
        ),
        displaySmall: baseText.displaySmall?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          height: 1.22,
          letterSpacing: -0.4,
        ),
        headlineMedium: baseText.headlineMedium?.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          height: 1.25,
          letterSpacing: -0.2,
        ),
        headlineSmall: baseText.headlineSmall?.copyWith(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          height: 1.28,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          height: 1.32,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          height: 1.36,
        ),
        titleSmall: baseText.titleSmall?.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          height: 1.36,
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.45,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.45,
        ),
        bodySmall: baseText.bodySmall?.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.42,
        ),
        labelLarge: baseText.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        labelMedium: baseText.labelMedium?.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        labelSmall: baseText.labelSmall?.copyWith(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          height: 1.32,
        ),
      )
      .apply(bodyColor: palette.ink, displayColor: palette.ink);

  final rounded16 =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  final rounded18 =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));

  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: base.primaryTextTheme.apply(
      bodyColor: palette.heroText,
      displayColor: palette.heroText,
    ),
    splashFactory: InkRipple.splashFactory,
    visualDensity: VisualDensity.standard,
    dividerTheme: DividerThemeData(
      color: palette.divider,
      thickness: 1,
      space: 1,
    ),
    iconTheme: IconThemeData(color: palette.ink, size: 22),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: palette.primary,
      selectionColor: palette.primary.withValues(alpha: 0.24),
      selectionHandleColor: palette.primary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: textTheme.bodyMedium?.copyWith(color: palette.inkMuted),
      labelStyle: textTheme.bodyMedium?.copyWith(color: palette.inkMuted),
      floatingLabelStyle:
          textTheme.labelMedium?.copyWith(color: palette.primary),
      errorStyle:
          textTheme.labelSmall?.copyWith(color: palette.error, height: 1.4),
      prefixIconColor: palette.inkMuted,
      suffixIconColor: palette.inkMuted,
      suffixStyle: textTheme.labelMedium?.copyWith(color: palette.inkMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: palette.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: palette.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: palette.primary, width: 1.7),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: palette.error, width: 1.4),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: palette.error, width: 1.7),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 56)),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        ),
        elevation: const WidgetStatePropertyAll<double>(0),
        shape: WidgetStatePropertyAll<OutlinedBorder>(rounded18),
        textStyle: WidgetStatePropertyAll<TextStyle?>(
          textTheme.labelLarge?.copyWith(fontSize: 15, height: 1.25),
        ),
        foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return palette.onPrimary.withValues(alpha: 0.6);
          }
          return palette.onPrimary;
        }),
        backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return palette.primary.withValues(alpha: 0.42);
          }
          return palette.primary;
        }),
        overlayColor: WidgetStatePropertyAll<Color?>(
          palette.onPrimary.withValues(alpha: 0.10),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        foregroundColor: WidgetStatePropertyAll<Color?>(palette.ink),
        side: WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: palette.divider)),
        shape: WidgetStatePropertyAll<OutlinedBorder>(rounded16),
        textStyle: WidgetStatePropertyAll<TextStyle?>(textTheme.labelLarge),
        overlayColor: WidgetStatePropertyAll<Color?>(
          palette.primary.withValues(alpha: 0.08),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        foregroundColor: WidgetStatePropertyAll<Color?>(palette.primary),
        shape: WidgetStatePropertyAll<OutlinedBorder>(rounded16),
        textStyle: WidgetStatePropertyAll<TextStyle?>(textTheme.labelLarge),
        overlayColor: WidgetStatePropertyAll<Color?>(
          palette.primary.withValues(alpha: 0.08),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: WidgetStatePropertyAll<OutlinedBorder>(rounded16),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surface,
      modalBackgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: false,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: palette.inkMuted),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle: textTheme.labelLarge?.copyWith(
        color: colorScheme.onInverseSurface,
        height: 1.4,
      ),
      actionTextColor: colorScheme.inversePrimary,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: palette.primary,
      headerForegroundColor: palette.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      todayBorder: BorderSide(color: palette.primary, width: 1.4),
      dividerColor: palette.divider,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: palette.primary,
      linearTrackColor: palette.surfaceAlt,
      linearMinHeight: 8,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      textStyle:
          textTheme.labelSmall?.copyWith(color: colorScheme.onInverseSurface),
      waitDuration: const Duration(milliseconds: 450),
    ),
    extensions: <ThemeExtension<dynamic>>[palette],
  );
}
