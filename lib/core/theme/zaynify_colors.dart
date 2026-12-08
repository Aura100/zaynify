import 'package:material_ui/material_ui.dart';

/// Authentic Zaynify 1:1 color palette and brand design tokens.
abstract final class ZaynifyColors {
  // Core Canvas & Surfaces
  static const Color pureBlack = Color(0xFF000000);
  static const Color background = Color(0xFF08080A);
  static const Color surface = Color(0xFF121214);
  static const Color surfaceElevated = Color(0xFF1A1A1E);
  static const Color surfaceHover = Color(0xFF232329);
  static const Color surfaceActive = Color(0xFF2C2C34);
  static const Color playerBar = Color(0xFF111114);
  static const Color glassOverlay = Color(0xCC1B1B20);

  // Borders & Dividers
  static const Color border = Color(0xFF26262C);
  static const Color borderSubtle = Color(0xFF1C1C21);

  // Zaynify Signature Accents
  /// Cyan accent used for HIGH lossless FLAC, links, and active controls.
  static const Color cyan = Color(0xFF00FFFF);
  static const Color cyanMuted = Color(0xFF2CE5D8);
  static const Color cyanSurface = Color(0x2400FFFF);

  /// Gold/Amber accent used for MAX (HiRes FLAC up to 24-bit, 192 kHz).
  static const Color gold = Color(0xFFFFD43B);
  static const Color goldWarm = Color(0xFFF5B642);
  static const Color goldSurface = Color(0x26FFD43B);

  /// Spatial / Dolby Atmos violet-blue badge accent.
  static const Color spatial = Color(0xFF9B87F5);
  static const Color spatialSurface = Color(0x269B87F5);

  // Typography
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA7A7AE);
  static const Color textTertiary = Color(0xFF6E6E77);

  // Semantic
  static const Color danger = Color(0xFFFF4D6A);
  static const Color success = Color(0xFF2CE59B);
}
