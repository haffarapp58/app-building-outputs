import 'package:flutter/material.dart';

abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.inkMuted,
    required this.line,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.lime,
    required this.onLime,
    required this.success,
    required this.warning,
    required this.error,
    required this.onError,
    required this.codeSurface,
    required this.codeSurfaceAlt,
    required this.codeInk,
    required this.codeMuted,
    required this.codeLine,
    required this.codeKeyword,
    required this.codeString,
    required this.codeNumber,
    required this.codeComment,
    required this.codeType,
    required this.toneWarm,
    required this.toneLeaf,
    required this.toneSand,
    required this.toneSky,
    required this.shadow,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color ink;
  final Color inkMuted;
  final Color line;
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color lime;
  final Color onLime;
  final Color success;
  final Color warning;
  final Color error;
  final Color onError;
  final Color codeSurface;
  final Color codeSurfaceAlt;
  final Color codeInk;
  final Color codeMuted;
  final Color codeLine;
  final Color codeKeyword;
  final Color codeString;
  final Color codeNumber;
  final Color codeComment;
  final Color codeType;
  final Color toneWarm;
  final Color toneLeaf;
  final Color toneSand;
  final Color toneSky;
  final Color shadow;

  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>()!;
  }

  Color tone(int index) {
    return switch (index % 4) {
      0 => toneWarm,
      1 => toneLeaf,
      2 => toneSand,
      _ => toneSky,
    };
  }

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? ink,
    Color? inkMuted,
    Color? line,
    Color? primary,
    Color? onPrimary,
    Color? primarySoft,
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? lime,
    Color? onLime,
    Color? success,
    Color? warning,
    Color? error,
    Color? onError,
    Color? codeSurface,
    Color? codeSurfaceAlt,
    Color? codeInk,
    Color? codeMuted,
    Color? codeLine,
    Color? codeKeyword,
    Color? codeString,
    Color? codeNumber,
    Color? codeComment,
    Color? codeType,
    Color? toneWarm,
    Color? toneLeaf,
    Color? toneSand,
    Color? toneSky,
    Color? shadow,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      line: line ?? this.line,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySoft: primarySoft ?? this.primarySoft,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      lime: lime ?? this.lime,
      onLime: onLime ?? this.onLime,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      codeSurface: codeSurface ?? this.codeSurface,
      codeSurfaceAlt: codeSurfaceAlt ?? this.codeSurfaceAlt,
      codeInk: codeInk ?? this.codeInk,
      codeMuted: codeMuted ?? this.codeMuted,
      codeLine: codeLine ?? this.codeLine,
      codeKeyword: codeKeyword ?? this.codeKeyword,
      codeString: codeString ?? this.codeString,
      codeNumber: codeNumber ?? this.codeNumber,
      codeComment: codeComment ?? this.codeComment,
      codeType: codeType ?? this.codeType,
      toneWarm: toneWarm ?? this.toneWarm,
      toneLeaf: toneLeaf ?? this.toneLeaf,
      toneSand: toneSand ?? this.toneSand,
      toneSky: toneSky ?? this.toneSky,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(covariant ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      line: Color.lerp(line, other.line, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      lime: Color.lerp(lime, other.lime, t)!,
      onLime: Color.lerp(onLime, other.onLime, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      codeSurface: Color.lerp(codeSurface, other.codeSurface, t)!,
      codeSurfaceAlt: Color.lerp(codeSurfaceAlt, other.codeSurfaceAlt, t)!,
      codeInk: Color.lerp(codeInk, other.codeInk, t)!,
      codeMuted: Color.lerp(codeMuted, other.codeMuted, t)!,
      codeLine: Color.lerp(codeLine, other.codeLine, t)!,
      codeKeyword: Color.lerp(codeKeyword, other.codeKeyword, t)!,
      codeString: Color.lerp(codeString, other.codeString, t)!,
      codeNumber: Color.lerp(codeNumber, other.codeNumber, t)!,
      codeComment: Color.lerp(codeComment, other.codeComment, t)!,
      codeType: Color.lerp(codeType, other.codeType, t)!,
      toneWarm: Color.lerp(toneWarm, other.toneWarm, t)!,
      toneLeaf: Color.lerp(toneLeaf, other.toneLeaf, t)!,
      toneSand: Color.lerp(toneSand, other.toneSand, t)!,
      toneSky: Color.lerp(toneSky, other.toneSky, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

abstract final class AppTheme {
  static const _lightPalette = AppPalette(
    background: Color(0xFFF4EFE5),
    surface: Color(0xFFFFFCF6),
    surfaceMuted: Color(0xFFEFE8DA),
    ink: Color(0xFF17201C),
    inkMuted: Color(0xFF58635D),
    line: Color(0xFFE2D9C8),
    primary: Color(0xFF1D4B3C),
    onPrimary: Color(0xFFFFFCF6),
    primarySoft: Color(0xFFDCEBE3),
    accent: Color(0xFFB9431F),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFFBE7DE),
    lime: Color(0xFFD7F27B),
    onLime: Color(0xFF17201C),
    success: Color(0xFF2C7A58),
    warning: Color(0xFF9A5B0E),
    error: Color(0xFFB63B32),
    onError: Color(0xFFFFFFFF),
    codeSurface: Color(0xFF1C4A3C),
    codeSurfaceAlt: Color(0xFF112E26),
    codeInk: Color(0xFFF7F1E4),
    codeMuted: Color(0xFFA9BFB5),
    codeLine: Color(0x29FFFFFF),
    codeKeyword: Color(0xFFF6A97A),
    codeString: Color(0xFFD7F27C),
    codeNumber: Color(0xFF9CC7FF),
    codeComment: Color(0xFF8FA79B),
    codeType: Color(0xFFFFD28A),
    toneWarm: Color(0xFFFBE7DE),
    toneLeaf: Color(0xFFDCEBE3),
    toneSand: Color(0xFFF3E6C8),
    toneSky: Color(0xFFDDE8F1),
    shadow: Color(0xFF17201C),
  );

  static const _darkPalette = AppPalette(
    background: Color(0xFF0E1412),
    surface: Color(0xFF171F1C),
    surfaceMuted: Color(0xFF202B27),
    ink: Color(0xFFF4F0E6),
    inkMuted: Color(0xFFA9B5AE),
    line: Color(0xFF2C3833),
    primary: Color(0xFF8FD6BC),
    onPrimary: Color(0xFF07251B),
    primarySoft: Color(0xFF213C33),
    accent: Color(0xFFFF9270),
    onAccent: Color(0xFF2A1008),
    accentSoft: Color(0xFF46271E),
    lime: Color(0xFFD7F27B),
    onLime: Color(0xFF17201C),
    success: Color(0xFF79D2A8),
    warning: Color(0xFFF3B45F),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF2B0604),
    codeSurface: Color(0xFF17352C),
    codeSurfaceAlt: Color(0xFF0F2620),
    codeInk: Color(0xFFF7F1E4),
    codeMuted: Color(0xFFA9BFB5),
    codeLine: Color(0x26FFFFFF),
    codeKeyword: Color(0xFFF6A97A),
    codeString: Color(0xFFD7F27C),
    codeNumber: Color(0xFF9CC7FF),
    codeComment: Color(0xFF8FA79B),
    codeType: Color(0xFFFFD28A),
    toneWarm: Color(0xFF482B23),
    toneLeaf: Color(0xFF223C34),
    toneSand: Color(0xFF423A26),
    toneSky: Color(0xFF223542),
    shadow: Color(0xFF000000),
  );

  static final ThemeData lightTheme = _build(Brightness.light, _lightPalette);
  static final ThemeData darkTheme = _build(Brightness.dark, _darkPalette);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: brightness,
    ).copyWith(
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primarySoft,
      onPrimaryContainer: p.ink,
      secondary: p.accent,
      onSecondary: p.onAccent,
      secondaryContainer: p.accentSoft,
      onSecondaryContainer: p.ink,
      surface: p.surface,
      onSurface: p.ink,
      onSurfaceVariant: p.inkMuted,
      error: p.error,
      onError: p.onError,
      outline: p.line,
      outlineVariant: p.line,
      shadow: p.shadow,
      surfaceContainerLowest: p.background,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceMuted,
      surfaceContainerHighest: p.surfaceMuted,
    );

    final baseText = ThemeData(
      brightness: brightness,
      useMaterial3: true,
    ).textTheme;

    final textTheme = baseText
        .copyWith(
          displayLarge: baseText.displayLarge?.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
          displayMedium: baseText.displayMedium?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.3,
          ),
          headlineLarge: baseText.headlineLarge?.copyWith(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            height: 1.3,
          ),
          headlineMedium: baseText.headlineMedium?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            height: 1.35,
          ),
          headlineSmall: baseText.headlineSmall?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
          titleLarge: baseText.titleLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
          titleMedium: baseText.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
          titleSmall: baseText.titleSmall?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
          bodyLarge: baseText.bodyLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.45,
          ),
          bodyMedium: baseText.bodyMedium?.copyWith(
            fontSize: 14.5,
            fontWeight: FontWeight.w400,
            height: 1.45,
          ),
          bodySmall: baseText.bodySmall?.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
          labelLarge: baseText.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
          labelMedium: baseText.labelMedium?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
          labelSmall: baseText.labelSmall?.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        )
        .apply(bodyColor: p.ink, displayColor: p.ink);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      extensions: [p],
      splashFactory: InkRipple.splashFactory,
      splashColor: p.ink.withValues(alpha: 0.06),
      highlightColor: p.ink.withValues(alpha: 0.04),
      hoverColor: p.ink.withValues(alpha: 0.04),
      iconTheme: IconThemeData(color: p.ink, size: 22),
      dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accent.withValues(alpha: 0.22),
        selectionHandleColor: p.accent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        modalBackgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: p.inkMuted,
          height: 1.6,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1E2A25),
        actionTextColor: p.lime,
        contentTextStyle: const TextStyle(
          color: Color(0xFFF4F0E6),
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: p.surfaceMuted,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: p.inkMuted.withValues(alpha: 0.82),
        ),
        helperStyle: textTheme.labelSmall?.copyWith(
          color: p.inkMuted,
          fontWeight: FontWeight.w500,
        ),
        errorStyle: textTheme.bodySmall?.copyWith(
          color: p.error,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: p.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: p.error, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: p.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          disabledBackgroundColor: p.surfaceMuted,
          disabledForegroundColor: p.inkMuted,
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: p.line),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.ink,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: TextStyle(
          color: p.background,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        waitDuration: const Duration(milliseconds: 500),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.line),
        ),
      ),
    );
  }
}
