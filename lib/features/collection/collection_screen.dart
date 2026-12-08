import 'package:material_ui/material_ui.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/models/zaynify_models.dart';
import '../../data/state/zaynify_app_state.dart';
import '../player/player_controller.dart';

/// Opens Zaynify's custom playlist creation modal dialog and navigates directly
/// to the newly created playlist when submitted.
Future<void> showCreatePlaylistDialog(
  BuildContext context,
  ZaynifyAppState appState,
) async {
  await showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.78),
    builder: (dialogContext) => _CreatePlaylistDialog(appState: appState),
  );
}

class _CreatePlaylistDialog extends StatefulWidget {
  final ZaynifyAppState appState;

  const _CreatePlaylistDialog({required this.appState});

  @override
  State<_CreatePlaylistDialog> createState() => _CreatePlaylistDialogState();
}

class _CreatePlaylistDialogState extends State<_CreatePlaylistDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    final pl = widget.appState.createPlaylist(
      title: _titleController.text,
      description: _descController.text,
    );
    Navigator.of(context).pop();
    widget.appState.openPlaylist(pl.id);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ZaynifyColors.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: ZaynifyColors.border, width: 1),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: ZaynifyColors.cyan.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.playlist_add_rounded,
                      color: ZaynifyColors.cyan,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Create New Playlist',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ZaynifyColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: ZaynifyColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'TITLE',
                style: TextStyle(
                  color: ZaynifyColors.textTertiary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                style: const TextStyle(
                  color: ZaynifyColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'e.g. Late Night HiRes Reference',
                  hintStyle: const TextStyle(color: ZaynifyColors.textTertiary),
                  filled: true,
                  fillColor: ZaynifyColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: ZaynifyColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: ZaynifyColors.cyan),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'DESCRIPTION',
                style: TextStyle(
                  color: ZaynifyColors.textTertiary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _descController,
                maxLines: 3,
                minLines: 2,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                style: const TextStyle(
                  color: ZaynifyColors.textPrimary,
                  fontSize: 13.5,
                ),
                decoration: InputDecoration(
                  hintText: 'Add an optional note about your playlist...',
                  hintStyle: const TextStyle(color: ZaynifyColors.textTertiary),
                  filled: true,
                  fillColor: ZaynifyColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: ZaynifyColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: ZaynifyColors.cyan),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: ZaynifyColors.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: ZaynifyColors.cyan,
                      foregroundColor: ZaynifyColors.pureBlack,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(
                      'Create Playlist',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _CollectionSort { recent, alphabetical }

/// Zaynify **My Collection** library hub across Playlists, Albums, Tracks,
/// Videos, Artists, Downloaded offline media, and Playback History.
class ZaynifyCollectionScreen extends StatefulWidget {
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;
  final int initialTabIndex;

  const ZaynifyCollectionScreen({
    super.key,
    required this.appState,
    required this.player,
    this.initialTabIndex = 0,
  });

  @override
  State<ZaynifyCollectionScreen> createState() => _ZaynifyCollectionScreenState();
}

class _ZaynifyCollectionScreenState extends State<ZaynifyCollectionScreen> {
  static const List<String> _tabLabels = [
    'Playlists',
    'Albums',
    'Tracks',
    'Videos',
    'Artists',
    'Downloaded',
    'History',
  ];

  late int _activeTab;
  final TextEditingController _filterController = TextEditingController();
  String _filterQuery = '';
  _CollectionSort _sort = _CollectionSort.recent;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabIndex.clamp(0, _tabLabels.length - 1);
  }

  @override
  void didUpdateWidget(covariant ZaynifyCollectionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTabIndex != oldWidget.initialTabIndex) {
      setState(() {
        _activeTab = widget.initialTabIndex.clamp(0, _tabLabels.length - 1);
      });
    }
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  bool _matchesFilter(List<String> fields) {
    final q = _filterQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    for (final f in fields) {
      if (f.toLowerCase().contains(q)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.appState, widget.player]),
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final hPad = ZaynifyBreakpoints.horizontalPadding(width);
            final isCompact = width < ZaynifyBreakpoints.compactMaxWidth;

            final appState = widget.appState;
            final counts = <int>[
              appState.savedPlaylists.length,
              appState.favoriteAlbums.length,
              appState.favoriteTracks.length,
              appState.favoriteVideos.length,
              appState.favoriteArtists.length,
              appState.downloadedIds.length,
              appState.recentTracks.length,
            ];

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Title + Create Playlist CTA
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'My Collection',
                                  style: TextStyle(
                                    color: ZaynifyColors.textPrimary,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${appState.savedPlaylists.length} Playlists • ${appState.favoriteTracks.length} Saved Tracks • HiRes Library',
                                  style: const TextStyle(
                                    color: ZaynifyColors.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                            FilledButton.icon(
                              onPressed: () =>
                                  showCreatePlaylistDialog(context, appState),
                              style: FilledButton.styleFrom(
                                backgroundColor: ZaynifyColors.textPrimary,
                                foregroundColor: ZaynifyColors.pureBlack,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text(
                                'Create Playlist',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Horizontal Scrollable Category Tabs
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: List.generate(_tabLabels.length, (i) {
                              final selected = _activeTab == i;
                              return Padding(
                                padding: EdgeInsets.only(
                                  right: i == _tabLabels.length - 1 ? 0 : 8,
                                ),
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _activeTab = i),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 160),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? ZaynifyColors.textPrimary
                                            : ZaynifyColors.surfaceElevated,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: selected
                                              ? ZaynifyColors.textPrimary
                                              : ZaynifyColors.border,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            _tabLabels[i],
                                            style: TextStyle(
                                              color: selected
                                                  ? ZaynifyColors.pureBlack
                                                  : ZaynifyColors.textPrimary,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: selected
                                                  ? ZaynifyColors.pureBlack
                                                      .withValues(alpha: 0.14)
                                                  : ZaynifyColors.surfaceActive,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              '${counts[i]}',
                                              style: TextStyle(
                                                color: selected
                                                    ? ZaynifyColors.pureBlack
                                                    : ZaynifyColors.textSecondary,
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Filter Input & Sort Selector
                        if (isCompact)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildFilterField(),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: _buildSortToggle(),
                              ),
                            ],
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 380),
                                  child: _buildFilterField(),
                                ),
                              ),
                              const SizedBox(width: 12),
                              _buildSortToggle(),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                ..._buildActiveTabSlivers(width, hPad),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildFilterField() {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: _filterController,
        onChanged: (v) => setState(() => _filterQuery = v),
        style: const TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 13,
        ),
        decoration: InputDecoration(
          hintText: 'Filter ${_tabLabels[_activeTab].toLowerCase()}...',
          hintStyle: const TextStyle(
            color: ZaynifyColors.textTertiary,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 18,
            color: ZaynifyColors.textSecondary,
          ),
          suffixIcon: _filterQuery.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear filter',
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    _filterController.clear();
                    setState(() => _filterQuery = '');
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: ZaynifyColors.textSecondary,
                  ),
                ),
          filled: true,
          fillColor: ZaynifyColors.surfaceElevated,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: ZaynifyColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: ZaynifyColors.cyan),
          ),
        ),
      ),
    );
  }

  Widget _buildSortToggle() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: ZaynifyColors.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ZaynifyColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SortChipButton(
            label: 'Recent',
            selected: _sort == _CollectionSort.recent,
            onTap: () => setState(() => _sort = _CollectionSort.recent),
          ),
          _SortChipButton(
            label: 'A–Z',
            selected: _sort == _CollectionSort.alphabetical,
            onTap: () => setState(() => _sort = _CollectionSort.alphabetical),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActiveTabSlivers(double width, double hPad) {
    return switch (_activeTab) {
      0 => _buildPlaylistsSlivers(width, hPad),
      1 => _buildAlbumsSlivers(width, hPad),
      2 => _buildTracksSlivers(
          width,
          hPad,
          sourceTracks: widget.appState.favoriteTracks,
          emptyTitle: 'No saved tracks yet',
          emptySubtitle:
              'Tap the heart icon on any track across Zaynify to build your HiRes favorites.',
        ),
      3 => _buildVideosSlivers(width, hPad),
      4 => _buildArtistsSlivers(width, hPad),
      5 => _buildDownloadedSlivers(width, hPad),
      6 => _buildTracksSlivers(
          width,
          hPad,
          sourceTracks: widget.appState.recentTracks,
          isHistory: true,
          emptyTitle: 'No listening history yet',
          emptySubtitle:
              'Tracks you stream in HiRes FLAC or Dolby Atmos appear here automatically.',
        ),
      _ => const [],
    };
  }

  List<Widget> _buildPlaylistsSlivers(double width, double hPad) {
    final appState = widget.appState;
    final items = appState.savedPlaylists
        .where((p) => _matchesFilter([p.title, p.creatorName, p.description]))
        .toList();
    if (_sort == _CollectionSort.alphabetical) {
      items.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    }

    if (items.isEmpty) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
          sliver: SliverToBoxAdapter(
            child: _CollectionEmptyCard(
              icon: Icons.queue_music_rounded,
              title: _filterQuery.isNotEmpty
                  ? 'No playlists match "$_filterQuery"'
                  : 'Create your first playlist',
              subtitle:
                  'Curate personal 24-bit reference mixes or save editorial Zaynify playlists.',
              actionLabel: '+ Create Playlist',
              onAction: () => showCreatePlaylistDialog(context, appState),
            ),
          ),
        ),
      ];
    }

    final cols =
        ZaynifyBreakpoints.gridColumnsForWidth(width - hPad * 2, minTileWidth: 180);

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 16,
            mainAxisSpacing: 18,
            childAspectRatio: 0.72,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final pl = items[index];
              final isCustom = !pl.isEditorial;
              final isFav = appState.isPlaylistFavorite(pl.id);
              final isDownloaded = appState.isDownloaded(pl.id);
              final plTracks = appState.tracksForPlaylist(pl.id);

              return _CollectionMediaGridCard(
                imageUrl: pl.coverUrl,
                accentColor: pl.accentColor,
                title: pl.title,
                subtitle: isCustom
                    ? 'Custom • ${pl.trackIds.length} tracks'
                    : '${pl.creatorName} • ${pl.trackIds.length} tracks',
                qualityBadge: pl.qualityBadge,
                isDownloaded: isDownloaded,
                isFavorite: isCustom || isFav,
                favoriteIcon: isCustom
                    ? Icons.delete_outline_rounded
                    : (isFav
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded),
                favoriteTooltip:
                    isCustom ? 'Delete custom playlist' : 'Remove from saved',
                onTap: () => appState.openPlaylist(pl.id),
                onPlay: plTracks.isEmpty
                    ? null
                    : () => widget.player.playTrack(
                          plTracks.first,
                          contextQueue: plTracks,
                        ),
                onToggleFavorite: () {
                  if (isCustom) {
                    appState.deletePlaylist(pl.id);
                  } else {
                    appState.togglePlaylistFavorite(pl.id);
                  }
                },
                onToggleDownload: () => appState.toggleDownloaded(pl.id),
              );
            },
            childCount: items.length,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildAlbumsSlivers(double width, double hPad) {
    final appState = widget.appState;
    final items = appState.favoriteAlbums
        .where((a) => _matchesFilter([a.title, a.artistName, '${a.releaseYear}']))
        .toList();
    if (_sort == _CollectionSort.alphabetical) {
      items.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    }

    if (items.isEmpty) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
          sliver: SliverToBoxAdapter(
            child: _CollectionEmptyCard(
              icon: Icons.album_rounded,
              title: _filterQuery.isNotEmpty
                  ? 'No saved albums match "$_filterQuery"'
                  : 'No saved albums yet',
              subtitle:
                  'Heart any Master or Dolby Atmos album to keep it in your library.',
              actionLabel: 'Explore Catalog',
              onAction: appState.openExplore,
            ),
          ),
        ),
      ];
    }

    final cols =
        ZaynifyBreakpoints.gridColumnsForWidth(width - hPad * 2, minTileWidth: 180);

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 16,
            mainAxisSpacing: 18,
            childAspectRatio: 0.70,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final album = items[index];
              final albumTracks = appState.tracksForAlbum(album.id);
              return _CollectionMediaGridCard(
                imageUrl: album.coverUrl,
                accentColor: album.accentColor,
                title: album.title,
                subtitle: '${album.artistName} • ${album.releaseYear}',
                qualityBadge: album.quality,
                explicit: album.explicit,
                isDownloaded: appState.isDownloaded(album.id),
                isFavorite: appState.isAlbumFavorite(album.id),
                onTap: () => appState.openAlbum(album.id),
                onTapSubtitle: () => appState.openArtist(album.artistId),
                onPlay: albumTracks.isEmpty
                    ? null
                    : () => widget.player.playTrack(
                          albumTracks.first,
                          contextQueue: albumTracks,
                        ),
                onToggleFavorite: () => appState.toggleAlbumFavorite(album.id),
                onToggleDownload: () => appState.toggleDownloaded(album.id),
              );
            },
            childCount: items.length,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildTracksSlivers(
    double width,
    double hPad, {
    required List<ZaynifyTrack> sourceTracks,
    required String emptyTitle,
    required String emptySubtitle,
    bool isHistory = false,
  }) {
    final appState = widget.appState;
    final items = sourceTracks
        .where(
          (t) => _matchesFilter([t.title, t.fullArtistLine, t.albumTitle]),
        )
        .toList();
    if (_sort == _CollectionSort.alphabetical) {
      items.sort(
        (a, b) =>
            a.title.trim().toLowerCase().compareTo(b.title.trim().toLowerCase()),
      );
    }

    if (items.isEmpty) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
          sliver: SliverToBoxAdapter(
            child: _CollectionEmptyCard(
              icon: isHistory
                  ? Icons.history_rounded
                  : Icons.music_note_rounded,
              title: _filterQuery.isNotEmpty
                  ? 'No tracks match "$_filterQuery"'
                  : emptyTitle,
              subtitle: emptySubtitle,
              actionLabel: 'Browse Tracks',
              onAction: appState.openExplore,
            ),
          ),
        ),
      ];
    }

    final showAlbumCol = width >= ZaynifyBreakpoints.mediumMaxWidth;

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(hPad, 6, hPad, 10),
        sliver: SliverToBoxAdapter(
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: () => widget.player.playTrack(
                  items.first,
                  contextQueue: items,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: ZaynifyColors.cyan,
                  foregroundColor: ZaynifyColors.pureBlack,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                label: Text(
                  isHistory ? 'Play Recent' : 'Play All (${items.length})',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  final shuffled = List<ZaynifyTrack>.from(items)..shuffle();
                  widget.player.playTrack(
                    shuffled.first,
                    contextQueue: shuffled,
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: ZaynifyColors.textPrimary,
                  side: const BorderSide(color: ZaynifyColors.border),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.shuffle_rounded, size: 17),
                label: const Text(
                  'Shuffle',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: hPad),
        sliver: SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final track = items[index];
            final isCurrent = widget.player.currentTrack?.id == track.id;
            final isFav = appState.isTrackFavorite(track.id);
            return _CollectionTrackRow(
              index: index + 1,
              track: track,
              isCurrent: isCurrent,
              isPlaying: isCurrent && widget.player.isPlaying,
              isFavorite: isFav,
              showAlbumColumn: showAlbumCol,
              onPlay: () => widget.player.playTrack(
                track,
                contextQueue: items,
              ),
              onTapArtist: () => appState.openArtist(track.artistId),
              onTapAlbum: () => appState.openAlbum(track.albumId),
              onAddToQueue: () => widget.player.addToQueue(track),
              onToggleFavorite: () => appState.toggleTrackFavorite(track.id),
            );
          },
        ),
      ),
    ];
  }

  List<Widget> _buildVideosSlivers(double width, double hPad) {
    final appState = widget.appState;
    final items = appState.favoriteVideos
        .where(
          (v) => _matchesFilter([v.title, v.artistName, v.category]),
        )
        .toList();
    if (_sort == _CollectionSort.alphabetical) {
      items.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    }

    if (items.isEmpty) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
          sliver: SliverToBoxAdapter(
            child: _CollectionEmptyCard(
              icon: Icons.videocam_rounded,
              title: _filterQuery.isNotEmpty
                  ? 'No saved videos match "$_filterQuery"'
                  : 'No saved music videos',
              subtitle:
                  'Heart HD music videos and live sessions to watch them anytime.',
              actionLabel: 'Browse Videos',
              onAction: appState.openVideos,
            ),
          ),
        ),
      ];
    }

    final availWidth = width - hPad * 2;
    final cols = availWidth < 480
        ? 1
        : availWidth < 860
            ? 2
            : availWidth < 1280
                ? 3
                : 4;

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 16,
            mainAxisSpacing: 18,
            childAspectRatio: 1.24,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final video = items[index];
              final isFav = appState.isVideoFavorite(video.id);
              return _CollectionVideoCard(
                video: video,
                isFavorite: isFav,
                onPlay: () => widget.player.playVideo(video),
                onTapArtist: () => appState.openArtist(video.artistId),
                onToggleFavorite: () => appState.toggleVideoFavorite(video.id),
              );
            },
            childCount: items.length,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildArtistsSlivers(double width, double hPad) {
    final appState = widget.appState;
    final items = appState.favoriteArtists
        .where((a) => _matchesFilter([a.name, ...a.genres]))
        .toList();
    if (_sort == _CollectionSort.alphabetical) {
      items.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    }

    if (items.isEmpty) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
          sliver: SliverToBoxAdapter(
            child: _CollectionEmptyCard(
              icon: Icons.person_outline_rounded,
              title: _filterQuery.isNotEmpty
                  ? 'No artists match "$_filterQuery"'
                  : 'No followed artists yet',
              subtitle:
                  'Select artists you love to personalize your Daily Discovery & Mixes.',
              actionLabel: 'Pick Favorite Artists',
              onAction: () => appState.openAuthModal(onboarding: true),
            ),
          ),
        ),
      ];
    }

    final cols =
        ZaynifyBreakpoints.gridColumnsForWidth(width - hPad * 2, minTileWidth: 165);

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 16,
            mainAxisSpacing: 18,
            childAspectRatio: 0.74,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final artist = items[index];
              return _CollectionArtistCard(
                artist: artist,
                isFavorite: appState.isArtistFavorite(artist.id),
                onTap: () => appState.openArtist(artist.id),
                onToggleFavorite: () =>
                    appState.toggleArtistFavorite(artist.id),
              );
            },
            childCount: items.length,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildDownloadedSlivers(double width, double hPad) {
    final appState = widget.appState;
    final downloadedIds = appState.downloadedIds;

    final dlAlbums = appState.albums
        .where(
          (a) =>
              downloadedIds.contains(a.id) &&
              _matchesFilter([a.title, a.artistName]),
        )
        .toList();
    final dlPlaylists = appState.allPlaylists
        .where(
          (p) =>
              downloadedIds.contains(p.id) &&
              _matchesFilter([p.title, p.creatorName]),
        )
        .toList();
    final dlTracks = appState.tracks
        .where(
          (t) =>
              downloadedIds.contains(t.id) &&
              _matchesFilter([t.title, t.fullArtistLine, t.albumTitle]),
        )
        .toList();

    if (_sort == _CollectionSort.alphabetical) {
      dlAlbums.sort((a, b) => a.title.compareTo(b.title));
      dlPlaylists.sort((a, b) => a.title.compareTo(b.title));
      dlTracks.sort((a, b) => a.title.compareTo(b.title));
    }

    if (dlAlbums.isEmpty && dlPlaylists.isEmpty && dlTracks.isEmpty) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
          sliver: SliverToBoxAdapter(
            child: _CollectionEmptyCard(
              icon: Icons.download_done_rounded,
              title: 'No offline downloads',
              subtitle:
                  'Download albums or playlists in lossless FLAC for uninterrupted offline playback.',
              actionLabel: 'View Saved Albums',
              onAction: () => setState(() => _activeTab = 1),
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 12),
        sliver: SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ZaynifyColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: ZaynifyColors.cyan.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.offline_pin_rounded,
                  color: ZaynifyColors.cyan,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Offline HiRes Cache Active • ${downloadedIds.length} items ready without network',
                    style: const TextStyle(
                      color: ZaynifyColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: hPad),
        sliver: SliverList(
          delegate: SliverChildListDelegate([
            for (final pl in dlPlaylists)
              _DownloadedEntityTile(
                imageUrl: pl.coverUrl,
                accentColor: pl.accentColor,
                title: pl.title,
                subtitle: 'Playlist • ${pl.trackIds.length} tracks',
                quality: pl.qualityBadge ?? AudioQualityTier.max,
                onTap: () => appState.openPlaylist(pl.id),
                onPlay: () {
                  final list = appState.tracksForPlaylist(pl.id);
                  if (list.isNotEmpty) {
                    widget.player.playTrack(list.first, contextQueue: list);
                  }
                },
                onRemoveDownload: () => appState.toggleDownloaded(pl.id),
              ),
            for (final album in dlAlbums)
              _DownloadedEntityTile(
                imageUrl: album.coverUrl,
                accentColor: album.accentColor,
                title: album.title,
                subtitle:
                    'Album • ${album.artistName} • ${album.trackIds.length} tracks',
                quality: album.quality,
                onTap: () => appState.openAlbum(album.id),
                onPlay: () {
                  final list = appState.tracksForAlbum(album.id);
                  if (list.isNotEmpty) {
                    widget.player.playTrack(list.first, contextQueue: list);
                  }
                },
                onRemoveDownload: () => appState.toggleDownloaded(album.id),
              ),
            for (final track in dlTracks)
              _DownloadedEntityTile(
                imageUrl: track.coverUrl,
                accentColor: track.accentColor,
                title: track.title.trim(),
                subtitle: 'Track • ${track.fullArtistLine}',
                quality: track.quality,
                onTap: () => appState.openAlbum(track.albumId),
                onPlay: () => widget.player.playTrack(track),
                onRemoveDownload: () => appState.toggleDownloaded(track.id),
              ),
          ]),
        ),
      ),
    ];
  }
}

