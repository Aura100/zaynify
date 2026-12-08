import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/tidal_colors.dart';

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
        AudioQualityTier.max => TidalColors.gold,
        AudioQualityTier.high => TidalColors.cyan,
        AudioQualityTier.dolbyAtmos => TidalColors.spatial,
        AudioQualityTier.low => TidalColors.textSecondary,
      };

  Color get surfaceColor => switch (this) {
        AudioQualityTier.max => TidalColors.goldSurface,
        AudioQualityTier.high => TidalColors.cyanSurface,
        AudioQualityTier.dolbyAtmos => TidalColors.spatialSurface,
        AudioQualityTier.low => TidalColors.surfaceActive,
      };
}

/// TIDAL signature quality badge (`MAX`, `HIGH`, `LOW`, `DOLBY ATMOS`).
class TidalQualityBadge extends StatelessWidget {
  final AudioQualityTier tier;
  final bool compact;
  final VoidCallback? onTap;

  const TidalQualityBadge({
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

/// Small explicit lyrics `[E]` indicator matching TIDAL track rows.
class TidalExplicitBadge extends StatelessWidget {
  const TidalExplicitBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
      decoration: BoxDecoration(
        color: TidalColors.surfaceActive,
        borderRadius: BorderRadius.circular(3),
      ),
      child: const Text(
        'E',
        style: TextStyle(
          color: TidalColors.textSecondary,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}

/// Video `HD` or `MUSIC VIDEO` badge pill.
class TidalVideoBadge extends StatelessWidget {
  final String label;

  const TidalVideoBadge({super.key, this.label = 'VIDEO'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: TidalColors.border, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.videocam_rounded,
            size: 11,
            color: TidalColors.cyan,
          ),
          const SizedBox(width: 3.5),
          Text(
            label,
            style: const TextStyle(
              color: TidalColors.textPrimary,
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

/// Animated 3-bar TIDAL equalizer shown on the active track row.
class TidalEqualizerBars extends StatefulWidget {
  final bool isPlaying;
  final Color color;
  final double size;

  const TidalEqualizerBars({
    super.key,
    required this.isPlaying,
    this.color = TidalColors.cyan,
    this.size = 15,
  });

  @override
  State<TidalEqualizerBars> createState() => _TidalEqualizerBarsState();
}

class _TidalEqualizerBarsState extends State<TidalEqualizerBars>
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
  void didUpdateWidget(covariant TidalEqualizerBars oldWidget) {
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

/// Official TIDAL 4-diamond geometric brand emblem.
class TidalLogoMark extends StatelessWidget {
  final double size;
  final Color color;
  final bool showWordmark;

  const TidalLogoMark({
    super.key,
    this.size = 24,
    this.color = TidalColors.textPrimary,
    this.showWordmark = true,
  });

  @override
  Widget build(BuildContext context) {
    final diamond = size * 0.27;
    Widget gem() => Transform.rotate(
          angle: math.pi / 4,
          child: Container(
            width: diamond,
            height: diamond,
            color: color,
          ),
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size * 1.35,
          height: size * 0.9,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [gem(), gem(), gem()],
              ),
              SizedBox(height: size * 0.11),
              gem(),
            ],
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 10),
          Text(
            'TIDAL',
            style: TextStyle(
              color: color,
              fontSize: size * 0.72,
              fontWeight: FontWeight.w800,
              letterSpacing: 3.6,
            ),
          ),
        ],
      ],
    );
  }
}
