import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/models/zaynify_models.dart';
import '../../data/state/zaynify_app_state.dart';
import '../player/player_controller.dart';
import '../widgets/track_row.dart';

/// Zaynify Album Detail Screen featuring ambient dominant accent gradient,
/// 210x210 shadow-elevated artwork, HiRes/Spatial badge, runtime summary,
/// responsive track table, and Editorial Note card.
class ZaynifyAlbumScreen extends StatelessWidget {
  final String albumId;
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const ZaynifyAlbumScreen({
    super.key,
    required this.albumId,
    required this.appState,
    required this.player,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, player]),
      builder: (context, _) {
        final album = appState.getAlbumById(albumId) ?? appState.albums.first;
        final tracks = appState.tracksForAlbum(album.id);
        final isFav = appState.isAlbumFavorite(album.id);
        final isOffline = appState.isDownloaded(album.id);
        final runtime = ZaynifyFormatters.albumRuntime(
          tracks.map((t) => t.duration).toList(),
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final hPad = ZaynifyBreakpoints.horizontalPadding(maxW);

            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 124),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CollectionHeroHeader(
                    maxWidth: maxW,
                    horizontalPadding: hPad,
                    accentColor: album.accentColor,
                    coverUrl: album.coverUrl,
                    typeLabel: album.releaseType.toUpperCase(),
                    qualityTier: album.quality,
                    explicit: album.explicit,
                    title: album.title,
                    creatorName: album.artistName,
                    onCreatorTap: () => appState.openArtist(album.artistId),
                    metadataLine:
                        '${album.releaseYear} • ${tracks.length} tracks • $runtime',
                    subtitleLine: null,
                    isFavorite: isFav,
                    isDownloaded: isOffline,
                    onPlay: () {
                      if (tracks.isEmpty) return;
                      if (player.shuffleEnabled) player.toggleShuffle();
                      appState.recordRecentTrack(tracks.first.id);
                      player.playTrack(tracks.first, contextQueue: tracks);
                    },
                    onShuffle: () {
                      if (tracks.isEmpty) return;
                      final shuffled = List<ZaynifyTrack>.from(tracks)..shuffle();
                      if (!player.shuffleEnabled) player.toggleShuffle();
                      appState.recordRecentTrack(shuffled.first.id);
                      player.playTrack(shuffled.first, contextQueue: shuffled);
                    },
                    onToggleFavorite: () =>
                        appState.toggleAlbumFavorite(album.id),
                    onToggleDownload: () =>
                        appState.toggleDownloaded(album.id),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _TrackTableHeader(
                          showCoverSlot: true,
                          showAlbumColumn: true,
                        ),
                        const Divider(height: 1, color: ZaynifyColors.border),
                        const SizedBox(height: 6),
                        for (int i = 0; i < tracks.length; i++)
                          ZaynifyTrackRow(
                            track: tracks[i],
                            contextQueue: tracks,
                            appState: appState,
                            player: player,
                            displayIndex: tracks[i].trackNumber,
                            showAlbumColumn: true,
                            showCover: true,
                          ),
                        if (album.editorialNote.trim().isNotEmpty) ...[
                          const SizedBox(height: 28),
                          _EditorialNoteCard(
                            heading: 'Zaynify EDITORIAL REVIEW',
                            title: '${album.title} — Studio Master Notes',
                            body: album.editorialNote,
                            accentColor: album.accentColor,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Zaynify Playlist & Mix Detail Screen supporting both Editorial Mixes and
/// full CRUD custom user playlists (Edit Details, + Add Tracks picker, Remove
/// track, and Delete confirmation).
class ZaynifyPlaylistScreen extends StatelessWidget {
  final String playlistId;
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const ZaynifyPlaylistScreen({
    super.key,
    required this.playlistId,
    required this.appState,
    required this.player,
  });

  Future<void> _showEditPlaylistDialog(
    BuildContext context,
    ZaynifyPlaylist playlist,
  ) async {
    final titleCtrl = TextEditingController(text: playlist.title);
    final descCtrl = TextEditingController(text: playlist.description);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ZaynifyColors.surfaceElevated,
        title: const Text(
          'Edit Playlist Details',
          style: TextStyle(
            color: ZaynifyColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                autofocus: true,
                style: const TextStyle(color: ZaynifyColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Title',
                  labelStyle: const TextStyle(color: ZaynifyColors.textSecondary),
                  filled: true,
                  fillColor: ZaynifyColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                style: const TextStyle(color: ZaynifyColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Description',
                  labelStyle: const TextStyle(color: ZaynifyColors.textSecondary),
                  filled: true,
                  fillColor: ZaynifyColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: ZaynifyColors.textSecondary),
            ),
          ),
          FilledButton(
            onPressed: () {
              final nextTitle = titleCtrl.text.trim();
              appState.updatePlaylist(
                playlist.id,
                title: nextTitle.isEmpty ? playlist.title : nextTitle,
                description: descCtrl.text.trim(),
              );
              Navigator.of(ctx).pop();
            },
            style: FilledButton.styleFrom(
              backgroundColor: ZaynifyColors.cyan,
              foregroundColor: ZaynifyColors.pureBlack,
            ),
            child: const Text(
              'Save Changes',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    titleCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _showAddTracksQuickPicker(
    BuildContext context,
    ZaynifyPlaylist playlist,
  ) async {
    final isCompact = ZaynifyBreakpoints.isCompact(context);
    if (isCompact) {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: ZaynifyColors.surfaceElevated,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          side: BorderSide(color: ZaynifyColors.border),
        ),
        builder: (_) => FractionallySizedBox(
          heightFactor: 0.82,
          child: _AddTracksPickerSheet(
            playlistId: playlist.id,
            appState: appState,
          ),
        ),
      );
    } else {
      await showDialog<void>(
        context: context,
        builder: (_) => Dialog(
          backgroundColor: ZaynifyColors.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: ZaynifyColors.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520, maxHeight: 580),
            child: _AddTracksPickerSheet(
              playlistId: playlist.id,
              appState: appState,
            ),
          ),
        ),
      );
    }
  }

  Future<void> _confirmDeletePlaylist(
    BuildContext context,
    ZaynifyPlaylist playlist,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ZaynifyColors.surfaceElevated,
        title: const Text(
          'Delete Playlist?',
          style: TextStyle(
            color: ZaynifyColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Remove "${playlist.title}" permanently from your Zaynify library?',
          style: const TextStyle(color: ZaynifyColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: ZaynifyColors.textSecondary),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: ZaynifyColors.danger,
              foregroundColor: ZaynifyColors.textPrimary,
            ),
            child: const Text(
              'Delete Playlist',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      appState.deletePlaylist(playlist.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, player]),
      builder: (context, _) {
        final playlist = appState.getPlaylistById(playlistId) ??
            appState.allPlaylists.first;
        final tracks = appState.tracksForPlaylist(playlist.id);
        final isFav = appState.isPlaylistFavorite(playlist.id);
        final isOffline = appState.isDownloaded(playlist.id);
        final runtime = tracks.isEmpty
            ? '0 min'
            : ZaynifyFormatters.albumRuntime(
                tracks.map((t) => t.duration).toList(),
              );

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final hPad = ZaynifyBreakpoints.horizontalPadding(maxW);

            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 124),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CollectionHeroHeader(
                    maxWidth: maxW,
                    horizontalPadding: hPad,
                    accentColor: playlist.accentColor,
                    coverUrl: playlist.coverUrl,
                    typeLabel: playlist.isMix
                        ? 'PERSONALIZED MIX'
                        : (playlist.isEditorial
                            ? 'EDITORIAL PLAYLIST'
                            : 'CUSTOM PLAYLIST'),
                    qualityTier: playlist.qualityBadge ?? AudioQualityTier.max,
                    explicit: false,
                    title: playlist.title,
                    creatorName: playlist.creatorName,
                    onCreatorTap: null,
                    metadataLine:
                        '${tracks.length} tracks • $runtime',
                    subtitleLine: playlist.description.isNotEmpty
                        ? playlist.description
                        : playlist.subtitle,
                    isFavorite: isFav,
                    isDownloaded: isOffline,
                    onPlay: () {
                      if (tracks.isEmpty) return;
                      if (player.shuffleEnabled) player.toggleShuffle();
                      appState.recordRecentTrack(tracks.first.id);
                      player.playTrack(tracks.first, contextQueue: tracks);
                    },
                    onShuffle: () {
                      if (tracks.isEmpty) return;
                      final shuffled = List<ZaynifyTrack>.from(tracks)..shuffle();
                      if (!player.shuffleEnabled) player.toggleShuffle();
                      appState.recordRecentTrack(shuffled.first.id);
                      player.playTrack(shuffled.first, contextQueue: shuffled);
                    },
                    onToggleFavorite: playlist.isEditorial
                        ? () => appState.togglePlaylistFavorite(playlist.id)
                        : null,
                    onToggleDownload: () =>
                        appState.toggleDownloaded(playlist.id),
                    extraActions: !playlist.isEditorial
                        ? [
                            OutlinedButton.icon(
                              onPressed: () => _showAddTracksQuickPicker(
                                context,
                                playlist,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: ZaynifyColors.cyan,
                                side: BorderSide(
                                  color:
                                      ZaynifyColors.cyan.withValues(alpha: 0.55),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text(
                                'Add Tracks',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _showEditPlaylistDialog(
                                context,
                                playlist,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: ZaynifyColors.textPrimary,
                                side: const BorderSide(
                                  color: ZaynifyColors.border,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 16,
                              ),
                              label: const Text(
                                'Edit Details',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _confirmDeletePlaylist(
                                context,
                                playlist,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: ZaynifyColors.danger,
                                side: BorderSide(
                                  color: ZaynifyColors.danger
                                      .withValues(alpha: 0.45),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 17,
                              ),
                              label: const Text(
                                'Delete Playlist',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ]
                        : const [],
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (tracks.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 42,
                            ),
                            decoration: BoxDecoration(
                              color: ZaynifyColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border:
                                  Border.all(color: ZaynifyColors.borderSubtle),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.queue_music_rounded,
                                  color: ZaynifyColors.textTertiary,
                                  size: 42,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Your playlist is ready for tracks',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: ZaynifyColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Add HiRes FLAC & Dolby Atmos tracks from the Zaynify catalog.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: ZaynifyColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                if (!playlist.isEditorial) ...[
                                  const SizedBox(height: 16),
                                  FilledButton.icon(
                                    onPressed: () => _showAddTracksQuickPicker(
                                      context,
                                      playlist,
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: ZaynifyColors.cyan,
                                      foregroundColor: ZaynifyColors.pureBlack,
                                    ),
                                    icon: const Icon(Icons.add_rounded),
                                    label: const Text(
                                      'Add Tracks',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          )
                        else ...[
                          const _TrackTableHeader(
                            showCoverSlot: true,
                            showAlbumColumn: true,
                          ),
                          const Divider(height: 1, color: ZaynifyColors.border),
                          const SizedBox(height: 6),
                          for (int i = 0; i < tracks.length; i++)
                            ZaynifyTrackRow(
                              track: tracks[i],
                              contextQueue: tracks,
                              appState: appState,
                              player: player,
                              displayIndex: i + 1,
                              showAlbumColumn: true,
                              showCover: true,
                              removableFromPlaylistId:
                                  playlist.isEditorial ? null : playlist.id,
                            ),
                        ],
                        if (playlist.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 28),
                          _EditorialNoteCard(
                            heading: playlist.isEditorial
                                ? 'CURATOR NOTE'
                                : 'PLAYLIST NOTES',
                            title: 'About ${playlist.title}',
                            body: playlist.description,
                            accentColor: playlist.accentColor,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _CollectionHeroHeader extends StatelessWidget {
  final double maxWidth;
  final double horizontalPadding;
  final Color accentColor;
  final String coverUrl;
  final String typeLabel;
  final AudioQualityTier qualityTier;
  final bool explicit;
  final String title;
  final String creatorName;
  final VoidCallback? onCreatorTap;
  final String metadataLine;
  final String? subtitleLine;
  final bool isFavorite;
  final bool isDownloaded;
  final VoidCallback onPlay;
  final VoidCallback onShuffle;
  final VoidCallback? onToggleFavorite;
  final VoidCallback onToggleDownload;
  final List<Widget> extraActions;

  const _CollectionHeroHeader({
    required this.maxWidth,
    required this.horizontalPadding,
    required this.accentColor,
    required this.coverUrl,
    required this.typeLabel,
    required this.qualityTier,
    required this.explicit,
    required this.title,
    required this.creatorName,
    required this.onCreatorTap,
    required this.metadataLine,
    required this.subtitleLine,
    required this.isFavorite,
    required this.isDownloaded,
    required this.onPlay,
    required this.onShuffle,
    required this.onToggleFavorite,
    required this.onToggleDownload,
    this.extraActions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final isWide = maxWidth >= 700;
    final innerW = (maxWidth - horizontalPadding * 2).clamp(220.0, 2560.0);
    final artSize = math.min(210.0, innerW * 0.72);

    final artworkWidget = Container(
      width: isWide ? 210 : artSize,
      height: isWide ? 210 : artSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.24),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ZaynifyArtwork(
        imageUrl: coverUrl,
        width: isWide ? 210 : artSize,
        height: isWide ? 210 : artSize,
        borderRadius: 12,
        accentColor: accentColor,
      ),
    );

    final detailsColumn = Column(
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: isWide ? WrapAlignment.start : WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              typeLabel,
              style: TextStyle(
                color: accentColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            ZaynifyQualityBadge(tier: qualityTier),
            if (explicit) const ZaynifyExplicitBadge(),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: isWide ? TextAlign.left : TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: ZaynifyColors.textPrimary,
            fontSize: isWide ? 34 : 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
            height: 1.12,
          ),
        ),
        if (subtitleLine != null && subtitleLine!.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            subtitleLine!,
            textAlign: isWide ? TextAlign.left : TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ZaynifyColors.textSecondary,
              fontSize: 13.5,
              height: 1.38,
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          alignment: isWide ? WrapAlignment.start : WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            GestureDetector(
              onTap: onCreatorTap,
              child: MouseRegion(
                cursor: onCreatorTap != null
                    ? SystemMouseCursors.click
                    : SystemMouseCursors.basic,
                child: Text(
                  creatorName,
                  style: TextStyle(
                    color: onCreatorTap != null
                        ? ZaynifyColors.cyan
                        : ZaynifyColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Text(
              '• $metadataLine',
              style: const TextStyle(
                color: ZaynifyColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: isWide ? WrapAlignment.start : WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: onPlay,
              style: FilledButton.styleFrom(
                backgroundColor: ZaynifyColors.textPrimary,
                foregroundColor: ZaynifyColors.pureBlack,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 21),
              label: const Text(
                'Play',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
              ),
            ),
            OutlinedButton.icon(
              onPressed: onShuffle,
              style: OutlinedButton.styleFrom(
                foregroundColor: ZaynifyColors.textPrimary,
                side: const BorderSide(color: ZaynifyColors.border),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              icon: const Icon(Icons.shuffle_rounded, size: 18),
              label: const Text(
                'Shuffle',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            ),
            if (onToggleFavorite != null)
              IconButton.outlined(
                onPressed: onToggleFavorite,
                tooltip:
                    isFavorite ? 'Remove from Favorites' : 'Save to Favorites',
                style: IconButton.styleFrom(
                  side: BorderSide(
                    color: isFavorite
                        ? ZaynifyColors.cyan.withValues(alpha: 0.6)
                        : ZaynifyColors.border,
                  ),
                  backgroundColor:
                      isFavorite ? ZaynifyColors.cyanSurface : Colors.transparent,
                ),
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color:
                      isFavorite ? ZaynifyColors.cyan : ZaynifyColors.textPrimary,
                  size: 19,
                ),
              ),
            IconButton.outlined(
              onPressed: onToggleDownload,
              tooltip: isDownloaded ? 'Downloaded Offline' : 'Download Offline',
              style: IconButton.styleFrom(
                side: BorderSide(
                  color: isDownloaded
                      ? ZaynifyColors.success.withValues(alpha: 0.6)
                      : ZaynifyColors.border,
                ),
                backgroundColor: isDownloaded
                    ? ZaynifyColors.success.withValues(alpha: 0.14)
                    : Colors.transparent,
              ),
              icon: Icon(
                isDownloaded
                    ? Icons.download_done_rounded
                    : Icons.download_for_offline_outlined,
                color: isDownloaded
                    ? ZaynifyColors.success
                    : ZaynifyColors.textPrimary,
                size: 19,
              ),
            ),
            ...extraActions,
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        24,
        horizontalPadding,
        28,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accentColor.withValues(alpha: 0.26),
            ZaynifyColors.pureBlack,
          ],
        ),
      ),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                artworkWidget,
                const SizedBox(width: 28),
                Expanded(child: detailsColumn),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                artworkWidget,
                const SizedBox(height: 20),
                detailsColumn,
              ],
            ),
    );
  }
}

class _TrackTableHeader extends StatelessWidget {
  final bool showCoverSlot;
  final bool showAlbumColumn;

  const _TrackTableHeader({
    required this.showCoverSlot,
    required this.showAlbumColumn,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rowWidth = constraints.maxWidth;
        final isUltraCompact = rowWidth < 360;
        final showAlbum = rowWidth >= 720 && showAlbumColumn;
        final showQuality = rowWidth >= 460;

        const labelStyle = TextStyle(
          color: ZaynifyColors.textTertiary,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        );

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isUltraCompact ? 6 : 10,
            vertical: 10,
          ),
          child: Row(
            children: [
              SizedBox(
                width: isUltraCompact ? 24 : 32,
                child: const Center(child: Text('#', style: labelStyle)),
              ),
              SizedBox(width: isUltraCompact ? 6 : 10),
              if (showCoverSlot) SizedBox(width: 42 + (isUltraCompact ? 8 : 12)),
              const Expanded(
                flex: 5,
                child: Text(
                  'TITLE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle,
                ),
              ),
              if (showAlbum) ...[
                const SizedBox(width: 12),
                const Expanded(
                  flex: 3,
                  child: Text(
                    'ALBUM',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: labelStyle,
                  ),
                ),
              ],
              if (showQuality) ...[
                const SizedBox(width: 10),
                const SizedBox(
                  width: 88,
                  child: Text(
                    'QUALITY',
                    textAlign: TextAlign.right,
                    style: labelStyle,
                  ),
                ),
              ],
              SizedBox(width: isUltraCompact ? 4 : 10),
              SizedBox(width: isUltraCompact ? 28 : 34),
              SizedBox(
                width: isUltraCompact ? 38 : 46,
                child: const Text(
                  'TIME',
                  textAlign: TextAlign.right,
                  style: labelStyle,
                ),
              ),
              SizedBox(width: (isUltraCompact ? 2 : 4) + (isUltraCompact ? 28 : 34)),
            ],
          ),
        );
      },
    );
  }
}

class _EditorialNoteCard extends StatelessWidget {
  final String heading;
  final String title;
  final String body;
  final Color accentColor;

  const _EditorialNoteCard({
    required this.heading,
    required this.title,
    required this.body,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: 0.12),
            ZaynifyColors.surface,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: accentColor,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ZaynifyColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              color: ZaynifyColors.textSecondary,
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTracksPickerSheet extends StatefulWidget {
  final String playlistId;
  final ZaynifyAppState appState;

  const _AddTracksPickerSheet({
    required this.playlistId,
    required this.appState,
  });

  @override
  State<_AddTracksPickerSheet> createState() => _AddTracksPickerSheetState();
}

class _AddTracksPickerSheetState extends State<_AddTracksPickerSheet> {
  String _filterQuery = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final pl = widget.appState.getPlaylistById(widget.playlistId);
        final existingIds = pl?.trackIds.toSet() ?? const <String>{};
        final q = _filterQuery.trim().toLowerCase();
        final filtered = widget.appState.tracks.where((t) {
          if (q.isEmpty) return true;
          return t.title.toLowerCase().contains(q) ||
              t.artistName.toLowerCase().contains(q) ||
              t.albumTitle.toLowerCase().contains(q);
        }).toList();

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'QUICK TRACK PICKER',
                            style: TextStyle(
                              color: ZaynifyColors.cyan,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Add Tracks to ${pl?.title ?? 'Playlist'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ZaynifyColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: ZaynifyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _filterQuery = v),
                  style: const TextStyle(
                    color: ZaynifyColors.textPrimary,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Filter catalog tracks...',
                    hintStyle:
                        const TextStyle(color: ZaynifyColors.textTertiary),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: ZaynifyColors.textSecondary,
                      size: 19,
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: ZaynifyColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: ZaynifyColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: ZaynifyColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final track = filtered[index];
                      final added = existingIds.contains(track.id);
                      return InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          if (added) {
                            widget.appState.removeTrackFromPlaylist(
                              widget.playlistId,
                              track.id,
                            );
                          } else {
                            widget.appState.addTrackToPlaylist(
                              widget.playlistId,
                              track.id,
                            );
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 7,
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
                              const SizedBox(width: 12),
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
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${track.fullArtistLine} • ${track.quality.badgeLabel}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: ZaynifyColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                added
                                    ? Icons.check_circle_rounded
                                    : Icons.add_circle_outline_rounded,
                                color: added
                                    ? ZaynifyColors.cyan
                                    : ZaynifyColors.textSecondary,
                                size: 22,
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