class _SortChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? ZaynifyColors.surfaceActive : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? ZaynifyColors.textPrimary
                  : ZaynifyColors.textSecondary,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionMediaGridCard extends StatelessWidget {
  final String imageUrl;
  final Color accentColor;
  final String title;
  final String subtitle;
  final AudioQualityTier? qualityBadge;
  final bool explicit;
  final bool isDownloaded;
  final bool isFavorite;
  final IconData? favoriteIcon;
  final String? favoriteTooltip;
  final VoidCallback onTap;
  final VoidCallback? onTapSubtitle;
  final VoidCallback? onPlay;
  final VoidCallback onToggleFavorite;
  final VoidCallback onToggleDownload;

  const _CollectionMediaGridCard({
    required this.imageUrl,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    this.qualityBadge,
    this.explicit = false,
    this.isDownloaded = false,
    required this.isFavorite,
    this.favoriteIcon,
    this.favoriteTooltip,
    required this.onTap,
    this.onTapSubtitle,
    this.onPlay,
    required this.onToggleFavorite,
    required this.onToggleDownload,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ZaynifyArtwork(
                    imageUrl: imageUrl,
                    borderRadius: 8,
                    accentColor: accentColor,
                  ),
                  if (qualityBadge != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: ZaynifyQualityBadge(
                        tier: qualityBadge!,
                        compact: true,
                      ),
                    ),
                  if (onPlay != null)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Material(
                        color: ZaynifyColors.pureBlack.withValues(alpha: 0.82),
                        shape: const CircleBorder(
                          side: BorderSide(color: ZaynifyColors.border),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onPlay,
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: ZaynifyColors.cyan,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ZaynifyColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (explicit) ...[
                  const SizedBox(width: 4),
                  const ZaynifyExplicitBadge(),
                ],
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onTapSubtitle ?? onTap,
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ZaynifyColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 26,
                  height: 24,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: isDownloaded
                        ? 'Downloaded (tap to remove)'
                        : 'Download offline',
                    onPressed: onToggleDownload,
                    icon: Icon(
                      isDownloaded
                          ? Icons.download_done_rounded
                          : Icons.download_outlined,
                      size: 15,
                      color: isDownloaded
                          ? ZaynifyColors.cyan
                          : ZaynifyColors.textTertiary,
                    ),
                  ),
                ),
                SizedBox(
                  width: 26,
                  height: 24,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: favoriteTooltip ??
                        (isFavorite ? 'Remove from library' : 'Save'),
                    onPressed: onToggleFavorite,
                    icon: Icon(
                      favoriteIcon ??
                          (isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded),
                      size: 15,
                      color: favoriteIcon != null
                          ? ZaynifyColors.textSecondary
                          : (isFavorite
                              ? ZaynifyColors.cyan
                              : ZaynifyColors.textTertiary),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionTrackRow extends StatelessWidget {
  final int index;
  final ZaynifyTrack track;
  final bool isCurrent;
  final bool isPlaying;
  final bool isFavorite;
  final bool showAlbumColumn;
  final VoidCallback onPlay;
  final VoidCallback onTapArtist;
  final VoidCallback onTapAlbum;
  final VoidCallback onAddToQueue;
  final VoidCallback onToggleFavorite;

  const _CollectionTrackRow({
    required this.index,
    required this.track,
    required this.isCurrent,
    required this.isPlaying,
    required this.isFavorite,
    required this.showAlbumColumn,
    required this.onPlay,
    required this.onTapArtist,
    required this.onTapAlbum,
    required this.onAddToQueue,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, rowConstraints) {
        final ultraCompact = rowConstraints.maxWidth < 400;
        return InkWell(
          onTap: onPlay,
          borderRadius: BorderRadius.circular(8),
          hoverColor: ZaynifyColors.surfaceHover,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: ultraCompact ? 6 : 10,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: isCurrent
                  ? ZaynifyColors.cyan.withValues(alpha: 0.07)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                if (!ultraCompact) ...[
                  SizedBox(
                    width: 24,
                    child: Center(
                      child: isCurrent
                          ? ZaynifyEqualizerBars(
                              isPlaying: isPlaying,
                              color: ZaynifyColors.cyan,
                              size: 14,
                            )
                          : Text(
                              '$index',
                              style: const TextStyle(
                                color: ZaynifyColors.textTertiary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Stack(
                  alignment: Alignment.center,
                  children: [
                    ZaynifyArtwork(
                      imageUrl: track.coverUrl,
                      width: 42,
                      height: 42,
                      borderRadius: 5,
                      accentColor: track.accentColor,
                    ),
                    if (ultraCompact && isCurrent)
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        alignment: Alignment.center,
                        child: ZaynifyEqualizerBars(
                          isPlaying: isPlaying,
                          color: ZaynifyColors.cyan,
                          size: 14,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 4,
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
                                color: isCurrent
                                    ? ZaynifyColors.cyan
                                    : ZaynifyColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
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
                    ],
                  ),
                ),
                if (showAlbumColumn) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: GestureDetector(
                      onTap: onTapAlbum,
                      child: Text(
                        track.albumTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ZaynifyColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                ],
                if (!ultraCompact) ...[
                  const SizedBox(width: 8),
                  ZaynifyQualityBadge(tier: track.quality, compact: true),
                ],
                const SizedBox(width: 8),
                Text(
                  ZaynifyFormatters.duration(track.duration),
                  style: const TextStyle(
                    color: ZaynifyColors.textTertiary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: 'Add to queue',
                    onPressed: onAddToQueue,
                    icon: const Icon(
                      Icons.playlist_add_rounded,
                      size: 18,
                      color: ZaynifyColors.textSecondary,
                    ),
                  ),
                ),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: isFavorite ? 'Remove from Tracks' : 'Save Track',
                    onPressed: onToggleFavorite,
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 17,
                      color: isFavorite
                          ? ZaynifyColors.cyan
                          : ZaynifyColors.textTertiary,
                    ),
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

class _CollectionVideoCard extends StatelessWidget {
  final ZaynifyVideo video;
  final bool isFavorite;
  final VoidCallback onPlay;
  final VoidCallback onTapArtist;
  final VoidCallback onToggleFavorite;

  const _CollectionVideoCard({
    required this.video,
    required this.isFavorite,
    required this.onPlay,
    required this.onTapArtist,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onPlay,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ZaynifyArtwork(
                    imageUrl: video.thumbnailUrl,
                    borderRadius: 10,
                    accentColor: video.accentColor,
                    fallbackIcon: Icons.play_circle_fill_rounded,
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: ZaynifyVideoBadge(label: video.resolutionLabel),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        ZaynifyFormatters.duration(video.duration),
                        style: const TextStyle(
                          color: ZaynifyColors.textPrimary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.65),
                        border: Border.all(
                          color: ZaynifyColors.cyan.withValues(alpha: 0.6),
                        ),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: ZaynifyColors.cyan,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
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
                        onTap: onTapArtist,
                        child: Text(
                          '${video.artistName} • ${video.category}',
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
                IconButton(
                  tooltip: isFavorite ? 'Unsave video' : 'Save video',
                  onPressed: onToggleFavorite,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                    color: isFavorite
                        ? ZaynifyColors.cyan
                        : ZaynifyColors.textTertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionArtistCard extends StatelessWidget {
  final ZaynifyArtist artist;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _CollectionArtistCard({
    required this.artist,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ZaynifyColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ZaynifyColors.borderSubtle),
          ),
          child: Column(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ZaynifyArtwork(
                    imageUrl: artist.heroImageUrl,
                    circular: true,
                    accentColor: artist.accentColor,
                    fallbackIcon: Icons.person_rounded,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      artist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ZaynifyColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (artist.verified) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.verified_rounded,
                      color: ZaynifyColors.cyan,
                      size: 14,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '${ZaynifyFormatters.compactNumber(artist.monthlyListeners)} listeners',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ZaynifyColors.textTertiary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 26,
                child: TextButton.icon(
                  onPressed: onToggleFavorite,
                  style: TextButton.styleFrom(
                    foregroundColor: isFavorite
                        ? ZaynifyColors.cyan
                        : ZaynifyColors.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 13,
                  ),
                  label: Text(
                    isFavorite ? 'Following' : 'Follow',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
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

class _DownloadedEntityTile extends StatelessWidget {
  final String imageUrl;
  final Color accentColor;
  final String title;
  final String subtitle;
  final AudioQualityTier quality;
  final VoidCallback onTap;
  final VoidCallback onPlay;
  final VoidCallback onRemoveDownload;

  const _DownloadedEntityTile({
    required this.imageUrl,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.quality,
    required this.onTap,
    required this.onPlay,
    required this.onRemoveDownload,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, rowConstraints) {
        final showBadgeInline = rowConstraints.maxWidth >= 370;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: ZaynifyColors.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: ZaynifyColors.borderSubtle),
              ),
              child: Row(
                children: [
                  ZaynifyArtwork(
                    imageUrl: imageUrl,
                    width: 46,
                    height: 46,
                    borderRadius: 6,
                    accentColor: accentColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ZaynifyColors.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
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
                  if (showBadgeInline) ...[
                    const SizedBox(width: 8),
                    ZaynifyQualityBadge(tier: quality, compact: true),
                  ],
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Play now',
                      onPressed: onPlay,
                      icon: const Icon(
                        Icons.play_circle_fill_rounded,
                        color: ZaynifyColors.cyan,
                        size: 23,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Remove offline download',
                      onPressed: onRemoveDownload,
                      icon: const Icon(
                        Icons.download_done_rounded,
                        color: ZaynifyColors.cyan,
                        size: 18,
                      ),
                    ),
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

class _CollectionEmptyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  const _CollectionEmptyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: ZaynifyColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ZaynifyColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ZaynifyColors.cyan.withValues(alpha: 0.12),
            ),
            child: Icon(icon, color: ZaynifyColors.cyan, size: 26),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ZaynifyColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ZaynifyColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              backgroundColor: ZaynifyColors.cyan,
              foregroundColor: ZaynifyColors.pureBlack,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
