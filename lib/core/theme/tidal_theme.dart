import 'package:material_ui/material_ui.dart';
import 'tidal_colors.dart';

abstract final class TidalTheme {
  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: TidalColors.cyan,
      onPrimary: TidalColors.pureBlack,
      secondary: TidalColors.gold,
      onSecondary: TidalColors.pureBlack,
      surface: TidalColors.surface,
      onSurface: TidalColors.textPrimary,
      error: TidalColors.danger,
      onError: TidalColors.textPrimary,
      outline: TidalColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: TidalColors.pureBlack,
      canvasColor: TidalColors.pureBlack,
      cardColor: TidalColors.surface,
      dividerColor: TidalColors.border,
      splashColor: TidalColors.cyanSurface,
      highlightColor: Colors.transparent,
      hoverColor: TidalColors.surfaceHover,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: TidalColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return TidalColors.textSecondary.withValues(alpha: 0.55);
          }
          return TidalColors.textTertiary.withValues(alpha: 0.3);
        }),
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(999),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: TidalColors.textPrimary,
        inactiveTrackColor: TidalColors.textTertiary.withValues(alpha: 0.35),
        thumbColor: TidalColors.textPrimary,
        overlayColor: TidalColors.cyan.withValues(alpha: 0.16),
        trackHeight: 3.0,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5.5),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 12.0),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: TidalColors.surfaceElevated,
        contentTextStyle: const TextStyle(
          color: TidalColors.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: TidalColors.border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: TidalColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: TidalColors.border),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: TidalColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: TidalColors.border),
        ),
        textStyle: const TextStyle(
          color: TidalColors.textPrimary,
          fontSize: 13.5,
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          color: TidalColors.textPrimary,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          height: 1.12,
        ),
        headlineMedium: TextStyle(
          color: TidalColors.textPrimary,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          height: 1.18,
        ),
        headlineSmall: TextStyle(
          color: TidalColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: TextStyle(
          color: TidalColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          color: TidalColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
        titleSmall: TextStyle(
          color: TidalColors.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: TidalColors.textPrimary,
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          color: TidalColors.textSecondary,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          height: 1.38,
        ),
        bodySmall: TextStyle(
          color: TidalColors.textTertiary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
        labelSmall: TextStyle(
          color: TidalColors.textSecondary,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.75,
        ),
      ),
    );
  }
}
