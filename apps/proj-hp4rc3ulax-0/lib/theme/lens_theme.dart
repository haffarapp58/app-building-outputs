import 'package:flutter/material.dart';

class LensTokens {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;

  static const double r8 = 8;
  static const double r12 = 12;
  static const double r20 = 20;
  static const double r28 = 28;

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 380);

  static const LinearGradient brandGradient = LinearGradient(
    colors: <Color>[Color(0xFFB8321B), Color(0xFFF08A4B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient limeCoralGradient = LinearGradient(
    colors: <Color>[Color(0xFFB8321B), Color(0xFFF4A261), Color(0xFFD7F171)],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
}

@immutable
class LensColors extends ThemeExtension<LensColors> {
  const LensColors({
    required this.liked,
    required this.saved,
    required this.lime,
    required this.success,
    required this.navSurface,
    required this.onImage,
    required this.imageScrim,
    required this.hairline,
  });

  final Color liked;
  final Color saved;
  final Color lime;
  final Color success;
  final Color navSurface;
  final Color onImage;
  final Color imageScrim;
  final Color hairline;

  static const LensColors light = LensColors(
    liked: Color(0xFFC23A22),
    saved: Color(0xFF8A5A00),
    lime: Color(0xFF5D6E16),
    success: Color(0xFF2F6B4F),
    navSurface: Color(0xFFFFFDF7),
    onImage: Color(0xFFFFFBF4),
    imageScrim: Color(0xFF0B0B0D),
    hairline: Color(0xFFD8D0C2),
  );

  static const LensColors dark = LensColors(
    liked: Color(0xFFFF8A70),
    saved: Color(0xFFF4C46A),
    lime: Color(0xFFD7F171),
    success: Color(0xFF8AD9B0),
    navSurface: Color(0xFF1B1F24),
    onImage: Color(0xFFFFFBF4),
    imageScrim: Color(0xFF050607),
    hairline: Color(0xFF3C4148),
  );

  @override
  LensColors copyWith({
    Color? liked,
    Color? saved,
    Color? lime,
    Color? success,
    Color? navSurface,
    Color? onImage,
    Color? imageScrim,
    Color? hairline,
  }) {
    return LensColors(
      liked: liked ?? this.liked,
      saved: saved ?? this.saved,
      lime: lime ?? this.lime,
      success: success ?? this.success,
      navSurface: navSurface ?? this.navSurface,
      onImage: onImage ?? this.onImage,
      imageScrim: imageScrim ?? this.imageScrim,
      hairline: hairline ?? this.hairline,
    );
  }

  @override
  LensColors lerp(covariant LensColors? other, double t) {
    if (other == null) {
      return this;
    }
    return LensColors(
      liked: Color.lerp(liked, other.liked, t)!,
      saved: Color.lerp(saved, other.saved, t)!,
      lime: Color.lerp(lime, other.lime, t)!,
      success: Color.lerp(success, other.success, t)!,
      navSurface: Color.lerp(navSurface, other.navSurface, t)!,
      onImage: Color.lerp(onImage, other.onImage, t)!,
      imageScrim: Color.lerp(imageScrim, other.imageScrim, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
    );
  }
}

class LensTheme {
  static ThemeData light() {
    return _build(Brightness.light, LensColors.light);
  }

  static ThemeData dark() {
    return _build(Brightness.dark, LensColors.dark);
  }

  static ThemeData _build(Brightness brightness, LensColors lensColors) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme scheme = isDark ? _darkScheme : _lightScheme;
    final Color pageColor =
        isDark ? const Color(0xFF0D0F12) : const Color(0xFFF5F0E7);
    final TextTheme textTheme = _textTheme(scheme);
    final RoundedRectangleBorder rounded20 = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LensTokens.r20));
    final RoundedRectangleBorder rounded16 =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: pageColor,
      canvasColor: pageColor,
      textTheme: textTheme,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      extensions: <ThemeExtension<dynamic>>[lensColors],
      iconTheme: IconThemeData(color: scheme.onSurface),
      dividerTheme: DividerThemeData(
        color: lensColors.hairline.withValues(alpha: 0.7),
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 54)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(
                horizontal: LensTokens.s24, vertical: LensTokens.s12),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(rounded20),
          elevation: const WidgetStatePropertyAll<double>(0),
          backgroundColor: WidgetStateProperty.resolveWith<Color?>(
            (Set<WidgetState> states) {
              if (states.contains(WidgetState.disabled)) {
                return scheme.onSurface.withValues(alpha: 0.18);
              }
              return scheme.primary;
            },
          ),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>(
            (Set<WidgetState> states) {
              if (states.contains(WidgetState.disabled)) {
                return scheme.onSurface.withValues(alpha: 0.55);
              }
              return scheme.onPrimary;
            },
          ),
          textStyle: const WidgetStatePropertyAll<TextStyle>(
            TextStyle(fontSize: 15, fontWeight: FontWeight.w800, height: 1.2),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 50)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(
                horizontal: LensTokens.s20, vertical: LensTokens.s12),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(rounded16),
          side: WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: scheme.outlineVariant, width: 1.2),
          ),
          foregroundColor: WidgetStatePropertyAll<Color>(scheme.onSurface),
          textStyle: const WidgetStatePropertyAll<TextStyle>(
            TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.2),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
          shape: WidgetStatePropertyAll<OutlinedBorder>(rounded16),
          textStyle: const WidgetStatePropertyAll<TextStyle>(
            TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.2),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        hintStyle:
            textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle:
            textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        errorStyle: textTheme.labelSmall?.copyWith(color: scheme.error),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide:
              BorderSide(color: lensColors.hairline.withValues(alpha: 0.55)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(LensTokens.r28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? const Color(0xFFF6F0E4) : const Color(0xFF1C1915),
        contentTextStyle: TextStyle(
          color: isDark ? const Color(0xFF1C1915) : const Color(0xFFFFF8F2),
          fontWeight: FontWeight.w700,
          fontSize: 14,
          height: 1.3,
        ),
        shape: rounded16,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
        elevation: 2,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    final TextTheme base = TextTheme(
      displayLarge: const TextStyle(
        fontSize: 38,
        fontWeight: FontWeight.w800,
        height: 1.12,
      ),
      displayMedium: const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        height: 1.14,
      ),
      displaySmall: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.16,
      ),
      headlineLarge: const TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.2,
      ),
      headlineMedium: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.22,
      ),
      headlineSmall: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.25,
      ),
      titleLarge: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      titleMedium: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      titleSmall: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      bodyLarge: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      bodyMedium: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      bodySmall: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
      ),
      labelLarge: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      labelMedium: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      labelSmall: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
    );
    return base.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
  }

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFB8321B),
    onPrimary: Color(0xFFFFF8F2),
    primaryContainer: Color(0xFFF8D9D0),
    onPrimaryContainer: Color(0xFF3B0A02),
    secondary: Color(0xFF335C4A),
    onSecondary: Color(0xFFF5FFF9),
    secondaryContainer: Color(0xFFD5E8DB),
    onSecondaryContainer: Color(0xFF10251C),
    tertiary: Color(0xFF8A5A00),
    onTertiary: Color(0xFFFFF8EE),
    tertiaryContainer: Color(0xFFFFE2B0),
    onTertiaryContainer: Color(0xFF2D1A00),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFFFFDF7),
    onSurface: Color(0xFF1C1915),
    surfaceContainerHighest: Color(0xFFEDE6DA),
    surfaceContainerHigh: Color(0xFFF3EDE2),
    surfaceContainer: Color(0xFFF7F2E9),
    surfaceContainerLow: Color(0xFFFAF6EE),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    onSurfaceVariant: Color(0xFF5E574B),
    outline: Color(0xFF8C8374),
    outlineVariant: Color(0xFFD8D0C2),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF31302C),
    onInverseSurface: Color(0xFFF5F0E7),
    inversePrimary: Color(0xFFFFB4A1),
    surfaceTint: Color(0xFFB8321B),
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFF8A70),
    onPrimary: Color(0xFF2C0A02),
    primaryContainer: Color(0xFF5C1A0C),
    onPrimaryContainer: Color(0xFFFFDAD0),
    secondary: Color(0xFFB7D5C5),
    onSecondary: Color(0xFF092117),
    secondaryContainer: Color(0xFF234A3A),
    onSecondaryContainer: Color(0xFFD3F1E1),
    tertiary: Color(0xFFF4C46A),
    onTertiary: Color(0xFF2A1A00),
    tertiaryContainer: Color(0xFF5B4200),
    onTertiaryContainer: Color(0xFFFFE2B0),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF171A1F),
    onSurface: Color(0xFFF6F0E4),
    surfaceContainerHighest: Color(0xFF2B3037),
    surfaceContainerHigh: Color(0xFF252A31),
    surfaceContainer: Color(0xFF20242A),
    surfaceContainerLow: Color(0xFF1B1F24),
    surfaceContainerLowest: Color(0xFF111418),
    onSurfaceVariant: Color(0xFFB9B1A2),
    outline: Color(0xFF8C8679),
    outlineVariant: Color(0xFF3C4148),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFF6F0E4),
    onInverseSurface: Color(0xFF2B3037),
    inversePrimary: Color(0xFFB8321B),
    surfaceTint: Color(0xFFFF8A70),
  );
}

extension LensThemeContext on BuildContext {
  LensColors get lensColors =>
      Theme.of(this).extension<LensColors>() ?? LensColors.light;

  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get texts => Theme.of(this).textTheme;
}
