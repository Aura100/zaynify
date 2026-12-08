import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/state/zaynify_app_state.dart';
import 'player_controller.dart';

/// Floating rounded dark glass mini player (`height: 64`, horizontal margin `10`)
/// for compact mobile viewports (`< 640px`), supporting swipe-to-skip gestures.
class ZaynifyMobileMiniPlayer extends StatelessWidget {
  final ZaynifyPlayerController player;
  final ZaynifyAppState appState;

  const ZaynifyMobileMiniPlayer({
    super.key,
    required this.player,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([player, appState]),
      builder: (context, _) {
        final track = player.currentTrack;
        final video = player.activeVideo;
        if (track == null && video == null) {
          return const SizedBox.shrink();
        }

        final isVideoMode =
            player.mode == ZaynifyPlaybackMode.video && video != null;
        final title = isVideoMode ? video.title : (track?.title ?? 'ZAYNIFY');
        final artist = isVideoMode
            ? video.artistName
            : (track?.artistName ?? '');
        final coverUrl = isVideoMode
            ? video.thumbnailUrl
            : (track?.coverUrl ?? '');
        final accent = isVideoMode
            ? video.accentColor
            : (track?.accentColor ?? ZaynifyColors.cyan);
        final isFav = track != null && appState.isTrackFavorite(track.id);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => player.openFullscreen(videoMode: isVideoMode),
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity < -180) {
                player.skipNext();
              } else if (velocity > 180) {
                player.skipPrevious();
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: 64,
                  decoration: BoxDecoration(
                    color: ZaynifyColors.glassOverlay,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.10),
                      width: 0.9,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.55),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Thin 2px top progress bar
                      SizedBox(
                        height: 2,
                        child: LinearProgressIndicator(
                          value: player.progress,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            accent == ZaynifyColors.pureBlack
                                ? ZaynifyColors.cyan
                                : accent,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            children: [
                              ZaynifyArtwork(
                                imageUrl: coverUrl,
                                width: 44,
                                height: 44,
                                borderRadius: 8,
                                accentColor: accent,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: ZaynifyColors.textPrimary,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        if (track != null &&
                                            track.explicit) ...[
                                          const SizedBox(width: 5),
                                          const ZaynifyExplicitBadge(),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            artist,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: ZaynifyColors.textSecondary,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        if (isVideoMode)
                                          ZaynifyVideoBadge(
                                            label: player.videoQualityLabel,
                                          )
                                        else
                                          ZaynifyQualityBadge(
                                            tier: player.effectiveQuality,
                                            compact: true,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              _MiniActionButton(
                                icon: isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: isFav
                                    ? ZaynifyColors.cyan
                                    : ZaynifyColors.textSecondary,
                                onTap: track != null
                                    ? () =>
                                        appState.toggleTrackFavorite(track.id)
                                    : null,
                              ),
                              _MiniActionButton(
                                icon: player.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 26,
                                color: ZaynifyColors.textPrimary,
                                onTap: player.togglePlayPause,
                              ),
                              _MiniActionButton(
                                icon: Icons.skip_next_rounded,
                                size: 23,
                                color: ZaynifyColors.textPrimary,
                                onTap: player.skipNext,
                              ),
                            ],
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

class _MiniActionButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color color;
  final VoidCallback? onTap;

  const _MiniActionButton({
    required this.icon,
    this.size = 20,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 44,
        child: Icon(icon, size: size, color: color),
      ),
    );
  }
}
