import 'package:flutter/material.dart';

class SodaPalette {
  static const Color navy950 = Color(0xFF050F1F);
  static const Color navy900 = Color(0xFF07172E);
  static const Color navy800 = Color(0xFF0A2142);
  static const Color navy700 = Color(0xFF0D2C57);
  static const Color navy600 = Color(0xFF16457C);
  static const Color navy500 = Color(0xFF245C9C);
  static const Color gold = Color(0xFFD4A53A);
  static const Color goldLight = Color(0xFFF2C866);
  static const Color goldPale = Color(0xFFF8E7B9);
  static const Color goldDeep = Color(0xFF8A6212);
  static const Color cream = Color(0xFFF7F1E3);
  static const Color creamLine = Color(0xFFD9CDB5);
  static const Color receiptInk = Color(0xFF0B2447);
  static const Color receiptMuted = Color(0xFF5A6478);
}

extension SodaColorsX on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get texts => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get successColor => isDark ? const Color(0xFF7ADFA8) : const Color(0xFF157A4A);
  Color get successContainer => isDark ? const Color(0xFF12382A) : const Color(0xFFD7F3E3);
  Color get onSuccessContainer => isDark ? const Color(0xFFC2F5D8) : const Color(0xFF07351F);

  Color get warningColor => isDark ? const Color(0xFFFFD18A) : const Color(0xFF8A5A00);
  Color get warningContainer => isDark ? const Color(0xFF41321C) : const Color(0xFFFFEFCB);
  Color get onWarningContainer => isDark ? const Color(0xFFFFE3B5) : const Color(0xFF2D1F00);

  Color get infoColor => isDark ? const Color(0xFFA9C7FF) : const Color(0xFF205FA8);
  Color get infoContainer => isDark ? const Color(0xFF17334F) : const Color(0xFFDCEBFF);
  Color get onInfoContainer => isDark ? const Color(0xFFD6E5FF) : const Color(0xFF0A2B52);

  Color get goldColor => isDark ? SodaPalette.goldLight : SodaPalette.goldDeep;
  Color get goldContainer => isDark ? const Color(0xFF3A2E12) : SodaPalette.goldPale;
  Color get onGoldContainer => isDark ? const Color(0xFFFFE7B0) : const Color(0xFF2B1F00);
}

class SodaTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme seed = ColorScheme.fromSeed(
      seedColor: isDark ? SodaPalette.goldLight : SodaPalette.navy700,
      brightness: brightness,
    );

    final ColorScheme scheme = isDark
        ? seed.copyWith(
            primary: SodaPalette.goldLight,
            onPrimary: SodaPalette.navy950,
            primaryContainer: const Color(0xFF3B2F12),
            onPrimaryContainer: const Color(0xFFFFE9B8),
            secondary: const Color(0xFFA9C7FF),
            onSecondary: const Color(0xFF0A2547),
            secondaryContainer: const Color(0xFF173A66),
            onSecondaryContainer: const Color(0xFFD6E4FF),
            tertiary: const Color(0xFF7FD8D0),
            onTertiary: const Color(0xFF003733),
            tertiaryContainer: const Color(0xFF13504B),
            onTertiaryContainer: const Color(0xFFB8F2EC),
            error: const Color(0xFFFFB4AB),
            onError: const Color(0xFF690005),
            errorContainer: const Color(0xFF7A1512),
            onErrorContainer: const Color(0xFFFFDAD6),
            surface: const Color(0xFF081424),
            onSurface: const Color(0xFFE9EEF6),
            onSurfaceVariant: const Color(0xFFB8C4D6),
            surfaceContainerLowest: const Color(0xFF050E1A),
            surfaceContainerLow: const Color(0xFF0D1B2E),
            surfaceContainer: const Color(0xFF112238),
            surfaceContainerHigh: const Color(0xFF172A43),
            surfaceContainerHighest: const Color(0xFF1F3652),
            outline: const Color(0xFF8896AA),
            outlineVariant: const Color(0xFF33465E),
            inverseSurface: const Color(0xFFE2E7EF),
            onInverseSurface: const Color(0xFF17202D),
            inversePrimary: SodaPalette.navy700,
            surfaceTint: Colors.transparent,
          )
        : seed.copyWith(
            primary: SodaPalette.navy700,
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFD8E5FA),
            onPrimaryContainer: const Color(0xFF061A34),
            secondary: SodaPalette.goldDeep,
            onSecondary: Colors.white,
            secondaryContainer: SodaPalette.goldPale,
            onSecondaryContainer: const Color(0xFF2A1E00),
            tertiary: const Color(0xFF0F6B64),
            onTertiary: Colors.white,
            tertiaryContainer: const Color(0xFFC9EFEA),
            onTertiaryContainer: const Color(0xFF00201D),
            error: const Color(0xFFB3261E),
            onError: Colors.white,
            errorContainer: const Color(0xFFFFDAD6),
            onErrorContainer: const Color(0xFF410002),
            surface: const Color(0xFFF7F9FC),
            onSurface: const Color(0xFF101B2B),
            onSurfaceVariant: const Color(0xFF485568),
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: const Color(0xFFF1F5FA),
            surfaceContainer: const Color(0xFFEBF1F8),
            surfaceContainerHigh: const Color(0xFFE5ECF5),
            surfaceContainerHighest: const Color(0xFFDEE7F2),
            outline: const Color(0xFF748196),
            outlineVariant: const Color(0xFFC4CEDC),
            inverseSurface: const Color(0xFF27313F),
            onInverseSurface: const Color(0xFFEEF2FA),
            inversePrimary: const Color(0xFFA9C7FF),
            surfaceTint: Colors.transparent,
          );

    final TextTheme base = ThemeData(brightness: brightness, useMaterial3: true).textTheme;
    final TextTheme textTheme = base
        .copyWith(
          displaySmall: base.displaySmall?.copyWith(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
          headlineMedium: base.headlineMedium?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.3,
          ),
          headlineSmall: base.headlineSmall?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            height: 1.3,
          ),
          titleLarge: base.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.35,
          ),
          titleMedium: base.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
          titleSmall: base.titleSmall?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
          bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 1.55),
          bodyMedium: base.bodyMedium?.copyWith(fontSize: 14, height: 1.55),
          bodySmall: base.bodySmall?.copyWith(fontSize: 12, height: 1.5),
          labelLarge: base.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
          labelMedium: base.labelMedium?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
          labelSmall: base.labelSmall?.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final RoundedRectangleBorder buttonShape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    final TextStyle buttonText = TextStyle(
      fontSize: 15.5,
      fontWeight: FontWeight.w800,
      height: 1.3,
      color: scheme.onPrimary,
    );
    final Color fieldFill = isDark
        ? const Color(0xFF12263F)
        : const Color(0xFFF2F6FB);

    OutlineInputBorder fieldBorder(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: fieldFill,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.78),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        errorStyle: textTheme.bodySmall?.copyWith(
          color: scheme.error,
          fontWeight: FontWeight.w600,
        ),
        errorMaxLines: 3,
        border: fieldBorder(scheme.outlineVariant, 1),
        enabledBorder: fieldBorder(scheme.outlineVariant, 1),
        focusedBorder: fieldBorder(scheme.primary, 1.7),
        errorBorder: fieldBorder(scheme.error, 1.2),
        focusedErrorBorder: fieldBorder(scheme.error, 1.8),
        disabledBorder: fieldBorder(scheme.outlineVariant.withValues(alpha: 0.5), 1),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 54),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: buttonShape,
          elevation: 0,
          textStyle: buttonText,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 54),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: buttonShape,
          textStyle: buttonText.copyWith(color: scheme.primary),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outline.withValues(alpha: 0.65), width: 1.1),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: buttonText.copyWith(color: scheme.primary, fontSize: 14.5),
          foregroundColor: scheme.primary,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: scheme.onSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF0B192B) : scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 74,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
            height: 1.2,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? const Color(0xFF0B192B) : scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        useIndicator: true,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer, size: 24),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 24),
        selectedLabelTextStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        dividerColor: scheme.outlineVariant.withValues(alpha: 0.45),
        labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.secondaryContainer,
        disabledColor: scheme.surfaceContainerHigh.withValues(alpha: 0.5),
        checkmarkColor: scheme.onSecondaryContainer,
        showCheckmark: false,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.8)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        modalBackgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFFE8EEF6) : SodaPalette.navy800,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? SodaPalette.navy900 : Colors.white,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        elevation: 2,
        showCloseIcon: false,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.24),
        selectionHandleColor: scheme.primary,
      ),
    );
  }
}
