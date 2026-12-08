import 'package:material_ui/material_ui.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/theme/tidal_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/tidal_artwork.dart';
import '../../core/widgets/tidal_badges.dart';
import '../../data/models/tidal_models.dart';
import '../../data/state/tidal_app_state.dart';
import '../player/player_controller.dart';

/// Displays an adaptive dialog (desktop/tablet) or modal bottom sheet (compact)
/// allowing the listener to add [track] to any user playlist or create a new
/// playlist inline with [track] pre-added.
Future<void> showAddToPlaylistModal(
  BuildContext context, {
  required TidalAppState appState,
  required TidalTrack track,
}) async {
  final isCompact = TidalBreakpoints.isCompact(context);
  if (isCompact) {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TidalColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: TidalColors.border),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: _AddToPlaylistSheet(appState: appState, track: track),
      ),
    );
  } else {
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: TidalColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: TidalColors.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440, maxHeight: 540),
          child: _AddToPlaylistSheet(appState: appState, track: track),
        ),
      ),
    );
  }
}

class _AddToPlaylistSheet extends StatefulWidget {
  final TidalAppState appState;
  final TidalTrack track;

  const _AddToPlaylistSheet({
    required this.appState,
    required this.track,
  });

  @override
  State<_AddToPlaylistSheet> createState() => _AddToPlaylistSheetState();
}

