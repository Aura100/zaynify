import 'package:material_ui/material_ui.dart';

import '../../core/theme/zaynify_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/models/zaynify_models.dart';
import '../../data/state/zaynify_app_state.dart';
import '../player/player_controller.dart';

/// Docked desktop right drawer or mobile/tablet bottom-sheet side panel
/// providing real-time Queue management, time-synced Lyrics, and Studio Credits.
class ZaynifySidePanel extends StatelessWidget {
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;
  final VoidCallback? onClose;

  const ZaynifySidePanel({
    super.key,
    required this.appState,
    required this.player,
    this.onClose,
  });

  void _selectTab(ZaynifySidePanelTab tab) {
    if (!appState.isSidePanelOpen || appState.sidePanelTab != tab) {
      appState.toggleSidePanel(tab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, player]),
      builder: (context, _) {
        final activeTab = appState.sidePanelTab;
        return Material(
          color: ZaynifyColors.surface,
          child: Container(
            decoration: const BoxDecoration(
              color: ZaynifyColors.surface,
              border: Border(
                left: BorderSide(color: ZaynifyColors.border, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SidePanelHeader(
                    activeTab: activeTab,
                    onSelectTab: _selectTab,
                    onClose: onClose ?? appState.closeSidePanel,
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: ZaynifyColors.borderSubtle,
                  ),
                  Expanded(
                    child: switch (activeTab) {
                      ZaynifySidePanelTab.queue => _QueueTabView(
                          appState: appState,
                          player: player,
                        ),
                      ZaynifySidePanelTab.lyrics => _LyricsTabView(
                          appState: appState,
                          player: player,
                        ),
                      ZaynifySidePanelTab.credits => _CreditsTabView(
                          appState: appState,
                          player: player,
                        ),
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SidePanelHeader extends StatelessWidget {
  final ZaynifySidePanelTab activeTab;
  final ValueChanged<ZaynifySidePanelTab> onSelectTab;
  final VoidCallback onClose;

  const _SidePanelHeader({
    required this.activeTab,
    required this.onSelectTab,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: ZaynifyColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ZaynifyColors.border, width: 0.8),
              ),
              child: Row(
                children: [
                  _TabSegmentButton(
                    label: 'Queue',
                    selected: activeTab == ZaynifySidePanelTab.queue,
                    onTap: () => onSelectTab(ZaynifySidePanelTab.queue),
                  ),
                  _TabSegmentButton(
                    label: 'Lyrics',
                    selected: activeTab == ZaynifySidePanelTab.lyrics,
                    onTap: () => onSelectTab(ZaynifySidePanelTab.lyrics),
                  ),
                  _TabSegmentButton(
                    label: 'Credits',
                    selected: activeTab == ZaynifySidePanelTab.credits,
                    onTap: () => onSelectTab(ZaynifySidePanelTab.credits),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Close panel',
            onPressed: onClose,
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.close_rounded,
              size: 20,
              color: ZaynifyColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabSegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabSegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
            decoration: BoxDecoration(
              color: selected ? ZaynifyColors.surfaceActive : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected
                    ? ZaynifyColors.textPrimary
                    : ZaynifyColors.textSecondary,
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QueueTabView extends StatelessWidget {
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const _QueueTabView({
    required this.appState,
    required this.player,
  });

  @override
  Widget build(BuildContext context) {
    final current = player.currentTrack;
    final queue = player.queue;
    final currentIdx = player.currentIndex;

    if (current == null || queue.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Nothing queued right now.',
            textAlign: TextAlign.center,
            style: TextStyle(color: ZaynifyColors.textSecondary, fontSize: 13.5),
          ),
        ),
      );
    }

    final upcomingIndices = <int>[
      for (int i = currentIdx + 1; i < queue.length; i++) i,
    ];
    final earlierIndices = <int>[
      for (int i = 0; i < currentIdx; i++) i,
    ];

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NOW PLAYING',
                  style: TextStyle(
                    color: ZaynifyColors.textTertiary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                _NowPlayingQueueCard(
                  track: current,
                  isPlaying: player.isPlaying,
                  effectiveQuality: player.effectiveQuality,
                  onTapPlayPause: player.togglePlayPause,
                  onTapArtist: () => appState.openArtist(current.artistId),
                  onTapAlbum: () => appState.openAlbum(current.albumId),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Flexible(
                            child: Text(
                              'NEXT UP',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ZaynifyColors.textTertiary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: ZaynifyColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${upcomingIndices.length}',
                              style: const TextStyle(
                                color: ZaynifyColors.textSecondary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: upcomingIndices.isEmpty
                          ? null
                          : player.clearUpcomingQueue,
                      style: TextButton.styleFrom(
                        foregroundColor: ZaynifyColors.cyan,
                        disabledForegroundColor: ZaynifyColors.textTertiary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Clear',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (upcomingIndices.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ZaynifyColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: ZaynifyColors.borderSubtle),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.queue_music_rounded,
                      color: ZaynifyColors.textTertiary,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No upcoming tracks in queue. Add tracks from any album, playlist, or collection.',
                        style: TextStyle(
                          color: ZaynifyColors.textSecondary,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: upcomingIndices.length,
            itemBuilder: (context, idx) {
              final queueIndex = upcomingIndices[idx];
              final track = queue[queueIndex];
              final canMoveUp = queueIndex > currentIdx + 1;
              final canMoveDown = queueIndex < queue.length - 1;
              return _QueuedTrackTile(
                track: track,
                canMoveUp: canMoveUp,
                canMoveDown: canMoveDown,
                canRemove: queue.length > 1,
                onPlay: () => player.playTrack(track),
                onMoveUp: () =>
                    player.reorderQueue(queueIndex, queueIndex - 1),
                onMoveDown: () =>
                    player.reorderQueue(queueIndex, queueIndex + 2),
                onRemove: () => player.removeFromQueueAt(queueIndex),
              );
            },
          ),
        if (earlierIndices.isNotEmpty) ...[
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(14, 16, 14, 6),
            sliver: SliverToBoxAdapter(
              child: Text(
                'EARLIER IN QUEUE',
                style: TextStyle(
                  color: ZaynifyColors.textTertiary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: earlierIndices.length,
            itemBuilder: (context, idx) {
              final queueIndex = earlierIndices[idx];
              final track = queue[queueIndex];
              return _QueuedTrackTile(
                track: track,
                muted: true,
                canMoveUp: queueIndex > 0,
                canMoveDown: queueIndex < currentIdx - 1,
                canRemove: queue.length > 1,
                onPlay: () => player.playTrack(track),
                onMoveUp: () =>
                    player.reorderQueue(queueIndex, queueIndex - 1),
                onMoveDown: () =>
                    player.reorderQueue(queueIndex, queueIndex + 2),
                onRemove: () => player.removeFromQueueAt(queueIndex),
              );
            },
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _NowPlayingQueueCard extends StatelessWidget {
  final ZaynifyTrack track;
  final bool isPlaying;
  final AudioQualityTier effectiveQuality;
  final VoidCallback onTapPlayPause;
  final VoidCallback onTapArtist;
  final VoidCallback onTapAlbum;

  const _NowPlayingQueueCard({
    required this.track,
    required this.isPlaying,
    required this.effectiveQuality,
    required this.onTapPlayPause,
    required this.onTapArtist,
    required this.onTapAlbum,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: ZaynifyColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ZaynifyColors.cyan.withValues(alpha: 0.32),
          width: 0.9,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onTapPlayPause,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ZaynifyArtwork(
                  imageUrl: track.coverUrl,
                  width: 52,
                  height: 52,
                  borderRadius: 6,
                  accentColor: track.accentColor,
                ),
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: ZaynifyEqualizerBars(
                    isPlaying: isPlaying,
                    color: ZaynifyColors.cyan,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: GestureDetector(
                        onTap: onTapAlbum,
                        child: Text(
                          track.title.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ZaynifyColors.cyan,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    if (track.explicit) ...[
                      const SizedBox(width: 6),
                      const ZaynifyExplicitBadge(),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                GestureDetector(
                  onTap: onTapArtist,
                  child: Text(
                    track.fullArtistLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ZaynifyColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ZaynifyQualityBadge(tier: effectiveQuality, compact: true),
                    Text(
                      ZaynifyFormatters.duration(track.duration),
                      style: const TextStyle(
                        color: ZaynifyColors.textTertiary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QueuedTrackTile extends StatelessWidget {
  final ZaynifyTrack track;
  final bool muted;
  final bool canMoveUp;
  final bool canMoveDown;
  final bool canRemove;
  final VoidCallback onPlay;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onRemove;

  const _QueuedTrackTile({
    required this.track,
    this.muted = false,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.canRemove,
    required this.onPlay,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPlay,
      hoverColor: ZaynifyColors.surfaceHover,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: Row(
          children: [
            Opacity(
              opacity: muted ? 0.65 : 1.0,
              child: ZaynifyArtwork(
                imageUrl: track.coverUrl,
                width: 40,
                height: 40,
                borderRadius: 5,
                accentColor: track.accentColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          track.title.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: muted
                                ? ZaynifyColors.textSecondary
                                : ZaynifyColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (track.explicit) ...[
                        const SizedBox(width: 5),
                        const ZaynifyExplicitBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    track.fullArtistLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ZaynifyColors.textTertiary,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            _CompactQueueActionButton(
              icon: Icons.keyboard_arrow_up_rounded,
              tooltip: 'Move up',
              onPressed: canMoveUp ? onMoveUp : null,
            ),
            _CompactQueueActionButton(
              icon: Icons.keyboard_arrow_down_rounded,
              tooltip: 'Move down',
              onPressed: canMoveDown ? onMoveDown : null,
            ),
            _CompactQueueActionButton(
              icon: Icons.close_rounded,
              tooltip: 'Remove from queue',
              onPressed: canRemove ? onRemove : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactQueueActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _CompactQueueActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      height: 26,
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: 16,
          color: onPressed == null
              ? ZaynifyColors.textTertiary.withValues(alpha: 0.35)
              : ZaynifyColors.textSecondary,
        ),
      ),
    );
  }
}

class _LyricsTabView extends StatelessWidget {
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const _LyricsTabView({
    required this.appState,
    required this.player,
  });

  bool _isInstrumental(ZaynifyTrack track) {
    if (track.lyrics.isEmpty) return true;
    if (track.lyrics.length == 1 &&
        track.lyrics.first.text.toLowerCase().contains('instrumental')) {
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final track = player.currentTrack;
    if (track == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Play a track to view time-synced lyrics.',
            textAlign: TextAlign.center,
            style: TextStyle(color: ZaynifyColors.textSecondary, fontSize: 13.5),
          ),
        ),
      );
    }

    final instrumental = _isInstrumental(track);
    final activeIdx = player.activeLyricIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                track.accentColor.withValues(alpha: 0.16),
                ZaynifyColors.surface,
              ],
            ),
            border: const Border(
              bottom: BorderSide(color: ZaynifyColors.borderSubtle),
            ),
          ),
          child: Row(
            children: [
              ZaynifyArtwork(
                imageUrl: track.coverUrl,
                width: 42,
                height: 42,
                borderRadius: 6,
                accentColor: track.accentColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ZaynifyColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    GestureDetector(
                      onTap: () => appState.openArtist(track.artistId),
                      child: Text(
                        track.fullArtistLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ZaynifyColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: ZaynifyColors.background.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: ZaynifyColors.border),
                ),
                child: Text(
                  ZaynifyFormatters.duration(player.position),
                  style: const TextStyle(
                    color: ZaynifyColors.cyan,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: instrumental
              ? _InstrumentalIndicatorView(
                  track: track,
                  isPlaying: player.isPlaying,
                  onTapSeekStart: () => player.seek(Duration.zero),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
                  itemCount: track.lyrics.length + 1,
                  itemBuilder: (context, index) {
                    if (index == track.lyrics.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Text(
                          'Tap any lyric line to jump playback • Synced by Zaynify Studio',
                          style: TextStyle(
                            color: ZaynifyColors.textTertiary
                                .withValues(alpha: 0.85),
                            fontSize: 11,
                          ),
                        ),
                      );
                    }
                    final line = track.lyrics[index];
                    final isActive = index == activeIdx;
                    final isPast = index < activeIdx;

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => player.seek(line.timestamp),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? ZaynifyColors.cyan.withValues(alpha: 0.09)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: isActive
                                  ? Border.all(
                                      color: ZaynifyColors.cyan
                                          .withValues(alpha: 0.35),
                                      width: 0.9,
                                    )
                                  : null,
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
                                          : isPast
                                              ? ZaynifyColors.textTertiary
                                              : ZaynifyColors.textSecondary
                                                  .withValues(alpha: 0.78),
                                      fontSize: isActive ? 20 : 15.5,
                                      fontWeight: isActive
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      height: 1.35,
                                      shadows: isActive
                                          ? [
                                              Shadow(
                                                color: ZaynifyColors.cyan
                                                    .withValues(alpha: 0.55),
                                                blurRadius: 16,
                                              ),
                                            ]
                                          : null,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text(
                                    ZaynifyFormatters.duration(line.timestamp),
                                    style: TextStyle(
                                      color: isActive
                                          ? ZaynifyColors.cyan
                                          : ZaynifyColors.textTertiary
                                              .withValues(alpha: 0.7),
                                      fontSize: 10.5,
                                      fontWeight: isActive
                                          ? FontWeight.w700
                                          : FontWeight.w500,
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
                ),
        ),
      ],
    );
  }
}

class _InstrumentalIndicatorView extends StatelessWidget {
  final ZaynifyTrack track;
  final bool isPlaying;
  final VoidCallback onTapSeekStart;

  const _InstrumentalIndicatorView({
    required this.track,
    required this.isPlaying,
    required this.onTapSeekStart,
  });

  @override
  Widget build(BuildContext context) {
    final noteLine = track.lyrics.isNotEmpty
        ? track.lyrics.first.text
        : '♪ Instrumental Studio Recording ♪';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: GestureDetector(
          onTap: onTapSeekStart,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: ZaynifyColors.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: ZaynifyColors.cyan.withValues(alpha: 0.28),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ZaynifyColors.cyan.withValues(alpha: 0.12),
                  ),
                  alignment: Alignment.center,
                  child: ZaynifyEqualizerBars(
                    isPlaying: isPlaying,
                    color: ZaynifyColors.cyan,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'INSTRUMENTAL',
                  style: TextStyle(
                    color: ZaynifyColors.cyan,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  noteLine,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ZaynifyColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                    shadows: [
                      Shadow(
                        color: ZaynifyColors.cyan.withValues(alpha: 0.45),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'This track has no vocal lyrics. Enjoy the uncompressed ${track.quality.specSummary} soundstage.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ZaynifyColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.4,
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

class _CreditsTabView extends StatelessWidget {
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const _CreditsTabView({
    required this.appState,
    required this.player,
  });

  @override
  Widget build(BuildContext context) {
    final track = player.currentTrack;
    if (track == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Select a track to inspect studio credits & signal path.',
            textAlign: TextAlign.center,
            style: TextStyle(color: ZaynifyColors.textSecondary, fontSize: 13.5),
          ),
        ),
      );
    }

    final album = appState.getAlbumById(track.albumId);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
      children: [
        // Track & Album Header Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ZaynifyColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ZaynifyColors.border),
          ),
          child: Row(
            children: [
              ZaynifyArtwork(
                imageUrl: track.coverUrl,
                width: 58,
                height: 58,
                borderRadius: 7,
                accentColor: track.accentColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ZaynifyColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => appState.openArtist(track.artistId),
                        child: Text(
                          track.fullArtistLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ZaynifyColors.cyan,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => appState.openAlbum(track.albumId),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.album_rounded,
                              size: 13,
                              color: ZaynifyColors.textTertiary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                track.albumTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: ZaynifyColors.textSecondary,
                                  fontSize: 12,
                                  decoration: TextDecoration.underline,
                                  decorationColor: ZaynifyColors.textTertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Studio Production Credits Card
        const Text(
          'STUDIO PRODUCTION CREDITS',
          style: TextStyle(
            color: ZaynifyColors.textTertiary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: ZaynifyColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ZaynifyColors.border),
          ),
          child: Column(
            children: [
              if (track.credits.isEmpty)
                _CreditItemRow(
                  role: 'Primary Artist',
                  contributor: track.artistName,
                  isLast: true,
                )
              else
                for (int i = 0; i < track.credits.length; i++)
                  _CreditItemRow(
                    role: track.credits[i].role,
                    contributor: track.credits[i].name,
                    isLast: i == track.credits.length - 1,
                  ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Release & Musical Metadata
        const Text(
          'RELEASE & MUSICAL METADATA',
          style: TextStyle(
            color: ZaynifyColors.textTertiary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ZaynifyColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ZaynifyColors.border),
          ),
          child: Column(
            children: [
              _MetadataKvRow(
                label: 'Album',
                value: track.albumTitle,
                isLink: true,
                onTap: () => appState.openAlbum(track.albumId),
              ),
              const SizedBox(height: 10),
              _MetadataKvRow(
                label: 'Release Info',
                value: album != null
                    ? '${album.releaseYear} • ${album.releaseType} • Track #${track.trackNumber}'
                    : '2026 • Track #${track.trackNumber}',
              ),
              const SizedBox(height: 10),
              _MetadataKvRow(
                label: 'Duration',
                value: ZaynifyFormatters.duration(track.duration),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MetricStatChip(
                      label: 'TEMPO',
                      value: '${track.bpm} BPM',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricStatChip(
                      label: 'MUSICAL KEY',
                      value: track.musicalKey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Audiophile Signal Path Box
        const Text(
          'AUDIOPHILE SIGNAL PATH',
          style: TextStyle(
            color: ZaynifyColors.textTertiary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                track.quality.accentColor.withValues(alpha: 0.14),
                ZaynifyColors.surfaceElevated,
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: track.quality.accentColor.withValues(alpha: 0.4),
              width: 0.9,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ZaynifyQualityBadge(tier: track.quality),
                  Text(
                    track.quality.bitrateDetail,
                    style: TextStyle(
                      color: track.quality.accentColor,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                track.signalPathSpec,
                style: const TextStyle(
                  color: ZaynifyColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.graphic_eq_rounded,
                    size: 15,
                    color: track.quality.accentColor,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Output: ${player.activeOutputDevice}',
                      style: const TextStyle(
                        color: ZaynifyColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CreditItemRow extends StatelessWidget {
  final String role;
  final String contributor;
  final bool isLast;

  const _CreditItemRow({
    required this.role,
    required this.contributor,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: ZaynifyColors.borderSubtle),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              role,
              style: const TextStyle(
                color: ZaynifyColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Text(
              contributor,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: ZaynifyColors.textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetadataKvRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLink;
  final VoidCallback? onTap;

  const _MetadataKvRow({
    required this.label,
    required this.value,
    this.isLink = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final valueText = Text(
      value,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
      style: TextStyle(
        color: isLink ? ZaynifyColors.cyan : ZaynifyColors.textPrimary,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
    );

    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: ZaynifyColors.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: onTap != null
              ? MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(onTap: onTap, child: valueText),
                )
              : valueText,
        ),
      ],
    );
  }
}

class _MetricStatChip extends StatelessWidget {
  final String label;
  final String value;

  const _MetricStatChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: ZaynifyColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ZaynifyColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ZaynifyColors.textTertiary,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ZaynifyColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
