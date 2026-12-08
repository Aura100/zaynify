import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/zaynify_colors.dart';

enum AudioQualityTier {
  low('LOW', '96 kbps AAC', '320 kbps AAC'),
  high('HIGH', '16-bit, 44.1 kHz FLAC', 'Up to 1,411 kbps Lossless'),
  max('MAX', '24-bit, 192 kHz HiRes FLAC', 'Up to 9,216 kbps Master Quality'),
  dolbyAtmos('DOLBY ATMOS', 'Spatial Audio • EAC3-JOC', 'Immersive 3D Soundstage');

  final String badgeLabel;
  final String specSummary;
  final String bitrateDetail;

  const AudioQualityTier(this.badgeLabel, this.specSummary, this.bitrateDetail);

  Color get accentColor => switch (this) {
        AudioQualityTier.max => ZaynifyColors.gold,
        AudioQualityTier.high => ZaynifyColors.cyan,
        AudioQualityTier.dolbyAtmos => ZaynifyColors.spatial,
        AudioQualityTier.low => ZaynifyColors.textSecondary,
      };

  Color get surfaceColor => switch (this) {
        AudioQualityTier.max => ZaynifyColors.goldSurface,
        AudioQualityTier.high => ZaynifyColors.cyanSurface,
        AudioQualityTier.dolbyAtmos => ZaynifyColors.spatialSurface,
        AudioQualityTier.low => ZaynifyColors.surfaceActive,
      };
}

/// Zaynify signature quality badge (`MAX`, `HIGH`, `LOW`, `DOLBY ATMOS`).
class ZaynifyQualityBadge extends StatelessWidget {
  final AudioQualityTier tier;
  final bool compact;
  final VoidCallback? onTap;

  const ZaynifyQualityBadge({
    super.key,
    required this.tier,
    this.compact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = tier.accentColor;
    final badge = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 5.5 : 7.5,
        vertical: compact ? 1.5 : 2.5,
      ),
      decoration: BoxDecoration(
        color: tier.surfaceColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: color.withValues(alpha: 0.45),
          width: 0.8,
        ),
      ),
      child: Text(
        tier.badgeLabel,
        style: TextStyle(
          color: color,
          fontSize: compact ? 9.5 : 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
          height: 1.15,
        ),
      ),
    );

    if (onTap == null) return badge;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: badge),
    );
  }
}

/// Small explicit lyrics `[E]` indicator matching Zaynify track rows.
class ZaynifyExplicitBadge extends StatelessWidget {
  const ZaynifyExplicitBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
      decoration: BoxDecoration(
        color: ZaynifyColors.surfaceActive,
        borderRadius: BorderRadius.circular(3),
      ),
      child: const Text(
        'E',
        style: TextStyle(
          color: ZaynifyColors.textSecondary,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}

/// Video `HD` or `MUSIC VIDEO` badge pill.
class ZaynifyVideoBadge extends StatelessWidget {
  final String label;

  const ZaynifyVideoBadge({super.key, this.label = 'VIDEO'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: ZaynifyColors.border, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.videocam_rounded,
            size: 11,
            color: ZaynifyColors.cyan,
          ),
          const SizedBox(width: 3.5),
          Text(
            label,
            style: const TextStyle(
              color: ZaynifyColors.textPrimary,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated 3-bar Zaynify equalizer shown on the active track row.
class ZaynifyEqualizerBars extends StatefulWidget {
  final bool isPlaying;
  final Color color;
  final double size;

  const ZaynifyEqualizerBars({
    super.key,
    required this.isPlaying,
    this.color = ZaynifyColors.cyan,
    this.size = 15,
  });

  @override
  State<ZaynifyEqualizerBars> createState() => _ZaynifyEqualizerBarsState();
}

class _ZaynifyEqualizerBarsState extends State<ZaynifyEqualizerBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ZaynifyEqualizerBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final phase = _controller.value * 2 * math.pi;
          final heights = widget.isPlaying
              ? [
                  0.32 + 0.65 * (0.5 + 0.5 * math.sin(phase)),
                  0.32 + 0.65 * (0.5 + 0.5 * math.sin(phase + 2.1)),
                  0.32 + 0.65 * (0.5 + 0.5 * math.sin(phase + 4.2)),
                ]
              : [0.35, 0.55, 0.28];

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(3, (i) {
              return Container(
                width: widget.size * 0.23,
                height: widget.size * heights[i],
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

/// Original Zaynify brand mark: a rounded tile holding a stylised "Z"
/// built from two bars and a rising diagonal, in the cyan-to-gold gradient.
class ZaynifyLogoMark extends StatelessWidget {
  final double size;
  final Color color;
  final bool showWordmark;

  const ZaynifyLogoMark({
    super.key,
    this.size = 24,
    this.color = ZaynifyColors.textPrimary,
    this.showWordmark = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size.square(size * 1.1),
          painter: ZaynifyMarkPainter(),
        ),
        if (showWordmark) ...[
          SizedBox(width: size * 0.4),
          Text(
            'ZAYNIFY',
            style: TextStyle(
              color: color,
              fontSize: size * 0.7,
              fontWeight: FontWeight.w800,
              letterSpacing: size * 0.14,
            ),
          ),
        ],
      ],
    );
  }
}

/// Paints the Zaynify "Z" mark. Also used to render the app icon.
class ZaynifyMarkPainter extends CustomPainter {
  const ZaynifyMarkPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    final tile = RRect.fromRectAndRadius(rect, Radius.circular(s.width * 0.26));
    canvas.drawRRect(tile, Paint()..color = const Color(0xFF0B0B0E));
    canvas.drawRRect(
      tile.deflate(s.width * 0.02),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width * 0.03
        ..color = ZaynifyColors.border,
    );
    final w = s.width;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w * 0.115
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [ZaynifyColors.cyan, ZaynifyColors.gold],
      ).createShader(rect);
    final path = Path()
      ..moveTo(w * 0.27, w * 0.29)
      ..lineTo(w * 0.73, w * 0.29)
      ..lineTo(w * 0.27, w * 0.71)
      ..lineTo(w * 0.73, w * 0.71);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
