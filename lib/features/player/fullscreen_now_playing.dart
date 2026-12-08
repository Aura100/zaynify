import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/models/zaynify_models.dart';
import '../../data/state/zaynify_app_state.dart';
import 'player_controller.dart';
import 'signal_path_popover.dart';
import 'video_surface_view.dart';

/// Full-viewport immersive Zaynify Now Playing & Cinema overlay.
class ZaynifyFullscreenNowPlaying extends StatefulWidget {
  final ZaynifyPlayerController player;
  final ZaynifyAppState appState;

  const ZaynifyFullscreenNowPlaying({
    super.key,
    required this.player,
    required this.appState,
  });

  @override
  State<ZaynifyFullscreenNowPlaying> createState() =>
      _ZaynifyFullscreenNowPlayingState();
}

class _ZaynifyFullscreenNowPlayingState extends State<ZaynifyFullscreenNowPlaying> {
  ZaynifySidePanelTab _activeTab = ZaynifySidePanelTab.lyrics;

  void _openMobilePanelSheet(
    BuildContext context,
    ZaynifySidePanelTab initialTab,
  ) {
    setState(() => _activeTab = initialTab);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.78),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return FractionallySizedBox(
              heightFactor: 0.76,
              child: Container(
                decoration: BoxDecoration(
                  color: ZaynifyColors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                  border: Border.all(color: ZaynifyColors.border),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: ZaynifyColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: _InlineTabSelector(
                              selected: _activeTab,
                              onSelect: (tab) {
                                setState(() => _activeTab = tab);
                                setSheetState(() {});
                              },
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: 'Close',
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: ZaynifyColors.textSecondary,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: ZaynifyColors.border),
                    Expanded(
                      child: _NowPlayingSideTabsContent(
                        tab: _activeTab,
                        player: widget.player,
                        appState: widget.appState,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.player, widget.appState]),
      builder: (context, _) {
        final player = widget.player;
        final appState = widget.appState;
        if (!player.isFullscreenOpen) {
          return const SizedBox.shrink();
        }

        final track = player.currentTrack;
        final video = player.activeVideo;
        final isVideoMode =
            player.mode == ZaynifyPlaybackMode.video && video != null;
        final accent = isVideoMode
            ? video.accentColor
            : (track?.accentColor ?? ZaynifyColors.cyan);

        return Material(
          color: ZaynifyColors.pureBlack,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.35, -0.55),
                radius: 1.35,
                colors: [
                  accent.withValues(alpha: 0.30),
                  accent.withValues(alpha: 0.10),
                  ZaynifyColors.background,
                  ZaynifyColors.pureBlack,
                ],
                stops: const [0.0, 0.35, 0.72, 1.0],
              ),
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 960;
                  final horizontalPad = isWide ? 36.0 : 20.0;

                  return Column(
                    children: [
                      // Top Bar
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPad - 6,
                          10,
                          horizontalPad,
                          8,
                        ),
                        child: _FullscreenTopBar(
                          player: player,
                          appState: appState,
                          maxWidth: constraints.maxWidth,
                        ),
                      ),

                      // Main Responsive Viewport
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPad,
                            6,
                            horizontalPad,
                            isWide ? 24 : 14,
                          ),
                          child: isWide
                              ? _buildWideLayout(
                                  context,
                                  constraints: constraints,
                                  track: track,
                                  video: video,
                                  isVideoMode: isVideoMode,
                                  accent: accent,
                                )
                              : _buildCompactLayout(
                                  context,
                                  constraints: constraints,
                                  track: track,
                                  video: video,
                                  isVideoMode: isVideoMode,
                                  accent: accent,
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWideLayout(
    BuildContext context, {
    required BoxConstraints constraints,
    required ZaynifyTrack? track,
    required ZaynifyVideo? video,
    required bool isVideoMode,
    required Color accent,
  }) {
    final player = widget.player;
    final appState = widget.appState;

    // Full-width Theater Mode on wide viewports when in video mode
    if (isVideoMode && player.isTheaterMode) {
      return Column(
        children: [
          Expanded(
            child: Center(
              child: ZaynifyVideoSurfaceView(
                player: player,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: _WideTransportDeck(
              player: player,
              appState: appState,
              track: track,
              video: video,
              isVideoMode: isVideoMode,
              compactVertical: true,
            ),
          ),
        ],
      );
    }

    // Standard Wide 2-Column Split
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left Column: Large Artwork or 16:9 Video + Metadata + Transport + Volume
        Expanded(
          flex: 6,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: isVideoMode
                      ? ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: ZaynifyVideoSurfaceView(
                            player: player,
                            borderRadius: BorderRadius.circular(16),
                          ),
                        )
                      : ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 430,
                            maxHeight: 430,
                          ),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    blurRadius: 36,
                                    offset: const Offset(0, 18),
                                  ),
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.20),
                                    blurRadius: 42,
                                  ),
                                ],
                              ),
                              child: ZaynifyArtwork(
                                imageUrl: track?.coverUrl ?? '',
                                borderRadius: 16,
                                accentColor: accent,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: _WideTransportDeck(
                  player: player,
                  appState: appState,
                  track: track,
                  video: video,
                  isVideoMode: isVideoMode,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 32),

        // Right Column: Inline 3-Tab Panel (Lyrics | Up Next Queue | Credits)
        Expanded(
          flex: 5,
          child: Container(
            decoration: BoxDecoration(
              color: ZaynifyColors.surface.withValues(alpha: 0.76),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.09),
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: _InlineTabSelector(
                    selected: _activeTab,
                    onSelect: (tab) => setState(() => _activeTab = tab),
                  ),
                ),
                const Divider(height: 1, color: ZaynifyColors.border),
                Expanded(
                  child: _NowPlayingSideTabsContent(
                    tab: _activeTab,
                    player: player,
                    appState: appState,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactLayout(
    BuildContext context, {
    required BoxConstraints constraints,
    required ZaynifyTrack? track,
    required ZaynifyVideo? video,
    required bool isVideoMode,
    required Color accent,
  }) {
    final player = widget.player;
    final appState = widget.appState;
    final title = isVideoMode ? video!.title : (track?.title ?? 'ZAYNIFY');
    final artist = isVideoMode
        ? video!.artistName
        : (track?.fullArtistLine ?? '');
    final artistId = isVideoMode ? video!.artistId : track?.artistId;
    final isFav = track != null && appState.isTrackFavorite(track.id);
    final shortViewport = constraints.maxHeight < 580;

    Widget heroMedia() {
      if (isVideoMode) {
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ZaynifyVideoSurfaceView(
            player: player,
            borderRadius: BorderRadius.circular(14),
          ),
        );
      }
      final maxArt = math.min(
        constraints.maxWidth - 16,
        shortViewport ? 200.0 : 350.0,
      );
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxArt.clamp(140.0, 380.0),
          maxHeight: maxArt.clamp(140.0, 380.0),
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.62),
                  blurRadius: 30,
                  offset: const Offset(0, 16),
                ),
                BoxShadow(
                  color: accent.withValues(alpha: 0.22),
                  blurRadius: 32,
                ),
              ],
            ),
            child: ZaynifyArtwork(
              imageUrl: track?.coverUrl ?? '',
              borderRadius: 16,
              accentColor: accent,
            ),
          ),
        ),
      );
    }

    final controlsColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title + Artist + Heart
        Row(
          children: [
            Expanded(
              child: Column(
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
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      if (track != null && track.explicit) ...[
                        const SizedBox(width: 8),
                        const ZaynifyExplicitBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: artistId != null
                        ? () {
                            player.closeFullscreen();
                            appState.openArtist(artistId);
                          }
                        : null,
                    child: Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ZaynifyColors.textSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: isFav ? 'Remove Favorite' : 'Add Favorite',
              onPressed: track != null
                  ? () => appState.toggleTrackFavorite(track.id)
                  : null,
              icon: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? ZaynifyColors.cyan : ZaynifyColors.textSecondary,
                size: 25,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Quality Badge + Signal Path spec pill
        Row(
          children: [
            ZaynifyQualityBadge(
              tier: player.effectiveQuality,
              onTap: () => showZaynifySignalPathModal(
                context,
                player: player,
                appState: appState,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () => showZaynifySignalPathModal(
                  context,
                  player: player,
                  appState: appState,
                ),
                child: Text(
                  track?.signalPathSpec ?? player.effectiveQuality.specSummary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ZaynifyColors.textTertiary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Seek Slider + Timestamps
        _FullscreenSeekSection(player: player, accent: accent),

        const SizedBox(height: 10),

        // Large Transport Controls
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _LargeModeButton(
              icon: Icons.shuffle_rounded,
              active: player.shuffleEnabled,
              onTap: player.toggleShuffle,
            ),
            IconButton(
              iconSize: 34,
              color: ZaynifyColors.textPrimary,
              onPressed: player.skipPrevious,
              icon: const Icon(Icons.skip_previous_rounded),
            ),
            GestureDetector(
              onTap: player.togglePlayPause,
              child: Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ZaynifyColors.textPrimary,
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.28),
                      blurRadius: 22,
                    ),
                  ],
                ),
                child: Icon(
                  player.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: ZaynifyColors.pureBlack,
                  size: 36,
                ),
              ),
            ),
            IconButton(
              iconSize: 34,
              color: ZaynifyColors.textPrimary,
              onPressed: player.skipNext,
              icon: const Icon(Icons.skip_next_rounded),
            ),
            _LargeModeButton(
              icon: player.repeatMode == ZaynifyRepeatMode.one
                  ? Icons.repeat_one_rounded
                  : Icons.repeat_rounded,
              active: player.repeatMode != ZaynifyRepeatMode.off,
              onTap: player.cycleRepeatMode,
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Bottom Action Row (Lyrics, Queue, Credits, Signal Path)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: ZaynifyColors.surfaceElevated.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ZaynifyColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BottomActionItem(
                icon: Icons.lyrics_outlined,
                label: 'Lyrics',
                onTap: () =>
                    _openMobilePanelSheet(context, ZaynifySidePanelTab.lyrics),
              ),
              _BottomActionItem(
                icon: Icons.queue_music_rounded,
                label: 'Queue',
                onTap: () =>
                    _openMobilePanelSheet(context, ZaynifySidePanelTab.queue),
              ),
              _BottomActionItem(
                icon: Icons.info_outline_rounded,
                label: 'Credits',
                onTap: () =>
                    _openMobilePanelSheet(context, ZaynifySidePanelTab.credits),
              ),
              _BottomActionItem(
                icon: Icons.graphic_eq_rounded,
                label: 'Signal Path',
                accentColor: player.effectiveQuality.accentColor,
                onTap: () => showZaynifySignalPathModal(
                  context,
                  player: player,
                  appState: appState,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (shortViewport) {
      return SingleChildScrollView(
        child: Column(
          children: [
            Center(child: heroMedia()),
            const SizedBox(height: 16),
            controlsColumn,
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(child: Center(child: heroMedia())),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: controlsColumn,
        ),
      ],
    );
  }
}

class _FullscreenTopBar extends StatelessWidget {
  final ZaynifyPlayerController player;
  final ZaynifyAppState appState;
  final double maxWidth;

  const _FullscreenTopBar({
    required this.player,
    required this.appState,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final showDeviceText = maxWidth >= 720;
    final canVideo = player.canSwitchToVideo;

    return Row(
      children: [
        // Minimize Chevron
        IconButton(
          tooltip: 'Minimize Now Playing',
          onPressed: player.closeFullscreen,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: ZaynifyColors.textPrimary,
            size: 30,
          ),
        ),
        if (maxWidth >= 680) ...[
          const SizedBox(width: 6),
          const ZaynifyLogoMark(size: 16, showWordmark: false),
        ],
        const Spacer(),

        // Centered Audio | Video Segmented Toggle Pill
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: ZaynifyColors.surfaceElevated.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: ZaynifyColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _topModeSegment(
                label: 'Audio',
                icon: Icons.music_note_rounded,
                selected: player.mode == ZaynifyPlaybackMode.audio,
                enabled: true,
                onTap: () => player.setPlaybackMode(ZaynifyPlaybackMode.audio),
              ),
              _topModeSegment(
                label: 'Video',
                icon: Icons.videocam_rounded,
                selected: player.mode == ZaynifyPlaybackMode.video,
                enabled: canVideo,
                onTap: canVideo
                    ? () => player.setPlaybackMode(ZaynifyPlaybackMode.video)
                    : null,
              ),
            ],
          ),
        ),

        const Spacer(),

        // Quality Badge + Output Device Label
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZaynifyQualityBadge(
              tier: player.effectiveQuality,
              compact: maxWidth < 460,
              onTap: () => showZaynifySignalPathModal(
                context,
                player: player,
                appState: appState,
              ),
            ),
            if (showDeviceText) ...[
              const SizedBox(width: 10),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => showZaynifySignalPathModal(
                    context,
                    player: player,
                    appState: appState,
                  ),
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: maxWidth >= 1100 ? 250 : 170,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: ZaynifyColors.surfaceElevated.withValues(
                        alpha: 0.85,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: ZaynifyColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.speaker_rounded,
                          size: 13,
                          color: ZaynifyColors.cyan,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            player.activeOutputDevice,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ZaynifyColors.textSecondary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _topModeSegment({
    required String label,
    required IconData icon,
    required bool selected,
    required bool enabled,
    required VoidCallback? onTap,
  }) {
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? ZaynifyColors.surfaceActive : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Opacity(
            opacity: enabled ? 1.0 : 0.38,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 14,
                  color:
                      selected ? ZaynifyColors.cyan : ZaynifyColors.textSecondary,
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? ZaynifyColors.textPrimary
                        : ZaynifyColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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

class _WideTransportDeck extends StatelessWidget {
  final ZaynifyPlayerController player;
  final ZaynifyAppState appState;
  final ZaynifyTrack? track;
  final ZaynifyVideo? video;
  final bool isVideoMode;
  final bool compactVertical;

  const _WideTransportDeck({
    required this.player,
    required this.appState,
    required this.track,
    required this.video,
    required this.isVideoMode,
    this.compactVertical = false,
  });

  @override
  Widget build(BuildContext context) {
    final title = isVideoMode ? video!.title : (track?.title ?? 'ZAYNIFY');
    final artist = isVideoMode
        ? video!.artistName
        : (track?.fullArtistLine ?? '');
    final artistId = isVideoMode ? video!.artistId : track?.artistId;
    final albumTitle = track?.albumTitle;
    final albumId = track?.albumId;
    final accent = isVideoMode
        ? video!.accentColor
        : (track?.accentColor ?? ZaynifyColors.cyan);
    final isFav = track != null && appState.isTrackFavorite(track!.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title + Artist + Favorite
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ZaynifyColors.textPrimary,
                            fontSize: compactVertical ? 20 : 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      if (track != null && track!.explicit) ...[
                        const SizedBox(width: 8),
                        const ZaynifyExplicitBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: MouseRegion(
                          cursor: artistId != null
                              ? SystemMouseCursors.click
                              : SystemMouseCursors.basic,
                          child: GestureDetector(
                            onTap: artistId != null
                                ? () {
                                    player.closeFullscreen();
                                    appState.openArtist(artistId);
                                  }
                                : null,
                            child: Text(
                              artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ZaynifyColors.textSecondary,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (albumTitle != null && albumTitle.isNotEmpty) ...[
                        const Text(
                          '  •  ',
                          style: TextStyle(
                            color: ZaynifyColors.textTertiary,
                            fontSize: 13,
                          ),
                        ),
                        Flexible(
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: albumId != null
                                  ? () {
                                      player.closeFullscreen();
                                      appState.openAlbum(albumId);
                                    }
                                  : null,
                              child: Text(
                                albumTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: ZaynifyColors.textTertiary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: isFav ? 'Remove Favorite' : 'Add Favorite',
              onPressed: track != null
                  ? () => appState.toggleTrackFavorite(track!.id)
                  : null,
              icon: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? ZaynifyColors.cyan : ZaynifyColors.textSecondary,
                size: 24,
              ),
            ),
          ],
        ),

        SizedBox(height: compactVertical ? 8 : 14),

        // Seek Row
        _FullscreenSeekSection(player: player, accent: accent),

        SizedBox(height: compactVertical ? 6 : 10),

        // Transport + Volume Row
        Row(
          children: [
            // Left spacer or theater toggle
            SizedBox(
              width: 130,
              child: isVideoMode
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: player.toggleTheaterMode,
                        icon: Icon(
                          player.isTheaterMode
                              ? Icons.width_normal_rounded
                              : Icons.width_wide_rounded,
                          size: 17,
                          color: player.isTheaterMode
                              ? ZaynifyColors.cyan
                              : ZaynifyColors.textSecondary,
                        ),
                        label: Text(
                          player.isTheaterMode ? 'Split View' : 'Theater',
                          style: TextStyle(
                            color: player.isTheaterMode
                                ? ZaynifyColors.cyan
                                : ZaynifyColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const Spacer(),
            // Center Transport
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LargeModeButton(
                  icon: Icons.shuffle_rounded,
                  active: player.shuffleEnabled,
                  onTap: player.toggleShuffle,
                ),
                const SizedBox(width: 12),
                IconButton(
                  iconSize: 30,
                  color: ZaynifyColors.textPrimary,
                  onPressed: player.skipPrevious,
                  icon: const Icon(Icons.skip_previous_rounded),
                ),
                const SizedBox(width: 10),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: player.togglePlayPause,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ZaynifyColors.textPrimary,
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.28),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                      child: Icon(
                        player.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: ZaynifyColors.pureBlack,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  iconSize: 30,
                  color: ZaynifyColors.textPrimary,
                  onPressed: player.skipNext,
                  icon: const Icon(Icons.skip_next_rounded),
                ),
                const SizedBox(width: 12),
                _LargeModeButton(
                  icon: player.repeatMode == ZaynifyRepeatMode.one
                      ? Icons.repeat_one_rounded
                      : Icons.repeat_rounded,
                  active: player.repeatMode != ZaynifyRepeatMode.off,
                  onTap: player.cycleRepeatMode,
                ),
              ],
            ),
            const Spacer(),
            // Volume Controls
            SizedBox(
              width: 130,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: player.toggleMute,
                    child: Icon(
                      player.isMuted || player.volume <= 0.01
                          ? Icons.volume_off_rounded
                          : (player.volume < 0.45
                              ? Icons.volume_down_rounded
                              : Icons.volume_up_rounded),
                      color: ZaynifyColors.textSecondary,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        activeTrackColor: ZaynifyColors.textPrimary,
                        inactiveTrackColor: ZaynifyColors.surfaceActive,
                        thumbColor: ZaynifyColors.textPrimary,
                        overlayColor: Colors.white.withValues(alpha: 0.12),
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 4.5,
                        ),
                        overlayShape: const RoundSliderOverlayShape(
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
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FullscreenSeekSection extends StatelessWidget {
  final ZaynifyPlayerController player;
  final Color accent;

  const _FullscreenSeekSection({
    required this.player,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final barAccent =
        accent == ZaynifyColors.pureBlack ? ZaynifyColors.cyan : accent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: ZaynifyColors.textPrimary,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.16),
            thumbColor: barAccent,
            overlayColor: barAccent.withValues(alpha: 0.18),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
          ),
          child: Slider(
            value: player.progress,
            onChanged: (v) {
              final targetMs = (v * player.duration.inMilliseconds).round();
              player.seek(Duration(milliseconds: targetMs));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ZaynifyFormatters.duration(player.position),
                style: const TextStyle(
                  color: ZaynifyColors.textSecondary,
                  fontSize: 11.5,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                ZaynifyFormatters.duration(player.duration),
                style: const TextStyle(
                  color: ZaynifyColors.textSecondary,
                  fontSize: 11.5,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InlineTabSelector extends StatelessWidget {
  final ZaynifySidePanelTab selected;
  final ValueChanged<ZaynifySidePanelTab> onSelect;

  const _InlineTabSelector({
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const items = [
      (ZaynifySidePanelTab.lyrics, 'Lyrics', Icons.lyrics_outlined),
      (ZaynifySidePanelTab.queue, 'Up Next Queue', Icons.queue_music_rounded),
      (ZaynifySidePanelTab.credits, 'Credits', Icons.info_outline_rounded),
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: ZaynifyColors.background,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: ZaynifyColors.border),
      ),
      child: Row(
        children: items.map((entry) {
          final isSelected = selected == entry.$1;
          return Expanded(
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => onSelect(entry.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ZaynifyColors.surfaceActive
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        entry.$3,
                        size: 14,
                        color: isSelected
                            ? ZaynifyColors.cyan
                            : ZaynifyColors.textSecondary,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          entry.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isSelected
                                ? ZaynifyColors.textPrimary
                                : ZaynifyColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NowPlayingSideTabsContent extends StatelessWidget {
  final ZaynifySidePanelTab tab;
  final ZaynifyPlayerController player;
  final ZaynifyAppState appState;

  const _NowPlayingSideTabsContent({
    required this.tab,
    required this.player,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    return switch (tab) {
      ZaynifySidePanelTab.lyrics => _buildLyricsTab(),
      ZaynifySidePanelTab.queue => _buildQueueTab(),
      ZaynifySidePanelTab.credits => _buildCreditsTab(),
    };
  }

  Widget _buildLyricsTab() {
    final track = player.currentTrack;
    final lyrics = track?.lyrics ?? const <LyricLine>[];
    if (lyrics.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lyrics_outlined,
                color: ZaynifyColors.textTertiary,
                size: 36,
              ),
              SizedBox(height: 10),
              Text(
                'Instrumental or time-synced lyrics unavailable for this selection.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ZaynifyColors.textSecondary,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final activeIdx = player.activeLyricIndex;
    final accent = track?.accentColor ?? ZaynifyColors.cyan;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      itemCount: lyrics.length,
      itemBuilder: (context, index) {
        final line = lyrics[index];
        final isActive = index == activeIdx;
        final isPast = index < activeIdx;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => player.seek(line.timestamp),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? accent.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        line.text,
                        style: TextStyle(
                          color: isActive
                              ? ZaynifyColors.textPrimary
                              : (isPast
                                  ? ZaynifyColors.textTertiary
                                  : ZaynifyColors.textSecondary),
                          fontSize: isActive ? 21 : 17,
                          fontWeight:
                              isActive ? FontWeight.w800 : FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        ZaynifyFormatters.duration(line.timestamp),
                        style: TextStyle(
                          color: isActive
                              ? ZaynifyColors.cyan
                              : ZaynifyColors.textTertiary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQueueTab() {
    final queue = player.queue;
    final activeIdx = player.currentIndex;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 14, 8),
          child: Row(
            children: [
              Text(
                '${queue.length} TRACKS IN QUEUE',
                style: const TextStyle(
                  color: ZaynifyColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const Spacer(),
              if (queue.length > activeIdx + 1)
                TextButton(
                  onPressed: player.clearUpcomingQueue,
                  child: const Text(
                    'Clear Upcoming',
                    style: TextStyle(
                      color: ZaynifyColors.cyan,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
            itemCount: queue.length,
            itemBuilder: (context, index) {
              final item = queue[index];
              final isCurrent = index == activeIdx;

              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => player.playTrack(item),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? ZaynifyColors.surfaceElevated
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: isCurrent
                            ? Border.all(
                                color: ZaynifyColors.cyan.withValues(alpha: 0.35),
                              )
                            : null,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 22,
                            child: isCurrent
                                ? Center(
                                    child: ZaynifyEqualizerBars(
                                      isPlaying: player.isPlaying,
                                      size: 13,
                                    ),
                                  )
                                : Text(
                                    '${index + 1}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: ZaynifyColors.textTertiary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 8),
                          ZaynifyArtwork(
                            imageUrl: item.coverUrl,
                            width: 40,
                            height: 40,
                            borderRadius: 6,
                            accentColor: item.accentColor,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isCurrent
                                        ? ZaynifyColors.cyan
                                        : ZaynifyColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.artistName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: ZaynifyColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ZaynifyQualityBadge(tier: item.quality, compact: true),
                          const SizedBox(width: 8),
                          Text(
                            ZaynifyFormatters.duration(item.duration),
                            style: const TextStyle(
                              color: ZaynifyColors.textTertiary,
                              fontSize: 11.5,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          if (!isCurrent && queue.length > 1)
                            IconButton(
                              tooltip: 'Remove from Queue',
                              onPressed: () => player.removeFromQueueAt(index),
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: ZaynifyColors.textTertiary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCreditsTab() {
    final track = player.currentTrack;
    if (track == null) {
      return const Center(
        child: Text(
          'No active track selected.',
          style: TextStyle(color: ZaynifyColors.textSecondary),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Technical Audio Specs Card
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: ZaynifyColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ZaynifyColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'MASTER AUDIO METADATA',
                    style: TextStyle(
                      color: ZaynifyColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const Spacer(),
                  ZaynifyQualityBadge(tier: track.quality),
                ],
              ),
              const SizedBox(height: 12),
              _creditRow('Album', track.albumTitle),
              _creditRow('Signal Spec', track.signalPathSpec),
              _creditRow('Tempo & Key', '${track.bpm} BPM • ${track.musicalKey}'),
              _creditRow(
                'Global Streams',
                ZaynifyFormatters.compactNumber(track.playCount),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'STUDIO CREDITS & PERSONNEL',
          style: TextStyle(
            color: ZaynifyColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 10),
        if (track.credits.isEmpty)
          _creditTile('Primary Artist', track.fullArtistLine)
        else
          ...track.credits.map((c) => _creditTile(c.role, c.name)),
      ],
    );
  }

  Widget _creditRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Text(
              label,
              style: const TextStyle(
                color: ZaynifyColors.textTertiary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ZaynifyColors.textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _creditTile(String role, String name) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: ZaynifyColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ZaynifyColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  role.toUpperCase(),
                  style: const TextStyle(
                    color: ZaynifyColors.textTertiary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  name,
                  style: const TextStyle(
                    color: ZaynifyColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.verified_rounded,
            size: 16,
            color: ZaynifyColors.cyanMuted,
          ),
        ],
      ),
    );
  }
}

class _LargeModeButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _LargeModeButton({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: active ? ZaynifyColors.cyan : ZaynifyColors.textSecondary,
              ),
              if (active)
                Positioned(
                  bottom: 3,
                  child: Container(
                    width: 4.5,
                    height: 4.5,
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
    );
  }
}

class _BottomActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? accentColor;
  final VoidCallback onTap;

  const _BottomActionItem({
    required this.icon,
    required this.label,
    this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? ZaynifyColors.textSecondary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
