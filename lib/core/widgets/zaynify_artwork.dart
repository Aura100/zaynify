import 'package:material_ui/material_ui.dart';
import '../theme/zaynify_colors.dart';

/// Renders local bundled assets or remote HTTPS artwork seamlessly with a sleek
/// gradient vinyl/geometric fallback so no broken image ever appears.
class ZaynifyArtwork extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool circular;
  final Color accentColor;
  final IconData fallbackIcon;
  final BoxFit fit;

  const ZaynifyArtwork({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = 6,
    this.circular = false,
    this.accentColor = ZaynifyColors.cyan,
    this.fallbackIcon = Icons.album_rounded,
    this.fit = BoxFit.cover,
  });

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: 0.42),
            ZaynifyColors.surfaceElevated,
            ZaynifyColors.pureBlack,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        color: ZaynifyColors.textPrimary.withValues(alpha: 0.7),
        size: ((width ?? height ?? 56) * 0.38).clamp(16.0, 48.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (imageUrl.isEmpty) {
      child = _buildFallback();
    } else if (imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://')) {
      child = Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    } else {
      child = Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    }

    if (circular) {
      return ClipOval(
        child: SizedBox(width: width, height: height, child: child),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: width, height: height, child: child),
    );
  }
}
