import 'package:flutter/material.dart';

class AppTheme {
  static const Color gold = Color(0xFFD9A441);
  static const Color goldBright = Color(0xFFF0C36A);

  static const List<Color> shelfColors = [
    Color(0xFF8E6A22),
    Color(0xFF1F6F6B),
    Color(0xFF6B3FA0),
    Color(0xFF9C3D3D),
    Color(0xFF2E5E8C),
    Color(0xFF4F6B2A),
  ];

  static ThemeData get dark {
    final base = ColorScheme.fromSeed(
      seedColor: gold,
      brightness: Brightness.dark,
    );
    final scheme = base.copyWith(
      primary: goldBright,
      onPrimary: const Color(0xFF1F1500),
      primaryContainer: const Color(0xFF4A3610),
      onPrimaryContainer: const Color(0xFFFBE3B0),
      secondary: const Color(0xFF6FC7C0),
      onSecondary: const Color(0xFF003733),
      secondaryContainer: const Color(0xFF17423F),
      onSecondaryContainer: const Color(0xFFB6EDE8),
      surface: const Color(0xFF000000),
      onSurface: const Color(0xFFF2ECE2),
      onSurfaceVariant: const Color(0xFFB7AFA1),
      surfaceContainerLowest: const Color(0xFF050505),
      surfaceContainerLow: const Color(0xFF101010),
      surfaceContainer: const Color(0xFF161514),
      surfaceContainerHigh: const Color(0xFF1E1C19),
      surfaceContainerHighest: const Color(0xFF282521),
      outline: const Color(0xFF8B8377),
      outlineVariant: const Color(0xFF38342D),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
    );
    return _build(scheme, scrolledUnder: const Color(0xFF0D0D0D));
  }

  static ThemeData get light {
    final base = ColorScheme.fromSeed(
      seedColor: const Color(0xFF9A6B14),
      brightness: Brightness.light,
    );
    final scheme = base.copyWith(
      primary: const Color(0xFF7A5300),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFFFE2A8),
      onPrimaryContainer: const Color(0xFF271900),
      secondary: const Color(0xFF1D6A65),
      onSecondary: const Color(0xFFFFFFFF),
      surface: const Color(0xFFFCF8F0),
      onSurface: const Color(0xFF1E1B16),
      onSurfaceVariant: const Color(0xFF5F594E),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF8F2E7),
      surfaceContainer: const Color(0xFFF2ECDF),
      surfaceContainerHigh: const Color(0xFFECE5D7),
      surfaceContainerHighest: const Color(0xFFE6DED0),
      outline: const Color(0xFF7E776A),
      outlineVariant: const Color(0xFFD5CCBC),
    );
    return _build(scheme, scrolledUnder: const Color(0xFFF5EFE3));
  }

  static ThemeData _build(ColorScheme scheme, {required Color scrolledUnder}) {
    final textTheme = Typography.material2021().black.apply(
          displayColor: scheme.onSurface,
          bodyColor: scheme.onSurface,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme.apply(
        displayColor: scheme.onSurface,
        bodyColor: scheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scrolledUnder,
        titleTextStyle: TextStyle(
          fontFamily: textTheme.titleLarge?.fontFamily,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 25,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
        height: 72,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: scheme.onPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        constraints: const BoxConstraints(maxWidth: 640),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.all(16),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        thickness: 1,
        space: 32,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.16),
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
    );
  }
}

class ReaderStyle {
  final Color background;
  final Color text;
  final Color muted;
  final Color accent;
  final String label;

  const ReaderStyle({
    required this.background,
    required this.text,
    required this.muted,
    required this.accent,
    required this.label,
  });
}

const List<ReaderStyle> kReaderStyles = [
  ReaderStyle(
    background: Color(0xFF000000),
    text: Color(0xFFEDE6D8),
    muted: Color(0xFF9A9284),
    accent: Color(0xFFD9A441),
    label: 'أسود',
  ),
  ReaderStyle(
    background: Color(0xFFF5ECD9),
    text: Color(0xFF2A2217),
    muted: Color(0xFF6E6250),
    accent: Color(0xFF8A5A0A),
    label: 'ورقي',
  ),
  ReaderStyle(
    background: Color(0xFF14171A),
    text: Color(0xFFDEE3E6),
    muted: Color(0xFF9AA5AC),
    accent: Color(0xFF8AB4D8),
    label: 'رمادي',
  ),
];
