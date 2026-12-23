import 'package:flutter/material.dart';

const Color kGold = Color(0xFFE9B65C);
const Color kTeal = Color(0xFF4FD1BD);
const Color kCoral = Color(0xFFFF9A7A);

class CoverPalette {
  const CoverPalette(this.a, this.b, this.accent, [this.ink = const Color(0xFFFFF8EA)]);
  final Color a;
  final Color b;
  final Color accent;
  final Color ink;
}

const List<CoverPalette> kCoverPalettes = [
  CoverPalette(Color(0xFF0B3D2E), Color(0xFF16745C), Color(0xFFF2CF7A)),
  CoverPalette(Color(0xFF2A1157), Color(0xFF6330A0), Color(0xFFF6CC6B)),
  CoverPalette(Color(0xFF54101F), Color(0xFFA82039), Color(0xFFF8D9A8)),
  CoverPalette(Color(0xFF081C3E), Color(0xFF1B4F91), Color(0xFFF3BE57)),
  CoverPalette(Color(0xFF51200E), Color(0xFFCC5A2E), Color(0xFFFFE2A8)),
  CoverPalette(Color(0xFF062F35), Color(0xFF0F767D), Color(0xFFF6D65F)),
  CoverPalette(Color(0xFF430C33), Color(0xFF9B2A71), Color(0xFFF8C7A4)),
  CoverPalette(Color(0xFF243013), Color(0xFF58772B), Color(0xFFF4E4B5)),
  CoverPalette(Color(0xFF141A48), Color(0xFF444BAE), Color(0xFFF7C17B)),
  CoverPalette(Color(0xFF52182B), Color(0xFFBC4167), Color(0xFFFFE4D2)),
  CoverPalette(Color(0xFF0A2238), Color(0xFF1E688A), Color(0xFFDCA94B)),
  CoverPalette(Color(0xFF321B10), Color(0xFF7B4328), Color(0xFFF2CF8F)),
  CoverPalette(Color(0xFF073A45), Color(0xFF11939E), Color(0xFFFAD871)),
  CoverPalette(Color(0xFF30174A), Color(0xFF7641BE), Color(0xFFFFD36B)),
  CoverPalette(Color(0xFF0F2E1B), Color(0xFF367847), Color(0xFFF6D474)),
  CoverPalette(Color(0xFF3D0A15), Color(0xFFAD213B), Color(0xFFF9D8A0)),
];

class ReaderPalette {
  const ReaderPalette({
    required this.id,
    required this.name,
    required this.background,
    required this.surface,
    required this.text,
    required this.muted,
    required this.accent,
    required this.divider,
  });

  final String id;
  final String name;
  final Color background;
  final Color surface;
  final Color text;
  final Color muted;
  final Color accent;
  final Color divider;
}

const List<ReaderPalette> kReaderPalettes = [
  ReaderPalette(
    id: 'black',
    name: 'أسود',
    background: Color(0xFF050506),
    surface: Color(0xFF121317),
    text: Color(0xFFF3EEE4),
    muted: Color(0xFFA9A397),
    accent: Color(0xFFE9B65C),
    divider: Color(0xFF2A2B31),
  ),
  ReaderPalette(
    id: 'charcoal',
    name: 'رمادي',
    background: Color(0xFF15181D),
    surface: Color(0xFF21262E),
    text: Color(0xFFEEF1F4),
    muted: Color(0xFFA9B3BF),
    accent: Color(0xFF8AD8CE),
    divider: Color(0xFF343B46),
  ),
  ReaderPalette(
    id: 'sepia',
    name: 'سيبيا',
    background: Color(0xFFF3E7CF),
    surface: Color(0xFFE9D9BA),
    text: Color(0xFF2B2117),
    muted: Color(0xFF6D5A44),
    accent: Color(0xFF8A5A22),
    divider: Color(0xFFD1BE9C),
  ),
  ReaderPalette(
    id: 'paper',
    name: 'ورقي',
    background: Color(0xFFFAF8F3),
    surface: Color(0xFFF0ECE3),
    text: Color(0xFF1E1B17),
    muted: Color(0xFF6B655C),
    accent: Color(0xFF7A4E12),
    divider: Color(0xFFDCD4C7),
  ),
];

