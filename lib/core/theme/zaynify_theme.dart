import 'package:material_ui/material_ui.dart';
import 'zaynify_colors.dart';

abstract final class ZaynifyTheme {
  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: ZaynifyColors.cyan,
      onPrimary: ZaynifyColors.pureBlack,
      secondary: ZaynifyColors.gold,
      onSecondary: ZaynifyColors.pureBlack,
      surface: ZaynifyColors.surface,
      onSurface: ZaynifyColors.textPrimary,
      error: ZaynifyColors.danger,
      onError: ZaynifyColors.textPrimary,
      outline: ZaynifyColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: ZaynifyColors.pureBlack,
      canvasColor: ZaynifyColors.pureBlack,
      cardColor: ZaynifyColors.surface,
      dividerColor: ZaynifyColors.border,
      splashColor: ZaynifyColors.cyanSurface,
      highlightColor: Colors.transparent,
      hoverColor: ZaynifyColors.surfaceHover,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: ZaynifyColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return ZaynifyColors.textSecondary.withValues(alpha: 0.55);
          }
          return ZaynifyColors.textTertiary.withValues(alpha: 0.3);
        }),
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(999),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: ZaynifyColors.textPrimary,
        inactiveTrackColor: ZaynifyColors.textTertiary.withValues(alpha: 0.35),
        thumbColor: ZaynifyColors.textPrimary,
        overlayColor: ZaynifyColors.cyan.withValues(alpha: 0.16),
        trackHeight: 3.0,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5.5),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 12.0),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ZaynifyColors.surfaceElevated,
        contentTextStyle: const TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: ZaynifyColors.border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ZaynifyColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: ZaynifyColors.border),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: ZaynifyColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: ZaynifyColors.border),
        ),
        textStyle: const TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 13.5,
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          height: 1.12,
        ),
        headlineMedium: TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          height: 1.18,
        ),
        headlineSmall: TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
        titleSmall: TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          color: ZaynifyColors.textSecondary,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          height: 1.38,
        ),
        bodySmall: TextStyle(
          color: ZaynifyColors.textTertiary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
        labelSmall: TextStyle(
          color: ZaynifyColors.textSecondary,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.75,
        ),
      ),
    );
  }
}