class _AddToPlaylistSheetState extends State<_AddToPlaylistSheet> {
  final TextEditingController _titleController = TextEditingController();
  bool _showCreator = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _createAndAdd() {
    final rawTitle = _titleController.text.trim();
    final created = widget.appState.createPlaylist(
      title: rawTitle.isEmpty
          ? '${widget.track.title} Mix'
          : rawTitle,
      initialTrackIds: [widget.track.id],
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text('Added "${widget.track.title}" to ${created.title}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final playlists = widget.appState.userPlaylists;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TidalArtwork(
                      imageUrl: widget.track.coverUrl,
                      width: 44,
                      height: 44,
                      borderRadius: 6,
                      accentColor: widget.track.accentColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ADD TO PLAYLIST',
                            style: TextStyle(
                              color: TidalColors.cyan,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: TidalColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            widget.track.fullArtistLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: TidalColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: TidalColors.textSecondary,
                        size: 20,
                      ),
                      tooltip: 'Close',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (!_showCreator)
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => _showCreator = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: TidalColors.cyanSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: TidalColors.cyan.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.add_circle_outline_rounded,
                            color: TidalColors.cyan,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'New Playlist',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: TidalColors.cyan,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: TidalColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: TidalColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _titleController,
                          autofocus: true,
                          style: const TextStyle(
                            color: TidalColors.textPrimary,
                            fontSize: 14,
                          ),
                          onSubmitted: (_) => _createAndAdd(),
                          decoration: InputDecoration(
                            hintText: 'Playlist title...',
                            hintStyle: const TextStyle(
                              color: TidalColors.textTertiary,
                            ),
                            isDense: true,
                            filled: true,
                            fillColor: TidalColors.surfaceElevated,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: TidalColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: TidalColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: TidalColors.cyan,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  setState(() => _showCreator = false),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  color: TidalColors.textSecondary,
                                ),
                              ),
                            ),
                            FilledButton.icon(
                              onPressed: _createAndAdd,
                              style: FilledButton.styleFrom(
                                backgroundColor: TidalColors.cyan,
                                foregroundColor: TidalColors.pureBlack,
                              ),
                              icon: const Icon(Icons.check_rounded, size: 17),
                              label: const Text(
                                'Create & Add',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: TidalColors.border),
                const SizedBox(height: 10),
                if (playlists.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'No custom playlists yet. Create your first one above.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: TidalColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: playlists.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        final pl = playlists[index];
                        final alreadyIn =
                            pl.trackIds.contains(widget.track.id);
                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            if (!alreadyIn) {
                              widget.appState.addTrackToPlaylist(
                                pl.id,
                                widget.track.id,
                              );
                            }
                            Navigator.of(context).pop();
                            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                              SnackBar(
                                content: Text(
                                  alreadyIn
                                      ? '"${widget.track.title}" is already in ${pl.title}'
                                      : 'Added "${widget.track.title}" to ${pl.title}',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                TidalArtwork(
                                  imageUrl: pl.coverUrl,
                                  width: 40,
                                  height: 40,
                                  borderRadius: 6,
                                  accentColor: pl.accentColor,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        pl.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: TidalColors.textPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${pl.trackIds.length} tracks',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: TidalColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  alreadyIn
                                      ? Icons.check_circle_rounded
                                      : Icons.add_rounded,
                                  color: alreadyIn
                                      ? TidalColors.cyan
                                      : TidalColors.textSecondary,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

enum _TrackMenuAction {
  playNow,
  playNext,
  addToQueue,
  watchVideo,
  addToPlaylist,
  removeFromPlaylist,
  goToArtist,
  goToAlbum,
}

/// Authentic responsive TIDAL track row supporting hover states, active
/// equalizer animation, direct music video launch, adaptive columns, favorite
/// toggle, and context menu actions across 320px–2560px viewports.
class TidalTrackRow extends StatefulWidget {
  final TidalTrack track;
  final List<TidalTrack> contextQueue;
  final TidalAppState appState;
  final TidalPlayerController player;
  final int? displayIndex;
  final bool showAlbumColumn;
  final bool showCover;
  final String? removableFromPlaylistId;

  const TidalTrackRow({
    super.key,
    required this.track,
    required this.contextQueue,
    required this.appState,
    required this.player,
    this.displayIndex,
    this.showAlbumColumn = true,
    this.showCover = true,
    this.removableFromPlaylistId,
  });

  @override
  State<TidalTrackRow> createState() => _TidalTrackRowState();
}

class _TidalTrackRowState extends State<TidalTrackRow> {
  bool _hovered = false;
  bool _artistHovered = false;
  bool _albumHovered = false;

  void _handleRowPlayTap() {
    final isCurrent = widget.player.currentTrack?.id == widget.track.id;
    if (isCurrent) {
      widget.player.togglePlayPause();
    } else {
      widget.appState.recordRecentTrack(widget.track.id);
      widget.player.playTrack(
        widget.track,
        contextQueue: widget.contextQueue,
      );
    }
  }

  void _launchTrackVideo() {
    widget.appState.recordRecentTrack(widget.track.id);
    widget.player.playTrack(
      widget.track,
      contextQueue: widget.contextQueue,
      openVideoMode: true,
    );
    widget.player.openFullscreen(videoMode: true);
  }

  void _handleMenuAction(_TrackMenuAction action) {
    final track = widget.track;
    switch (action) {
      case _TrackMenuAction.playNow:
        widget.appState.recordRecentTrack(track.id);
        widget.player.playTrack(track, contextQueue: widget.contextQueue);
      case _TrackMenuAction.playNext:
        widget.player.playNextInQueue(track);
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('Playing "${track.title}" next'),
            duration: const Duration(seconds: 2),
          ),
        );
      case _TrackMenuAction.addToQueue:
        widget.player.addToQueue(track);
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('Added "${track.title}" to queue'),
            duration: const Duration(seconds: 2),
          ),
        );
      case _TrackMenuAction.watchVideo:
        _launchTrackVideo();
      case _TrackMenuAction.addToPlaylist:
        showAddToPlaylistModal(
          context,
          appState: widget.appState,
          track: track,
        );
      case _TrackMenuAction.removeFromPlaylist:
        final plId = widget.removableFromPlaylistId;
        if (plId != null) {
          widget.appState.removeTrackFromPlaylist(plId, track.id);
        }
      case _TrackMenuAction.goToArtist:
        widget.appState.openArtist(track.artistId);
      case _TrackMenuAction.goToAlbum:
        widget.appState.openAlbum(track.albumId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.appState, widget.player]),
      builder: (context, _) {
        final track = widget.track;
        final isActive = widget.player.currentTrack?.id == track.id;
        final isPlaying = isActive && widget.player.isPlaying;
        final isFav = widget.appState.isTrackFavorite(track.id);

        return LayoutBuilder(
          builder: (context, constraints) {
            final rowWidth = constraints.maxWidth;
            final isUltraCompact = rowWidth < 360;
            final showAlbum = rowWidth >= 720 && widget.showAlbumColumn;
            final showQuality = rowWidth >= 460;
            final showVideoPillInTitle = track.hasVideo && rowWidth >= 310;

            return MouseRegion(
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _handleRowPlayTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: EdgeInsets.symmetric(
                    horizontal: isUltraCompact ? 6 : 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _hovered
                        ? TidalColors.surfaceHover
                        : isActive
                            ? TidalColors.cyanSurface.withValues(alpha: 0.08)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      // Index / Hover Play-Pause / Active Equalizer
                      SizedBox(
                        width: isUltraCompact ? 24 : 32,
                        child: Center(
                          child: _buildLeadingIndicator(
                            isActive: isActive,
                            isPlaying: isPlaying,
                          ),
                        ),
                      ),
                      SizedBox(width: isUltraCompact ? 6 : 10),

                      // Optional 42x42 Cover Thumbnail
                      if (widget.showCover) ...[
                        TidalArtwork(
                          imageUrl: track.coverUrl,
                          width: 42,
                          height: 42,
                          borderRadius: 5,
                          accentColor: track.accentColor,
                        ),
                        SizedBox(width: isUltraCompact ? 8 : 12),
                      ],

                      // Title, Badges & Clickable Artist
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    track.title.trim(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isActive
                                          ? TidalColors.cyan
                                          : TidalColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: isActive
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (track.explicit) ...[
                                  const SizedBox(width: 6),
                                  const TidalExplicitBadge(),
                                ],
                                if (showVideoPillInTitle) ...[
                                  const SizedBox(width: 6),
                                  MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: _launchTrackVideo,
                                      child: const TidalVideoBadge(
                                        label: 'VIDEO',
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2.5),
                            MouseRegion(
                              onEnter: (_) =>
                                  setState(() => _artistHovered = true),
                              onExit: (_) =>
                                  setState(() => _artistHovered = false),
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () =>
                                    widget.appState.openArtist(track.artistId),
                                child: Text(
                                  track.fullArtistLine,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _artistHovered
                                        ? TidalColors.textPrimary
                                        : TidalColors.textSecondary,
                                    fontSize: 12.5,
                                    decoration: _artistHovered
                                        ? TextDecoration.underline
                                        : TextDecoration.none,
                                    decorationColor: TidalColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Adaptive Album Column (>= 720px)
                      if (showAlbum) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: MouseRegion(
                              onEnter: (_) =>
                                  setState(() => _albumHovered = true),
                              onExit: (_) =>
                                  setState(() => _albumHovered = false),
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () =>
                                    widget.appState.openAlbum(track.albumId),
                                child: Text(
                                  track.albumTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _albumHovered
                                        ? TidalColors.textPrimary
                                        : TidalColors.textSecondary,
                                    fontSize: 13,
                                    decoration: _albumHovered
                                        ? TextDecoration.underline
                                        : TextDecoration.none,
                                    decorationColor: TidalColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],

                      // Adaptive Quality Badge (>= 460px)
                      if (showQuality) ...[
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 88,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TidalQualityBadge(
                              tier: track.quality,
                              compact: true,
                            ),
                          ),
                        ),
                      ],

                      SizedBox(width: isUltraCompact ? 4 : 10),

                      // Heart Button
                      SizedBox(
                        width: isUltraCompact ? 28 : 34,
                        height: 32,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          iconSize: 18,
                          tooltip: isFav
                              ? 'Remove from Favorites'
                              : 'Add to Favorites',
                          onPressed: () =>
                              widget.appState.toggleTrackFavorite(track.id),
                          icon: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav
                                ? TidalColors.cyan
                                : (_hovered
                                    ? TidalColors.textSecondary
                                    : TidalColors.textTertiary),
                          ),
                        ),
                      ),

                      // Duration
                      SizedBox(
                        width: isUltraCompact ? 38 : 46,
                        child: Text(
                          TidalFormatters.duration(track.duration),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: TidalColors.textSecondary,
                            fontSize: 12.5,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),

                      SizedBox(width: isUltraCompact ? 2 : 4),

                      // Overflow Menu (•••)
                      SizedBox(
                        width: isUltraCompact ? 28 : 34,
                        height: 32,
                        child: PopupMenuButton<_TrackMenuAction>(
                          padding: EdgeInsets.zero,
                          tooltip: 'More track actions',
                          icon: Icon(
                            Icons.more_horiz_rounded,
                            size: 19,
                            color: _hovered
                                ? TidalColors.textPrimary
                                : TidalColors.textSecondary,
                          ),
                          onSelected: _handleMenuAction,
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: _TrackMenuAction.playNow,
                              child: _MenuRow(
                                icon: Icons.play_arrow_rounded,
                                label: 'Play Now',
                              ),
                            ),
                            const PopupMenuItem(
                              value: _TrackMenuAction.playNext,
                              child: _MenuRow(
                                icon: Icons.playlist_play_rounded,
                                label: 'Play Next',
                              ),
                            ),
                            const PopupMenuItem(
                              value: _TrackMenuAction.addToQueue,
                              child: _MenuRow(
                                icon: Icons.queue_music_rounded,
                                label: 'Add to Queue',
                              ),
                            ),
                            if (track.hasVideo)
                              const PopupMenuItem(
                                value: _TrackMenuAction.watchVideo,
                                child: _MenuRow(
                                  icon: Icons.videocam_rounded,
                                  label: 'Watch Music Video',
                                  accent: TidalColors.cyan,
                                ),
                              ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: _TrackMenuAction.addToPlaylist,
                              child: _MenuRow(
                                icon: Icons.playlist_add_rounded,
                                label: 'Add to Playlist',
                              ),
                            ),
                            if (widget.removableFromPlaylistId != null)
                              const PopupMenuItem(
                                value: _TrackMenuAction.removeFromPlaylist,
                                child: _MenuRow(
                                  icon: Icons.remove_circle_outline_rounded,
                                  label: 'Remove from Playlist',
                                  accent: TidalColors.danger,
                                ),
                              ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: _TrackMenuAction.goToArtist,
                              child: _MenuRow(
                                icon: Icons.person_outline_rounded,
                                label: 'Go to Artist',
                              ),
                            ),
                            const PopupMenuItem(
                              value: _TrackMenuAction.goToAlbum,
                              child: _MenuRow(
                                icon: Icons.album_outlined,
                                label: 'Go to Album',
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
          },
        );
      },
    );
  }

  Widget _buildLeadingIndicator({
    required bool isActive,
    required bool isPlaying,
  }) {
    if (_hovered) {
      return Icon(
        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
        size: 20,
        color: isActive ? TidalColors.cyan : TidalColors.textPrimary,
      );
    }
    if (isActive) {
      return TidalEqualizerBars(
        isPlaying: isPlaying,
        color: TidalColors.cyan,
        size: 15,
      );
    }
    final number = widget.displayIndex ?? widget.track.trackNumber;
    return Text(
      '$number',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: TidalColors.textTertiary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? accent;

  const _MenuRow({
    required this.icon,
    required this.label,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final fg = accent ?? TidalColors.textPrimary;
    return Row(
      children: [
        Icon(icon, size: 18, color: accent ?? TidalColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