class AppTheme {
  static ThemeData dark() {
    final base = ColorScheme.fromSeed(
      seedColor: kGold,
      brightness: Brightness.dark,
    );
    final scheme = base.copyWith(
      primary: kGold,
      onPrimary: const Color(0xFF211604),
      primaryContainer: const Color(0xFF4A3512),
      onPrimaryContainer: const Color(0xFFFFE3AE),
      secondary: kTeal,
      onSecondary: const Color(0xFF04201C),
      secondaryContainer: const Color(0xFF123C37),
      onSecondaryContainer: const Color(0xFFB5F2E8),
      tertiary: kCoral,
      onTertiary: const Color(0xFF311208),
      tertiaryContainer: const Color(0xFF542517),
      onTertiaryContainer: const Color(0xFFFFDBCF),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
      surface: const Color(0xFF050506),
      onSurface: const Color(0xFFF5F0E6),
      onSurfaceVariant: const Color(0xFFB8B2A6),
      surfaceContainerLowest: const Color(0xFF030304),
      surfaceContainerLow: const Color(0xFF0B0C0F),
      surfaceContainer: const Color(0xFF111216),
      surfaceContainerHigh: const Color(0xFF181A1F),
      surfaceContainerHighest: const Color(0xFF22242B),
      outline: const Color(0xFF8A857B),
      outlineVariant: const Color(0xFF34363D),
      inverseSurface: const Color(0xFFF2EEE5),
      onInverseSurface: const Color(0xFF1B1A17),
      inversePrimary: const Color(0xFF7A5218),
      scrim: Colors.black,
    );
    return _build(scheme, Brightness.dark);
  }

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: const Color(0xFF8A5A18),
      brightness: Brightness.light,
    );
    final scheme = base.copyWith(
      primary: const Color(0xFF7A4A14),
      onPrimary: const Color(0xFFFFF8EE),
      primaryContainer: const Color(0xFFF3DDB7),
      onPrimaryContainer: const Color(0xFF2B1A02),
      secondary: const Color(0xFF14665D),
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: const Color(0xFFB9EFE6),
      onSecondaryContainer: const Color(0xFF06332E),
      tertiary: const Color(0xFF99452A),
      onTertiary: const Color(0xFFFFFFFF),
      tertiaryContainer: const Color(0xFFFFDBCF),
      onTertiaryContainer: const Color(0xFF3A0F04),
      error: const Color(0xFFB3261E),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),
      surface: const Color(0xFFF8F2E8),
      onSurface: const Color(0xFF1D1914),
      onSurfaceVariant: const Color(0xFF5B5246),
      surfaceContainerLowest: const Color(0xFFFFFDF9),
      surfaceContainerLow: const Color(0xFFFFF9F0),
      surfaceContainer: const Color(0xFFF3EBDD),
      surfaceContainerHigh: const Color(0xFFECE2D2),
      surfaceContainerHighest: const Color(0xFFE4D8C6),
      outline: const Color(0xFF83786A),
      outlineVariant: const Color(0xFFD5C8B7),
      inverseSurface: const Color(0xFF322F2A),
      onInverseSurface: const Color(0xFFF6F0E7),
      inversePrimary: const Color(0xFFE9B65C),
      scrim: Colors.black,
    );
    return _build(scheme, Brightness.light);
  }

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final typography = Typography.material2021(platform: TargetPlatform.android);
    final baseText = isDark ? typography.white : typography.black;
    final textTheme = baseText.copyWith(
      displaySmall: baseText.displaySmall?.copyWith(fontWeight: FontWeight.w800, fontSize: 34, letterSpacing: -0.6, height: 1.25),
      headlineLarge: baseText.headlineLarge?.copyWith(fontWeight: FontWeight.w800, fontSize: 30, height: 1.25),
      headlineMedium: baseText.headlineMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 26, height: 1.3),
      headlineSmall: baseText.headlineSmall?.copyWith(fontWeight: FontWeight.w800, fontSize: 22, height: 1.35),
      titleLarge: baseText.titleLarge?.copyWith(fontWeight: FontWeight.w800, fontSize: 20, height: 1.4),
      titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 16, height: 1.45),
      titleSmall: baseText.titleSmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 14, height: 1.45),
      bodyLarge: baseText.bodyLarge?.copyWith(fontSize: 16, height: 1.65),
      bodyMedium: baseText.bodyMedium?.copyWith(fontSize: 14.5, height: 1.6),
      bodySmall: baseText.bodySmall?.copyWith(fontSize: 12.5, height: 1.5),
      labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 14),
      labelMedium: baseText.labelMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 12.5),
      labelSmall: baseText.labelSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 11.5),
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface, fontSize: 22),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      )),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 50),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
      )),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      )),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      )),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        hintStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: scheme.primary, width: 1.6)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: scheme.error)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: scheme.error, width: 1.6)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: isDark ? 0.18 : 0.16),
        elevation: 0,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(size: 25, color: selected ? scheme.primary : scheme.onSurfaceVariant);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            height: 1.2,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
        unselectedLabelStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primary.withValues(alpha: isDark ? 0.2 : 0.16),
        disabledColor: scheme.surfaceContainer,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w800),
        checkmarkColor: scheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        modalBackgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF252830) : const Color(0xFF2F2A24),
        contentTextStyle: const TextStyle(color: Color(0xFFF8F3EA), fontSize: 14, fontWeight: FontWeight.w600, height: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: 0.6), thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
        linearMinHeight: 6,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 5,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.14),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      ),
    );
  }
}

const List<IconData> kShelfIcons = [
  Icons.bookmark_rounded,
  Icons.star_rounded,
  Icons.nights_stay_rounded,
  Icons.local_library_rounded,
  Icons.auto_stories_rounded,
  Icons.favorite_rounded,
  Icons.explore_rounded,
  Icons.coffee_rounded,
];
