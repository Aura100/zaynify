import 'package:material_ui/material_ui.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/state/zaynify_app_state.dart';
import 'player_controller.dart';
import 'signal_path_popover.dart';

/// 88px tall pitch-dark bottom transport bar for Zaynify Desktop, Web, and Tablet
/// (`width >= 640px`), completely responsive and overflow-proof across all widths.
class ZaynifyDesktopPlayerBar extends StatelessWidget {
  final ZaynifyPlayerController player;
  final ZaynifyAppState appState;

  const ZaynifyDesktopPlayerBar({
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
        final isVideoMode =
            player.mode == ZaynifyPlaybackMode.video && video != null;

        final displayTitle = isVideoMode
            ? video.title
            : (track?.title ?? 'No Track Selected');
        final displayArtist = isVideoMode
            ? video.artistName
            : (track?.fullArtistLine ?? 'ZAYNIFY');
        final artistId = isVideoMode ? video.artistId : track?.artistId;
        final coverUrl = isVideoMode
            ? video.thumbnailUrl
            : (track?.coverUrl ?? '');
        final accent = isVideoMode
            ? video.accentColor
            : (track?.accentColor ?? ZaynifyColors.cyan);
        final isFav = track != null && appState.isTrackFavorite(track.id);

        return Container(
          height: 88,
          decoration: const BoxDecoration(
            color: ZaynifyColors.playerBar,
            border: Border(
              top: BorderSide(color: ZaynifyColors.border, width: 1),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final compactControls = width < 760;
              final showLyricsBtn = width >= 740;
              final showCreditsBtn = width >= 840;
              final showVolume = width >= 900;
              final showMuteOnly = width >= 800 && width < 900;
              final showModeLabels = width >= 720;
              final volumeSliderWidth = width >= 1120 ? 92.0 : 72.0;
              final horizontalPad = width < 760 ? 12.0 : 20.0;

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                child: Row(
                  children: [
                    // 1. LEFT: Artwork + Track/Video Info + Explicit + Favorite
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () => player.openFullscreen(
                                videoMode: isVideoMode,
                              ),
                              child: Stack(
                                children: [
                                  ZaynifyArtwork(
                                    imageUrl: coverUrl,
                                    width: 56,
                                    height: 56,
                                    borderRadius: 6,
                                    accentColor: accent,
                                  ),
                                  if (isVideoMode)
                                    Positioned(
                                      right: 3,
                                      bottom: 3,
                                      child: Container(
                                        padding: const EdgeInsets.all(2.5),
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.75),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: const Icon(
                                          Icons.videocam_rounded,
                                          size: 11,
                                          color: ZaynifyColors.cyan,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: compactControls ? 10 : 13),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        child: GestureDetector(
                                          onTap: () => player.openFullscreen(
                                            videoMode: isVideoMode,
                                          ),
                                          child: Text(
                                            displayTitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: ZaynifyColors.textPrimary,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (track != null && track.explicit) ...[
                                      const SizedBox(width: 6),
                                      const ZaynifyExplicitBadge(),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                MouseRegion(
                                  cursor: artistId != null
                                      ? SystemMouseCursors.click
                                      : SystemMouseCursors.basic,
                                  child: GestureDetector(
                                    onTap: artistId != null
                                        ? () => appState.openArtist(artistId)
                                        : null,
                                    child: Text(
                                      displayArtist,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: ZaynifyColors.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          _BarIconBtn(
                            tooltip: isFav
                                ? 'Remove from Favorites'
                                : 'Add to Favorites',
                            icon: isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav
                                ? ZaynifyColors.cyan
                                : ZaynifyColors.textSecondary,
                            onTap: track != null
                                ? () => appState.toggleTrackFavorite(track.id)
                                : null,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: compactControls ? 10 : 18),

                    // 2. CENTER: Transport Controls + Seek Slider Row
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Transport buttons
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _TransportModeBtn(
                                tooltip: 'Shuffle',
                                icon: Icons.shuffle_rounded,
                                active: player.shuffleEnabled,
                                onTap: player.toggleShuffle,
                              ),
                              SizedBox(width: compactControls ? 8 : 14),
                              _BarIconBtn(
                                tooltip: 'Previous',
                                icon: Icons.skip_previous_rounded,
                                size: 24,
                                color: ZaynifyColors.textPrimary,
                                onTap: player.skipPrevious,
                              ),
                              SizedBox(width: compactControls ? 8 : 14),
                              // Crisp White Circular Play / Pause
                              MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: player.togglePlayPause,
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ZaynifyColors.textPrimary,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white
                                              .withValues(alpha: 0.16),
                                          blurRadius: 10,
                                        ),
                                      ],
                                    ),
                                    child: player.isBuffering
                                        ? const Padding(
                                            padding: EdgeInsets.all(9),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: ZaynifyColors.pureBlack,
                                            ),
                                          )
                                        : Icon(
                                            player.isPlaying
                                                ? Icons.pause_rounded
                                                : Icons.play_arrow_rounded,
                                            color: ZaynifyColors.pureBlack,
                                            size: 22,
                                          ),
                                  ),
                                ),
                              ),
                              SizedBox(width: compactControls ? 8 : 14),
                              _BarIconBtn(
                                tooltip: 'Next',
                                icon: Icons.skip_next_rounded,
                                size: 24,
                                color: ZaynifyColors.textPrimary,
                                onTap: player.skipNext,
                              ),
                              SizedBox(width: compactControls ? 8 : 14),
                              _TransportModeBtn(
                                tooltip: switch (player.repeatMode) {
                                  ZaynifyRepeatMode.off => 'Repeat Off',
                                  ZaynifyRepeatMode.all => 'Repeat Queue',
                                  ZaynifyRepeatMode.one => 'Repeat Track',
                                },
                                icon: player.repeatMode == ZaynifyRepeatMode.one
                                    ? Icons.repeat_one_rounded
                                    : Icons.repeat_rounded,
                                active:
                                    player.repeatMode != ZaynifyRepeatMode.off,
                                onTap: player.cycleRepeatMode,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Compact Seek Row
                          Row(
                            children: [
                              SizedBox(
                                width: 36,
                                child: Text(
                                  ZaynifyFormatters.duration(player.position),
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: ZaynifyColors.textTertiary,
                                    fontSize: 11,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 3,
                                    activeTrackColor: ZaynifyColors.textPrimary,
                                    inactiveTrackColor:
                                        ZaynifyColors.surfaceActive,
                                    thumbColor: ZaynifyColors.cyan,
                                    overlayColor: ZaynifyColors.cyan
                                        .withValues(alpha: 0.16),
                                    thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 5,
                                    ),
                                    overlayShape: const RoundSliderOverlayShape(
                                      overlayRadius: 10,
                                    ),
                                  ),
                                  child: Slider(
                                    value: player.progress,
                                    onChanged: (val) {
                                      final targetMs =
                                          (val * player.duration.inMilliseconds)
                                              .round();
                                      player.seek(
                                        Duration(milliseconds: targetMs),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 36,
                                child: Text(
                                  ZaynifyFormatters.duration(player.duration),
                                  style: const TextStyle(
                                    color: ZaynifyColors.textTertiary,
                                    fontSize: 11,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: compactControls ? 10 : 18),

                    // 3. RIGHT: Audio|Video Switch, Quality Badge, Panels, Volume, Fullscreen
                    Expanded(
                      flex: compactControls ? 4 : 3,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (player.canSwitchToVideo) ...[
                                _AudioVideoPillSwitch(
                                  mode: player.mode,
                                  showLabels: showModeLabels,
                                  onChanged: player.setPlaybackMode,
                                ),
                                const SizedBox(width: 8),
                              ],
                              ZaynifyQualityBadge(
                                tier: player.effectiveQuality,
                                compact: width < 860,
                                onTap: () => showZaynifySignalPathModal(
                                  context,
                                  player: player,
                                  appState: appState,
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (showLyricsBtn)
                                _BarIconBtn(
                                  tooltip: 'Lyrics',
                                  icon: Icons.lyrics_outlined,
                                  active: appState.isSidePanelOpen &&
                                      appState.sidePanelTab ==
                                          ZaynifySidePanelTab.lyrics,
                                  onTap: () => appState.toggleSidePanel(
                                    ZaynifySidePanelTab.lyrics,
                                  ),
                                ),
                              _BarIconBtn(
                                tooltip: 'Play Queue',
                                icon: Icons.queue_music_rounded,
                                active: appState.isSidePanelOpen &&
                                    appState.sidePanelTab ==
                                        ZaynifySidePanelTab.queue,
                                onTap: () => appState.toggleSidePanel(
                                  ZaynifySidePanelTab.queue,
                                ),
                              ),
                              if (showCreditsBtn)
                                _BarIconBtn(
                                  tooltip: 'Track Credits',
                                  icon: Icons.info_outline_rounded,
                                  active: appState.isSidePanelOpen &&
                                      appState.sidePanelTab ==
                                          ZaynifySidePanelTab.credits,
                                  onTap: () => appState.toggleSidePanel(
                                    ZaynifySidePanelTab.credits,
                                  ),
                                ),
                              if (showMuteOnly)
                                _BarIconBtn(
                                  tooltip: player.isMuted ? 'Unmute' : 'Mute',
                                  icon: _volumeIcon(
                                    player.volume,
                                    player.isMuted,
                                  ),
                                  onTap: player.toggleMute,
                                ),
                              if (showVolume) ...[
                                _BarIconBtn(
                                  tooltip: player.isMuted ? 'Unmute' : 'Mute',
                                  icon: _volumeIcon(
                                    player.volume,
                                    player.isMuted,
                                  ),
                                  onTap: player.toggleMute,
                                ),
                                SizedBox(
                                  width: volumeSliderWidth,
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 3,
                                      activeTrackColor: ZaynifyColors.textPrimary,
                                      inactiveTrackColor:
                                          ZaynifyColors.surfaceActive,
                                      thumbColor: ZaynifyColors.textPrimary,
                                      overlayColor: Colors.white
                                          .withValues(alpha: 0.14),
                                      thumbShape: const RoundSliderThumbShape(
                                        enabledThumbRadius: 4.5,
                                      ),
                                      overlayShape:
                                          const RoundSliderOverlayShape(
                                        overlayRadius: 9,
                                      ),
                                    ),
                                    child: Slider(
                                      value: player.volume,
                                      onChanged: player.setVolume,
                                    ),
                                  ),
                                ),
                              ],
                              _BarIconBtn(
                                tooltip: 'Fullscreen Now Playing',
                                icon: Icons.open_in_full_rounded,
                                size: 17,
                                onTap: () => player.openFullscreen(
                                  videoMode: isVideoMode,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  static IconData _volumeIcon(double vol, bool muted) {
    if (muted || vol <= 0.01) return Icons.volume_off_rounded;
    if (vol < 0.45) return Icons.volume_down_rounded;
    return Icons.volume_up_rounded;
  }
}

class _AudioVideoPillSwitch extends StatelessWidget {
  final ZaynifyPlaybackMode mode;
  final bool showLabels;
  final ValueChanged<ZaynifyPlaybackMode> onChanged;

  const _AudioVideoPillSwitch({
    required this.mode,
    required this.showLabels,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isAudio = mode == ZaynifyPlaybackMode.audio;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: ZaynifyColors.surfaceElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ZaynifyColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment(
            selected: isAudio,
            icon: Icons.music_note_rounded,
            label: 'Audio',
            onTap: () => onChanged(ZaynifyPlaybackMode.audio),
          ),
          _segment(
            selected: !isAudio,
            icon: Icons.videocam_rounded,
            label: 'Video',
            onTap: () => onChanged(ZaynifyPlaybackMode.video),
          ),
        ],
      ),
    );
  }

  Widget _segment({
    required bool selected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(
            horizontal: showLabels ? 9 : 7,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: selected ? ZaynifyColors.surfaceActive : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: selected ? ZaynifyColors.cyan : ZaynifyColors.textSecondary,
              ),
              if (showLabels) ...[
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? ZaynifyColors.textPrimary
                        : ZaynifyColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BarIconBtn extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final double size;
  final Color? color;
  final bool active;
  final VoidCallback? onTap;

  const _BarIconBtn({
    required this.tooltip,
    required this.icon,
    this.size = 19,
    this.color,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = active
        ? ZaynifyColors.cyan
        : (color ?? ZaynifyColors.textSecondary);
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: onTap != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: active
                ? BoxDecoration(
                    color: ZaynifyColors.cyanSurface,
                    borderRadius: BorderRadius.circular(7),
                  )
                : null,
            child: Icon(icon, size: size, color: effectiveColor),
          ),
        ),
      ),
    );
  }
}

class _TransportModeBtn extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _TransportModeBtn({
    required this.tooltip,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 28,
            height: 28,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: active ? ZaynifyColors.cyan : ZaynifyColors.textSecondary,
                ),
                if (active)
                  Positioned(
                    bottom: 1,
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: ZaynifyColors.cyan,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
