import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/models/zaynify_models.dart';
import '../../data/state/zaynify_app_state.dart';
import '../player/player_controller.dart';
import '../widgets/media_cards.dart';
import '../widgets/track_row.dart';

/// Zaynify Explore & Live Multi-Entity Search Screen.
class ZaynifyExploreScreen extends StatelessWidget {
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const ZaynifyExploreScreen({
    super.key,
    required this.appState,
    required this.player,
  });

  static const List<String> _filters = [
    'All',
    'Tracks',
    'Albums',
    'Artists',
    'Videos',
    'Playlists',
  ];

  void _playAlbum(ZaynifyAlbum album) {
    final list = appState.tracksForAlbum(album.id);
    if (list.isEmpty) return;
    appState.recordRecentTrack(list.first.id);
    player.playTrack(list.first, contextQueue: list);
  }

  void _playPlaylist(ZaynifyPlaylist playlist) {
    final list = appState.tracksForPlaylist(playlist.id);
    if (list.isEmpty) return;
    appState.recordRecentTrack(list.first.id);
    player.playTrack(list.first, contextQueue: list);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, player]),
      builder: (context, _) {
        final rawQuery = appState.searchQuery.trim();
        final activeFilter = appState.searchFilter;

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final hPad = ZaynifyBreakpoints.horizontalPadding(maxW);
            final innerW = (maxW - hPad * 2).clamp(240.0, 2560.0);

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 124),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Explore',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ZaynifyColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Prominent Zaynify Search Input Bar
                  _ExploreSearchBar(appState: appState),
                  const SizedBox(height: 14),

                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (int i = 0; i < _filters.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          _FilterChipPill(
                            label: _filters[i],
                            selected: activeFilter == _filters[i],
                            onTap: () => appState.setSearchFilter(_filters[i]),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  if (rawQuery.isNotEmpty)
                    _buildSearchResults(
                      query: rawQuery,
                      filter: activeFilter,
                      innerW: innerW,
                    )
                  else
                    _buildDiscoveryBrowse(innerW),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSearchResults({
    required String query,
    required String filter,
    required double innerW,
  }) {
    final q = query.toLowerCase();

    final matchedTracks = appState.tracks.where((t) {
      return t.title.toLowerCase().contains(q) ||
          t.artistName.toLowerCase().contains(q) ||
          t.albumTitle.toLowerCase().contains(q) ||
          t.featuredArtists.any((f) => f.toLowerCase().contains(q));
    }).toList();

    final matchedArtists = appState.artists.where((a) {
      return a.name.toLowerCase().contains(q) ||
          a.genres.any((g) => g.toLowerCase().contains(q));
    }).toList();

    final matchedAlbums = appState.albums.where((a) {
      return a.title.toLowerCase().contains(q) ||
          a.artistName.toLowerCase().contains(q);
    }).toList();

    final matchedVideos = appState.videos.where((v) {
      return v.title.toLowerCase().contains(q) ||
          v.artistName.toLowerCase().contains(q) ||
          v.category.toLowerCase().contains(q);
    }).toList();

    final matchedPlaylists = appState.allPlaylists.where((p) {
      return p.title.toLowerCase().contains(q) ||
          p.subtitle.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
    }).toList();

    final showTracks = filter == 'All' || filter == 'Tracks';
    final showArtists = filter == 'All' || filter == 'Artists';
    final showAlbums = filter == 'All' || filter == 'Albums';
    final showVideos = filter == 'All' || filter == 'Videos';
    final showPlaylists = filter == 'All' || filter == 'Playlists';

    final hasAny = (showTracks && matchedTracks.isNotEmpty) ||
        (showArtists && matchedArtists.isNotEmpty) ||
        (showAlbums && matchedAlbums.isNotEmpty) ||
        (showVideos && matchedVideos.isNotEmpty) ||
        (showPlaylists && matchedPlaylists.isNotEmpty);

    if (!hasAny) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        decoration: BoxDecoration(
          color: ZaynifyColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ZaynifyColors.borderSubtle),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.search_off_rounded,
              color: ZaynifyColors.textTertiary,
              size: 46,
            ),
            const SizedBox(height: 14),
            Text(
              'No matches found for "$query"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ZaynifyColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              filter == 'All'
                  ? 'Try searching for an artist, HiRes track, album, or music video.'
                  : 'No results in $filter. Switch to "All" to search the entire Zaynify catalog.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ZaynifyColors.textSecondary,
                fontSize: 13,
              ),
            ),
            if (filter != 'All') ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => appState.setSearchFilter('All'),
                child: const Text('Show All Categories'),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Result Hero Card on 'All'
        if (filter == 'All') ...[
          _buildTopResultSection(
            innerW: innerW,
            matchedArtists: matchedArtists,
            matchedTracks: matchedTracks,
            matchedAlbums: matchedAlbums,
            matchedVideos: matchedVideos,
            matchedPlaylists: matchedPlaylists,
          ),
          const SizedBox(height: 28),
        ],

        if (showTracks && matchedTracks.isNotEmpty) ...[
          _ExploreSectionTitle(
            title: 'Tracks',
            count: matchedTracks.length,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: ZaynifyColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ZaynifyColors.borderSubtle),
            ),
            child: Column(
              children: [
                for (int i = 0;
                    i <
                        (filter == 'Tracks'
                            ? matchedTracks.length
                            : math.min(6, matchedTracks.length));
                    i++)
                  ZaynifyTrackRow(
                    track: matchedTracks[i],
                    contextQueue: matchedTracks,
                    appState: appState,
                    player: player,
                    displayIndex: i + 1,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
        ],

        if (showArtists && matchedArtists.isNotEmpty) ...[
          _ExploreSectionTitle(
            title: 'Artists',
            count: matchedArtists.length,
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < matchedArtists.length; i++) ...[
                  if (i > 0) const SizedBox(width: 18),
                  ZaynifyArtistCircleCard(
                    artist: matchedArtists[i],
                    width: innerW < 400 ? 132 : 150,
                    onTap: () => appState.openArtist(matchedArtists[i].id),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),
        ],

        if (showAlbums && matchedAlbums.isNotEmpty) ...[
          _ExploreSectionTitle(
            title: 'Albums',
            count: matchedAlbums.length,
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < matchedAlbums.length; i++) ...[
                  if (i > 0) const SizedBox(width: 16),
                  ZaynifyAlbumCard(
                    album: matchedAlbums[i],
                    width: innerW < 400 ? 156 : 180,
                    onTap: () => appState.openAlbum(matchedAlbums[i].id),
                    onPlay: () => _playAlbum(matchedAlbums[i]),
                    onArtistTap: () =>
                        appState.openArtist(matchedAlbums[i].artistId),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),
        ],

        if (showVideos && matchedVideos.isNotEmpty) ...[
          _ExploreSectionTitle(
            title: 'Videos',
            count: matchedVideos.length,
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < matchedVideos.length; i++) ...[
                  if (i > 0) const SizedBox(width: 16),
                  ZaynifyVideoCard(
                    video: matchedVideos[i],
                    width: innerW < 400 ? 248 : 290,
                    onTap: () => player.playVideo(
                      matchedVideos[i],
                      openFullscreen: true,
                    ),
                    onArtistTap: () =>
                        appState.openArtist(matchedVideos[i].artistId),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),
        ],

        if (showPlaylists && matchedPlaylists.isNotEmpty) ...[
          _ExploreSectionTitle(
            title: 'Playlists',
            count: matchedPlaylists.length,
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < matchedPlaylists.length; i++) ...[
                  if (i > 0) const SizedBox(width: 16),
                  ZaynifyPlaylistCard(
                    playlist: matchedPlaylists[i],
                    width: innerW < 400 ? 156 : 180,
                    onTap: () => appState.openPlaylist(matchedPlaylists[i].id),
                    onPlay: () => _playPlaylist(matchedPlaylists[i]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTopResultSection({
    required double innerW,
    required List<ZaynifyArtist> matchedArtists,
    required List<ZaynifyTrack> matchedTracks,
    required List<ZaynifyAlbum> matchedAlbums,
    required List<ZaynifyVideo> matchedVideos,
    required List<ZaynifyPlaylist> matchedPlaylists,
  }) {
    late final String badge;
    late final String title;
    late final String subtitle;
    late final String imageUrl;
    late final bool circular;
    late final Color accent;
    late final VoidCallback onOpen;
    late final VoidCallback onPlay;

    if (matchedArtists.isNotEmpty) {
      final a = matchedArtists.first;
      final artistTracks = appState.tracksForArtist(a.id);
      badge = 'VERIFIED ARTIST';
      title = a.name;
      subtitle = a.genres.join(' • ');
      imageUrl = a.heroImageUrl;
      circular = true;
      accent = a.accentColor;
      onOpen = () => appState.openArtist(a.id);
      onPlay = () {
        if (artistTracks.isNotEmpty) {
          player.playTrack(artistTracks.first, contextQueue: artistTracks);
        } else {
          appState.openArtist(a.id);
        }
      };
    } else if (matchedTracks.isNotEmpty) {
      final t = matchedTracks.first;
      badge = 'TRACK • ${t.quality.badgeLabel}';
      title = t.title.trim();
      subtitle = '${t.fullArtistLine} • ${t.albumTitle}';
      imageUrl = t.coverUrl;
      circular = false;
      accent = t.accentColor;
      onOpen = () => appState.openAlbum(t.albumId);
      onPlay = () => player.playTrack(t, contextQueue: matchedTracks);
    } else if (matchedAlbums.isNotEmpty) {
      final alb = matchedAlbums.first;
      badge = '${alb.releaseType.toUpperCase()} • ${alb.quality.badgeLabel}';
      title = alb.title;
      subtitle = '${alb.artistName} • ${alb.releaseYear}';
      imageUrl = alb.coverUrl;
      circular = false;
      accent = alb.accentColor;
      onOpen = () => appState.openAlbum(alb.id);
      onPlay = () => _playAlbum(alb);
    } else if (matchedVideos.isNotEmpty) {
      final vid = matchedVideos.first;
      badge = 'VIDEO • ${vid.resolutionLabel}';
      title = vid.title;
      subtitle = '${vid.artistName} • ${vid.category}';
      imageUrl = vid.thumbnailUrl;
      circular = false;
      accent = vid.accentColor;
      onOpen = () => player.playVideo(vid, openFullscreen: true);
      onPlay = () => player.playVideo(vid, openFullscreen: true);
    } else {
      final pl = matchedPlaylists.first;
      badge = pl.isMix ? 'MIX' : 'PLAYLIST';
      title = pl.title;
      subtitle = pl.subtitle.isNotEmpty ? pl.subtitle : pl.description;
      imageUrl = pl.coverUrl;
      circular = false;
      accent = pl.accentColor;
      onOpen = () => appState.openPlaylist(pl.id);
      onPlay = () => _playPlaylist(pl);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Top Result',
          style: TextStyle(
            color: ZaynifyColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: onOpen,
          child: Container(
            width: innerW >= 780 ? 460 : double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: 0.18),
                  ZaynifyColors.surfaceElevated,
                ],
              ),
            ),
            child: Row(
              children: [
                ZaynifyArtwork(
                  imageUrl: imageUrl,
                  width: innerW < 380 ? 72 : 88,
                  height: innerW < 380 ? 72 : 88,
                  circular: circular,
                  borderRadius: 10,
                  accentColor: accent,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        badge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: accent,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ZaynifyColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ZaynifyColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: onPlay,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: ZaynifyColors.cyan,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: ZaynifyColors.pureBlack,
                      size: 26,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDiscoveryBrowse(double innerW) {
    final cols = ZaynifyBreakpoints.gridColumnsForWidth(
      innerW,
      minTileWidth: 215,
    ).clamp(2, 4);
    const spacing = 12.0;
    final tileWidth = (innerW - spacing * (cols - 1)) / cols;

    // Top 8 tracks sorted by playCount
    final topChartTracks = List<ZaynifyTrack>.from(appState.tracks)
      ..sort((a, b) => b.playCount.compareTo(a.playCount));
    final chartTop8 = topChartTracks.take(8).toList();

    final isWideSpotlight = innerW >= 680;
    final spotlightWidth =
        isWideSpotlight ? (innerW - 16) / 2 : innerW;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Moods & Sound Formats Grid
        const Text(
          'Moods & Sound Formats',
          style: TextStyle(
            color: ZaynifyColors.textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Browse by HiRes quality format, spatial soundstage, or genre',
          style: TextStyle(
            color: ZaynifyColors.textSecondary,
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final genre in appState.genres)
              _GenreTileCard(
                genre: genre,
                width: tileWidth,
                onTap: () => appState.openGenre(genre.id),
              ),
          ],
        ),

        const SizedBox(height: 34),

        // 2. Zaynify Top Tracks Chart (1..8)
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Zaynify Top Tracks Chart',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ZaynifyColors.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Most streamed lossless & HiRes tracks today',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ZaynifyColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () {
                if (chartTop8.isNotEmpty) {
                  appState.recordRecentTrack(chartTop8.first.id);
                  player.playTrack(chartTop8.first, contextQueue: chartTop8);
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: ZaynifyColors.cyan,
                side: BorderSide(
                  color: ZaynifyColors.cyan.withValues(alpha: 0.45),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text(
                'Play Chart',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: ZaynifyColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ZaynifyColors.borderSubtle),
          ),
          child: Column(
            children: [
              for (int i = 0; i < chartTop8.length; i++)
                ZaynifyTrackRow(
                  track: chartTop8[i],
                  contextQueue: chartTop8,
                  appState: appState,
                  player: player,
                  displayIndex: i + 1,
                ),
            ],
          ),
        ),

        const SizedBox(height: 34),

        // 3. Zaynify Masters & Spatial Spotlight Cards
        const Text(
          'Zaynify Masters & Spatial Spotlight',
          style: TextStyle(
            color: ZaynifyColors.textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _FormatSpotlightCard(
              width: spotlightWidth,
              tier: AudioQualityTier.max,
              title: 'MAX • HiRes FLAC Studio Masters',
              description:
                  'Experience bit-perfect studio masters up to 24-bit, 192 kHz with zero lossy compression.',
              coverUrl: 'assets/images/albums/analog_tape.png',
              ctaLabel: 'Explore HiRes Masters',
              onTap: () => appState.openGenre('cat_hires'),
            ),
            _FormatSpotlightCard(
              width: spotlightWidth,
              tier: AudioQualityTier.dolbyAtmos,
              title: 'Dolby Atmos • 3D Spatial Soundstage',
              description:
                  'Object-based spatial mixes placing every instrument around you with pinpoint depth.',
              coverUrl: 'assets/images/albums/symphony_noir.png',
              ctaLabel: 'Explore Dolby Atmos',
              onTap: () => appState.openGenre('cat_atmos'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExploreSearchBar extends StatefulWidget {
  final ZaynifyAppState appState;

  const _ExploreSearchBar({required this.appState});

  @override
  State<_ExploreSearchBar> createState() => _ExploreSearchBarState();
}

class _ExploreSearchBarState extends State<_ExploreSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.appState.searchQuery);
    widget.appState.addListener(_syncFromAppState);
  }

  void _syncFromAppState() {
    final target = widget.appState.searchQuery;
    if (_controller.text != target) {
      _controller.value = TextEditingValue(
        text: target,
        selection: TextSelection.collapsed(offset: target.length),
      );
    }
  }

  @override
  void dispose() {
    widget.appState.removeListener(_syncFromAppState);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = widget.appState.searchQuery.isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        color: ZaynifyColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasQuery
              ? ZaynifyColors.cyan.withValues(alpha: 0.55)
              : ZaynifyColors.border,
        ),
      ),
      child: TextField(
        controller: _controller,
        onChanged: widget.appState.setSearchQuery,
        style: const TextStyle(
          color: ZaynifyColors.textPrimary,
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: 'Search artists, HiRes tracks, albums, 4K videos...',
          hintStyle: const TextStyle(
            color: ZaynifyColors.textTertiary,
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: ZaynifyColors.textSecondary,
            size: 21,
          ),
          suffixIcon: hasQuery
              ? IconButton(
                  tooltip: 'Clear search',
                  onPressed: () {
                    _controller.clear();
                    widget.appState.setSearchQuery('');
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    color: ZaynifyColors.textSecondary,
                    size: 19,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipPill({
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? ZaynifyColors.textPrimary : ZaynifyColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? ZaynifyColors.textPrimary : ZaynifyColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color:
                  selected ? ZaynifyColors.pureBlack : ZaynifyColors.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _GenreTileCard extends StatefulWidget {
  final ZaynifyGenreCategory genre;
  final double width;
  final VoidCallback onTap;

  const _GenreTileCard({
    required this.genre,
    required this.width,
    required this.onTap,
  });

  @override
  State<_GenreTileCard> createState() => _GenreTileCardState();
}

class _GenreTileCardState extends State<_GenreTileCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final g = widget.genre;
    final compact = widget.width < 165;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: widget.width,
          height: compact ? 88 : 98,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered
                  ? g.accentColor.withValues(alpha: 0.7)
                  : g.accentColor.withValues(alpha: 0.25),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                g.accentColor.withValues(alpha: _hovered ? 0.30 : 0.20),
                ZaynifyColors.surfaceElevated,
              ],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Stack(
              children: [
                if (!compact)
                  Positioned(
                    right: -10,
                    bottom: -10,
                    child: Transform.rotate(
                      angle: 0.22,
                      child: Opacity(
                        opacity: 0.72,
                        child: ZaynifyArtwork(
                          imageUrl: g.coverUrl,
                          width: 68,
                          height: 68,
                          borderRadius: 8,
                          accentColor: g.accentColor,
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.all(compact ? 11 : 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        g.icon,
                        size: 20,
                        color: g.accentColor,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ZaynifyColors.textPrimary,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            g.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ZaynifyColors.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ],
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

class _FormatSpotlightCard extends StatelessWidget {
  final double width;
  final AudioQualityTier tier;
  final String title;
  final String description;
  final String coverUrl;
  final String ctaLabel;
  final VoidCallback onTap;

  const _FormatSpotlightCard({
    required this.width,
    required this.tier,
    required this.title,
    required this.description,
    required this.coverUrl,
    required this.ctaLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = tier.accentColor;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.35)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: 0.18),
              ZaynifyColors.surface,
              ZaynifyColors.pureBlack,
            ],
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZaynifyQualityBadge(tier: tier),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ZaynifyColors.textPrimary,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ZaynifyColors.textSecondary,
                      fontSize: 12.5,
                      height: 1.38,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          ctaLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: accent,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: accent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (width >= 310) ...[
              const SizedBox(width: 14),
              ZaynifyArtwork(
                imageUrl: coverUrl,
                width: 82,
                height: 82,
                borderRadius: 10,
                accentColor: accent,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExploreSectionTitle extends StatelessWidget {
  final String title;
  final int count;

  const _ExploreSectionTitle({
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ZaynifyColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: ZaynifyColors.surfaceActive,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              color: ZaynifyColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// Accent-colored Zaynify Genre / Sound Format Detail Screen.
class ZaynifyGenreDetailScreen extends StatelessWidget {
  final String genreId;
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const ZaynifyGenreDetailScreen({
    super.key,
    required this.genreId,
    required this.appState,
    required this.player,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, player]),
      builder: (context, _) {
        final genre = appState.getGenreById(genreId) ?? appState.genres.first;
        final tracks = appState.tracksForGenre(genre.id);
        final trackAlbumIds = tracks.map((t) => t.albumId).toSet();
        final relatedAlbums = appState.albums
            .where((a) => trackAlbumIds.contains(a.id))
            .toList();
        final trackIdSet = tracks.map((t) => t.id).toSet();
        final relatedPlaylists = appState.editorialPlaylists
            .where((p) => p.trackIds.any(trackIdSet.contains))
            .toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final hPad = ZaynifyBreakpoints.horizontalPadding(maxW);
            final innerW = (maxW - hPad * 2).clamp(240.0, 2560.0);

            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 124),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Genre Hero Header
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 28),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          genre.accentColor.withValues(alpha: 0.30),
                          ZaynifyColors.pureBlack,
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            if (appState.canGoBack) {
                              appState.goBack();
                            } else {
                              appState.openExplore();
                            }
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: ZaynifyColors.textSecondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(Icons.arrow_back_rounded, size: 17),
                          label: const Text(
                            'Explore',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: innerW < 400 ? 64 : 84,
                              height: innerW < 400 ? 64 : 84,
                              decoration: BoxDecoration(
                                color: genre.accentColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color:
                                      genre.accentColor.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Icon(
                                genre.icon,
                                color: genre.accentColor,
                                size: innerW < 400 ? 30 : 38,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Zaynify SOUND FORMAT & GENRE',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: genre.accentColor,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    genre.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: ZaynifyColors.textPrimary,
                                      fontSize: innerW < 440 ? 24 : 34,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.7,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${genre.subtitle} • ${tracks.length} curated tracks',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: ZaynifyColors.textSecondary,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: () {
                                if (tracks.isEmpty) return;
                                if (player.shuffleEnabled) {
                                  player.toggleShuffle();
                                }
                                appState.recordRecentTrack(tracks.first.id);
                                player.playTrack(
                                  tracks.first,
                                  contextQueue: tracks,
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: ZaynifyColors.textPrimary,
                                foregroundColor: ZaynifyColors.pureBlack,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                size: 20,
                              ),
                              label: const Text(
                                'Play All',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                if (tracks.isEmpty) return;
                                final shuffled = List<ZaynifyTrack>.from(tracks)
                                  ..shuffle();
                                if (!player.shuffleEnabled) {
                                  player.toggleShuffle();
                                }
                                appState.recordRecentTrack(shuffled.first.id);
                                player.playTrack(
                                  shuffled.first,
                                  contextQueue: shuffled,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: ZaynifyColors.textPrimary,
                                side: const BorderSide(
                                  color: ZaynifyColors.border,
                                ),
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
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Featured Tracks',
                          style: TextStyle(
                            color: ZaynifyColors.textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: ZaynifyColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ZaynifyColors.borderSubtle),
                          ),
                          child: Column(
                            children: [
                              for (int i = 0; i < tracks.length; i++)
                                ZaynifyTrackRow(
                                  track: tracks[i],
                                  contextQueue: tracks,
                                  appState: appState,
                                  player: player,
                                  displayIndex: i + 1,
                                ),
                            ],
                          ),
                        ),

                        if (relatedAlbums.isNotEmpty) ...[
                          const SizedBox(height: 30),
                          const Text(
                            'Essential Releases',
                            style: TextStyle(
                              color: ZaynifyColors.textPrimary,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int i = 0;
                                    i < relatedAlbums.length;
                                    i++) ...[
                                  if (i > 0) const SizedBox(width: 16),
                                  ZaynifyAlbumCard(
                                    album: relatedAlbums[i],
                                    width: innerW < 400 ? 156 : 180,
                                    onTap: () => appState
                                        .openAlbum(relatedAlbums[i].id),
                                    onPlay: () {
                                      final albTracks = appState.tracksForAlbum(
                                        relatedAlbums[i].id,
                                      );
                                      if (albTracks.isNotEmpty) {
                                        player.playTrack(
                                          albTracks.first,
                                          contextQueue: albTracks,
                                        );
                                      }
                                    },
                                    onArtistTap: () => appState.openArtist(
                                      relatedAlbums[i].artistId,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],

                        if (relatedPlaylists.isNotEmpty) ...[
                          const SizedBox(height: 30),
                          const Text(
                            'Curated Playlists',
                            style: TextStyle(
                              color: ZaynifyColors.textPrimary,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int i = 0;
                                    i < relatedPlaylists.length;
                                    i++) ...[
                                  if (i > 0) const SizedBox(width: 16),
                                  ZaynifyPlaylistCard(
                                    playlist: relatedPlaylists[i],
                                    width: innerW < 400 ? 156 : 180,
                                    onTap: () => appState
                                        .openPlaylist(relatedPlaylists[i].id),
                                    onPlay: () {
                                      final plTracks =
                                          appState.tracksForPlaylist(
                                        relatedPlaylists[i].id,
                                      );
                                      if (plTracks.isNotEmpty) {
                                        player.playTrack(
                                          plTracks.first,
                                          contextQueue: plTracks,
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ],
                            ),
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
