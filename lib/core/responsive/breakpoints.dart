import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

enum ZaynifyScreenSize { compact, medium, expanded }

/// Cross-platform responsive layout breakpoints for Android, iOS, macOS,
/// Windows, Linux, and Web.
abstract final class ZaynifyBreakpoints {
  static const double compactMaxWidth = 640;
  static const double mediumMaxWidth = 1040;
  static const double widePanelMinWidth = 1320;

  static ZaynifyScreenSize ofWidth(double width) {
    if (width < compactMaxWidth) return ZaynifyScreenSize.compact;
    if (width < mediumMaxWidth) return ZaynifyScreenSize.medium;
    return ZaynifyScreenSize.expanded;
  }

  static ZaynifyScreenSize of(BuildContext context) {
    return ofWidth(MediaQuery.sizeOf(context).width);
  }

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compactMaxWidth;

  static bool isMedium(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= compactMaxWidth && w < mediumMaxWidth;
  }

  static bool isExpanded(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mediumMaxWidth;

  static bool canDockSidePanel(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= widePanelMinWidth;

  /// Detects desktop/web pointer platforms for hover & shortcut affordances.
  static bool get isDesktopOrWeb {
    if (kIsWeb) return true;
    return switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };
  }

  /// Adaptive grid column count based on available width.
  static int gridColumnsForWidth(double width, {double minTileWidth = 185}) {
    if (width < 380) return 2;
    final cols = (width / minTileWidth).floor();
    return cols.clamp(2, 7);
  }

  /// Horizontal content padding tuned to viewport size.
  static double horizontalPadding(double width) {
    if (width < compactMaxWidth) return 16;
    if (width < mediumMaxWidth) return 24;
    return 32;
  }
}
