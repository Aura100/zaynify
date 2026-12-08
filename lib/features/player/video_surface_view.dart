import 'dart:math' as math;
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/models/zaynify_models.dart';
import '../../data/state/zaynify_app_state.dart';
import 'player_controller.dart';

/// 16:9 Zaynify HD Music Video surface with native `VideoPlayer` rendering and
/// an authentic 60fps animated **Zaynify HD Cinema Stage** fallback for Linux
/// desktop, headless tests, or buffering states.
class ZaynifyVideoSurfaceView extends StatefulWidget {
  final ZaynifyPlayerController player;
  final bool showControlsOverlay;
  final BorderRadius? borderRadius;

  const ZaynifyVideoSurfaceView({
    super.key,
    required this.player,
    this.showControlsOverlay = true,
    this.borderRadius,
  });

  @override
  State<ZaynifyVideoSurfaceView> createState() => _ZaynifyVideoSurfaceViewState();
}

class _ZaynifyVideoSurfaceViewState extends State<ZaynifyVideoSurfaceView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _stageController;
  bool _hovering = false;
  bool _touchControlsVisible = true;

  static const List<String> _resolutions = ['4K MASTER', '1080P HD', '720P'];

  @override
  void initState() {
    super.initState();
    _stageController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    widget.player.addListener(_syncAnimationState);
    _syncAnimationState();
  }

  @override
  void didUpdateWidget(covariant ZaynifyVideoSurfaceView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.player != widget.player) {
      oldWidget.player.removeListener(_syncAnimationState);
      widget.player.addListener(_syncAnimationState);
      _syncAnimationState();
    }
  }

  void _syncAnimationState() {
    if (!mounted) return;
    if (widget.player.isPlaying) {
      if (!_stageController.isAnimating) {
        _stageController.repeat();
      }
    } else {
      if (_stageController.isAnimating) {
        _stageController.stop();
      }
    }
  }

  @override
  void dispose() {
    widget.player.removeListener(_syncAnimationState);
    _stageController.dispose();
    super.dispose();
  }

  void _cycleResolution() {
    final current = widget.player.videoQualityLabel;
    final idx = _resolutions.indexOf(current);
    final next = _resolutions[(idx + 1) % _resolutions.length];
    widget.player.setVideoQualityLabel(next);
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? BorderRadius.circular(14);

    return ListenableBuilder(
      listenable: widget.player,
      builder: (context, _) {
        final player = widget.player;
        final video = player.activeVideo;
        final track = player.currentTrack;
        final hasNative =
            player.hasNativeVideoTexture && player.videoController != null;
        final accent =
            video?.accentColor ?? track?.accentColor ?? ZaynifyColors.cyan;
        final controlsShown = widget.showControlsOverlay &&
            (_hovering || _touchControlsVisible || !player.isPlaying);

        return MouseRegion(
          onEnter: (_) => setState(() => _hovering = true),
          onExit: (_) => setState(() => _hovering = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.showControlsOverlay
                ? () {
                    if (ZaynifyBreakpoints.isDesktopOrWeb) {
                      player.togglePlayPause();
                    } else {
                      setState(
                        () => _touchControlsVisible = !_touchControlsVisible,
                      );
                    }
                  }
                : null,
            child: ClipRRect(
              borderRadius: radius,
              child: Container(
                decoration: BoxDecoration(
                  color: ZaynifyColors.pureBlack,
                  borderRadius: radius,
                  border: Border.all(
                    color: accent.withValues(alpha: 0.24),
                    width: 1,
                  ),
                ),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (hasNative)
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: VideoPlayer(player.videoController!),
                        )
                      else
                        _CinemaStageCanvas(
                          animation: _stageController,
                          player: player,
                          video: video,
                          track: track,
                          accentColor: accent,
                        ),

                      // Top metadata pills (Category + Resolution)
                      Positioned(
                        top: 12,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            _CinemaPill(
                              icon: Icons.videocam_rounded,
                              label: (video?.category ?? 'MUSIC VIDEO')
                                  .toUpperCase(),
                              iconColor: ZaynifyColors.cyan,
                            ),
                            const SizedBox(width: 8),
                            _CinemaPill(
                              label: player.videoQualityLabel.isNotEmpty
                                  ? player.videoQualityLabel
                                  : (video?.resolutionLabel ?? '4K MASTER'),
                              accentBorder: ZaynifyColors.gold,
                              textColor: ZaynifyColors.gold,
                              onTap: widget.showControlsOverlay
                                  ? _cycleResolution
                                  : null,
                            ),
                            const Spacer(),
                            if (player.isBuffering)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: ZaynifyColors.cyan,
                                ),
                              )
                            else if (player.isPlaying)
                              ZaynifyEqualizerBars(
                                isPlaying: player.isPlaying,
                                color: accent,
                                size: 14,
                              ),
                          ],
                        ),
                      ),

                      // Optional interactive controls overlay
                      if (widget.showControlsOverlay)
                        AnimatedOpacity(
                          opacity: controlsShown ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: IgnorePointer(
                            ignoring: !controlsShown,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.25),
                                    Colors.black.withValues(alpha: 0.12),
                                    Colors.black.withValues(alpha: 0.78),
                                  ],
                                ),
                              ),
                              child: Stack(
                                children: [
                                  // Center Play / Pause Button
                                  Center(
                                    child: MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: GestureDetector(
                                        onTap: player.togglePlayPause,
                                        child: Container(
                                          width: 60,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.black
                                                .withValues(alpha: 0.62),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.85),
                                              width: 1.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: accent.withValues(
                                                  alpha: 0.35,
                                                ),
                                                blurRadius: 20,
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            player.isPlaying
                                                ? Icons.pause_rounded
                                                : Icons.play_arrow_rounded,
                                            color: ZaynifyColors.textPrimary,
                                            size: 34,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Bottom cinema toolbar
                                  Positioned(
                                    left: 12,
                                    right: 12,
                                    bottom: 10,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                video?.title ??
                                                    track?.title ??
                                                    'Zaynify Video',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color:
                                                      ZaynifyColors.textPrimary,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                '${video?.artistName ?? track?.artistName ?? ''} • ${ZaynifyFormatters.duration(player.position)} / ${ZaynifyFormatters.duration(player.duration)}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color:
                                                      ZaynifyColors.textSecondary,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        // Resolution selector pill
                                        PopupMenuButton<String>(
                                          tooltip: 'Video Quality',
                                          color: ZaynifyColors.surfaceElevated,
                                          onSelected:
                                              player.setVideoQualityLabel,
                                          itemBuilder: (_) => _resolutions
                                              .map(
                                                (res) => PopupMenuItem<String>(
                                                  value: res,
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        player.videoQualityLabel ==
                                                                res
                                                            ? Icons
                                                                .check_rounded
                                                            : Icons.hd_outlined,
                                                        size: 16,
                                                        color: player
                                                                    .videoQualityLabel ==
                                                                res
                                                            ? ZaynifyColors.cyan
                                                            : ZaynifyColors
                                                                .textSecondary,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        res,
                                                        style: const TextStyle(
                                                          color: ZaynifyColors
                                                              .textPrimary,
                                                          fontSize: 12.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black
                                                  .withValues(alpha: 0.65),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: ZaynifyColors.border,
                                              ),
                                            ),
                                            child: Text(
                                              player.videoQualityLabel,
                                              style: const TextStyle(
                                                color: ZaynifyColors.textPrimary,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 0.6,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        // Theater Mode Toggle
                                        _OverlayIconBtn(
                                          tooltip: player.isTheaterMode
                                              ? 'Exit Theater Mode'
                                              : 'Theater Mode',
                                          icon: player.isTheaterMode
                                              ? Icons.width_normal_rounded
                                              : Icons.width_wide_rounded,
                                          active: player.isTheaterMode,
                                          onTap: player.toggleTheaterMode,
                                        ),
                                        const SizedBox(width: 6),
                                        // Fullscreen Button
                                        _OverlayIconBtn(
                                          tooltip: player.isFullscreenOpen
                                              ? 'Minimize Video'
                                              : 'Fullscreen Cinema',
                                          icon: player.isFullscreenOpen
                                              ? Icons.fullscreen_exit_rounded
                                              : Icons.fullscreen_rounded,
                                          onTap: () {
                                            if (player.isFullscreenOpen) {
                                              player.closeFullscreen();
                                            } else {
                                              player.openFullscreen(
                                                videoMode: true,
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CinemaStageCanvas extends StatelessWidget {
  final Animation<double> animation;
  final ZaynifyPlayerController player;
  final ZaynifyVideo? video;
  final ZaynifyTrack? track;
  final Color accentColor;

  const _CinemaStageCanvas({
    required this.animation,
    required this.player,
    required this.video,
    required this.track,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final thumb = video?.thumbnailUrl ?? track?.coverUrl ?? '';

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final phase = animation.value * 2 * math.pi;
        final zoom = 1.05 + 0.045 * math.sin(phase);

        return Stack(
          fit: StackFit.expand,
          children: [
            // Blurred atmospheric backdrop artwork
            Transform.scale(
              scale: 1.18,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Opacity(
                  opacity: 0.58,
                  child: ZaynifyArtwork(
                    imageUrl: thumb,
                    borderRadius: 0,
                    accentColor: accentColor,
                    fallbackIcon: Icons.movie_creation_rounded,
                  ),
                ),
              ),
            ),

            // Subtle breathing hero frame
            Center(
              child: FractionallySizedBox(
                widthFactor: 0.78,
                heightFactor: 0.74,
                child: Transform.scale(
                  scale: player.isPlaying ? zoom : 1.0,
                  child: Opacity(
                    opacity: 0.42,
                    child: ZaynifyArtwork(
                      imageUrl: thumb,
                      borderRadius: 12,
                      accentColor: accentColor,
                      fallbackIcon: Icons.ondemand_video_rounded,
                    ),
                  ),
                ),
              ),
            ),

            // 60fps Concert Spotlights, Spectrum Bars, Scanlines & Vignette
            CustomPaint(
              painter: _ZaynifyCinemaStagePainter(
                phase: phase,
                isPlaying: player.isPlaying,
                progress: player.progress,
                accentColor: accentColor,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ZaynifyCinemaStagePainter extends CustomPainter {
  final double phase;
  final bool isPlaying;
  final double progress;
  final Color accentColor;

  const _ZaynifyCinemaStagePainter({
    required this.phase,
    required this.isPlaying,
    required this.progress,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // 1. Concert Spotlight Beams sweeping from top rigging
    final beam1X = size.width * (0.28 + 0.16 * math.sin(phase));
    final beam2X = size.width * (0.72 + 0.16 * math.cos(phase * 1.25));

    _drawSpotlightBeam(
      canvas,
      size,
      origin: Offset(size.width * 0.22, -10),
      targetX: beam1X,
      color: accentColor.withValues(alpha: isPlaying ? 0.22 : 0.10),
    );
    _drawSpotlightBeam(
      canvas,
      size,
      origin: Offset(size.width * 0.78, -10),
      targetX: beam2X,
      color: ZaynifyColors.cyan.withValues(alpha: isPlaying ? 0.18 : 0.08),
    );

    // 2. Dynamic Waveform / Spectrum Bars along lower cinema floor
    const barCount = 36;
    final stageWidth = size.width * 0.76;
    final startX = (size.width - stageWidth) / 2;
    final slotWidth = stageWidth / barCount;
    final barWidth = (slotWidth * 0.56).clamp(2.0, 10.0);
    final maxBarHeight = size.height * 0.26;
    final baseY = size.height * 0.80;

    final barPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < barCount; i++) {
      final norm = i / (barCount - 1);
      final envelope = math.sin(norm * math.pi);
      final wave1 = math.sin(phase * 3.0 + i * 0.48);
      final wave2 = math.cos(phase * 5.0 - i * 0.31);
      final energy = isPlaying
          ? (0.18 + 0.82 * envelope * (0.5 + 0.32 * wave1 + 0.18 * wave2))
              .clamp(0.08, 1.0)
          : (0.10 + 0.14 * envelope);
      final h = maxBarHeight * energy;
      final x = startX + i * slotWidth;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, baseY - h, barWidth, h),
        const Radius.circular(2),
      );
      barPaint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          ZaynifyColors.cyan.withValues(alpha: 0.88),
          accentColor.withValues(alpha: 0.42),
        ],
      ).createShader(rect.outerRect);
      canvas.drawRRect(rect, barPaint);
    }

    // 3. Subtle horizontal broadcast scanlines
    final scanPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.14)
      ..strokeWidth = 1.0;
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), scanPaint);
    }

    // 4. Cinema radial vignette
    final rect = Offset.zero & size;
    final vignettePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.88,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.64),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, vignettePaint);
  }

  void _drawSpotlightBeam(
    Canvas canvas,
    Size size, {
    required Offset origin,
    required double targetX,
    required Color color,
  }) {
    final spread = size.width * 0.20;
    final path = Path()
      ..moveTo(origin.dx - 8, origin.dy)
      ..lineTo(origin.dx + 8, origin.dy)
      ..lineTo(targetX + spread, size.height)
      ..lineTo(targetX - spread, size.height)
      ..close();

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color,
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ZaynifyCinemaStagePainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.isPlaying != isPlaying ||
        oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor;
  }
}

class _CinemaPill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color? iconColor;
  final Color? accentBorder;
  final Color? textColor;
  final VoidCallback? onTap;

  const _CinemaPill({
    this.icon,
    required this.label,
    this.iconColor,
    this.accentBorder,
    this.textColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3.5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: (accentBorder ?? ZaynifyColors.border).withValues(alpha: 0.65),
          width: 0.9,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: iconColor ?? ZaynifyColors.cyan),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor ?? ZaynifyColors.textPrimary,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.65,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return pill;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: pill),
    );
  }
}

class _OverlayIconBtn extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _OverlayIconBtn({
    required this.tooltip,
    required this.icon,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: active
                  ? ZaynifyColors.cyanSurface
                  : Colors.black.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: active
                    ? ZaynifyColors.cyan.withValues(alpha: 0.6)
                    : ZaynifyColors.border,
              ),
            ),
            child: Icon(
              icon,
              size: 17,
              color: active ? ZaynifyColors.cyan : ZaynifyColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating bottom-right Picture-in-Picture mini video player overlay.
class ZaynifyMiniVideoPipOverlay extends StatelessWidget {
  final ZaynifyPlayerController player;
  final ZaynifyAppState appState;

  const ZaynifyMiniVideoPipOverlay({
    super.key,
    required this.player,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([player, appState]),
      builder: (context, _) {
        final video = player.activeVideo;
        if (!player.isMiniVideoPip ||
            player.isFullscreenOpen ||
            video == null) {
          return const SizedBox.shrink();
        }

        final isCompact = ZaynifyBreakpoints.isCompact(context);
        final cardWidth = isCompact ? 220.0 : 280.0;
        final cardHeight = isCompact ? 145.0 : 185.0;

        final card = Material(
          color: Colors.transparent,
          child: Container(
            width: cardWidth,
            height: cardHeight,
            decoration: BoxDecoration(
              color: ZaynifyColors.surfaceElevated,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: video.accentColor.withValues(alpha: 0.42),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.7),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => player.openFullscreen(videoMode: true),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ZaynifyVideoSurfaceView(
                            player: player,
                            showControlsOverlay: false,
                            borderRadius: BorderRadius.zero,
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _PipControlBtn(
                                  tooltip: 'Expand Fullscreen',
                                  icon: Icons.open_in_full_rounded,
                                  onTap: () =>
                                      player.openFullscreen(videoMode: true),
                                ),
                                const SizedBox(width: 5),
                                _PipControlBtn(
                                  tooltip: 'Close Mini Player',
                                  icon: Icons.close_rounded,
                                  onTap: player.closeMiniVideoPip,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    height: isCompact ? 34 : 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    color: ZaynifyColors.playerBar,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            video.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ZaynifyColors.textPrimary,
                              fontSize: isCompact ? 11 : 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: player.togglePlayPause,
                            child: Icon(
                              player.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: ZaynifyColors.textPrimary,
                              size: isCompact ? 19 : 21,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final boundedViewport = constraints.maxWidth.isFinite &&
                constraints.maxHeight.isFinite &&
                constraints.maxWidth > cardWidth + 32;
            if (!boundedViewport) {
              return card;
            }
            return Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: EdgeInsets.only(
                  right: isCompact ? 12 : 20,
                  bottom: isCompact ? 148 : 104,
                ),
                child: card,
              ),
            );
          },
        );
      },
    );
  }
}

class _PipControlBtn extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const _PipControlBtn({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: 0.8,
              ),
            ),
            child: Icon(icon, size: 13.5, color: ZaynifyColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
