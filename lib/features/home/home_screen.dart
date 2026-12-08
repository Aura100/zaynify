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

/// Authentic Zaynify Home screen featuring greeting & HiRes status header,
/// responsive 2-to-4 column quick-access grid, Featured Hero Master Banner,
/// and curated horizontal shelves across mixes, HiRes FLAC tracks, 4K videos,
/// albums, Dolby Atmos playlists, and verified artists.
class ZaynifyHomeScreen extends StatelessWidget {
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const ZaynifyHomeScreen({
    super.key,
    required this.appState,
    required this.player,
  });

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 18) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _playAlbum(ZaynifyAlbum album) {
    final albumTracks = appState.tracksForAlbum(album.id);
    if (albumTracks.isEmpty) return;
    appState.recordRecentTrack(albumTracks.first.id);
    player.playTrack(albumTracks.first, contextQueue: albumTracks);
  }

  void _playPlaylist(ZaynifyPlaylist playlist) {
    final plTracks = appState.tracksForPlaylist(playlist.id);
    if (plTracks.isEmpty) return;
    appState.recordRecentTrack(plTracks.first.id);
    player.playTrack(plTracks.first, contextQueue: plTracks);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, player]),
      builder: (context, _) {
        final mixes =
            appState.editorialPlaylists.where((p) => p.isMix).toList();
        final editorialCurated =
            appState.editorialPlaylists.where((p) => !p.isMix).toList();
        final hiresReferenceTracks = appState.tracks
            .where((t) => t.quality == AudioQualityTier.max)
            .take(5)
            .toList();

        final featuredAlbum =
            appState.getAlbumById('album_obsidian') ?? appState.albums.first;
        final featuredVideo =
            appState.getVideoById('vid_1') ?? appState.videos.first;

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
                  _buildGreetingHeader(innerW),
                  const SizedBox(height: 18),
                  _buildQuickAccessGrid(innerW, mixes),
                  const SizedBox(height: 24),
                  _buildFeaturedHeroBanner(
                    innerW: innerW,
                    featuredAlbum: featuredAlbum,
                    featuredVideo: featuredVideo,
                  ),
                  const SizedBox(height: 32),

                  // 1. Custom Mixes For You
                  _SectionHeader(
                    title: 'Custom Mixes For You',
                    subtitle: 'Personalized daily lossless mixes',
                    onViewAll: appState.openExplore,
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < mixes.length; i++) ...[
                          if (i > 0) const SizedBox(width: 16),
                          ZaynifyPlaylistCard(
                            playlist: mixes[i],
                            width: innerW < 400 ? 156 : 182,
                            onTap: () => appState.openPlaylist(mixes[i].id),
                            onPlay: () => _playPlaylist(mixes[i]),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 34),

                  // 2. HiRes FLAC: Reference Tracks
                  _SectionHeader(
                    title: 'HiRes FLAC: Reference Tracks',
                    subtitle: '24-bit / 192 kHz studio master recordings',
                    badge: const ZaynifyQualityBadge(
                      tier: AudioQualityTier.max,
                      compact: true,
                    ),
                    onViewAll: () => appState.openGenre('cat_hires'),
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
                        for (int i = 0; i < hiresReferenceTracks.length; i++)
                          ZaynifyTrackRow(
                            track: hiresReferenceTracks[i],
                            contextQueue: hiresReferenceTracks,
                            appState: appState,
                            player: player,
                            displayIndex: i + 1,
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 34),

                  // 3. Featured Music Videos & Originals
                  _SectionHeader(
                    title: 'Featured Music Videos & Originals',
                    subtitle: '4K Masters, Live Arena Films & Spatial Concerts',
                    onViewAll: appState.openVideos,
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < appState.videos.length; i++) ...[
                          if (i > 0) const SizedBox(width: 16),
                          ZaynifyVideoCard(
                            video: appState.videos[i],
                            width: innerW < 400 ? 248 : 292,
                            onTap: () => player.playVideo(
                              appState.videos[i],
                              openFullscreen: true,
                            ),
                            onArtistTap: () => appState.openArtist(
                              appState.videos[i].artistId,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 34),

                  // 4. New & Essential Albums
                  _SectionHeader(
                    title: 'New & Essential Albums',
                    subtitle: 'Mastered in HiRes FLAC & Dolby Atmos',
                    onViewAll: appState.openExplore,
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < appState.albums.length; i++) ...[
                          if (i > 0) const SizedBox(width: 16),
                          ZaynifyAlbumCard(
                            album: appState.albums[i],
                            width: innerW < 400 ? 156 : 182,
                            onTap: () =>
                                appState.openAlbum(appState.albums[i].id),
                            onPlay: () => _playAlbum(appState.albums[i]),
                            onArtistTap: () => appState.openArtist(
                              appState.albums[i].artistId,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 34),

                  // 5. Dolby Atmos & Editorial Playlists
                  _SectionHeader(
                    title: 'Dolby Atmos & Editorial Playlists',
                    subtitle: 'Curated by Zaynify sound engineers',
                    badge: const ZaynifyQualityBadge(
                      tier: AudioQualityTier.dolbyAtmos,
                      compact: true,
                    ),
                    onViewAll: () => appState.openGenre('cat_atmos'),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < editorialCurated.length; i++) ...[
                          if (i > 0) const SizedBox(width: 16),
                          ZaynifyPlaylistCard(
                            playlist: editorialCurated[i],
                            width: innerW < 400 ? 156 : 182,
                            onTap: () =>
                                appState.openPlaylist(editorialCurated[i].id),
                            onPlay: () => _playPlaylist(editorialCurated[i]),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 34),

                  // 6. Artists You Should Know
                  _SectionHeader(
                    title: 'Artists You Should Know',
                    subtitle: 'Pioneering sound designers & vocalists on Zaynify',
                    onViewAll: () => appState.openCollection(tabIndex: 3),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < appState.artists.length; i++) ...[
                          if (i > 0) const SizedBox(width: 18),
                          ZaynifyArtistCircleCard(
                            artist: appState.artists[i],
                            width: innerW < 400 ? 132 : 152,
                            onTap: () =>
                                appState.openArtist(appState.artists[i].id),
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

  Widget _buildGreetingHeader(double innerW) {
    final firstName = appState.profile.displayName.split(' ').first;
    final greetingText = '${_greeting()}, $firstName';

    final statusChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ZaynifyColors.goldSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: ZaynifyColors.gold.withValues(alpha: 0.45),
        ),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.graphic_eq_rounded,
            size: 14,
            color: ZaynifyColors.gold,
          ),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              'MAX • 24-bit/192 kHz Ready',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ZaynifyColors.gold,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );

    if (innerW < 540) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greetingText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ZaynifyColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 10),
          statusChip,
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            greetingText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ZaynifyColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
            ),
          ),
        ),
        const SizedBox(width: 12),
        statusChip,
      ],
    );
  }

  Widget _buildQuickAccessGrid(double innerW, List<ZaynifyPlaylist> mixes) {
    final cols = innerW >= 1120
        ? 4
        : innerW >= 760
            ? 3
            : 2;
    const spacing = 10.0;
    final tileWidth = (innerW - spacing * (cols - 1)) / cols;

    final items = <_QuickAccessItem>[
      for (final pl in mixes.take(2))
        _QuickAccessItem(
          title: pl.title,
          coverUrl: pl.coverUrl,
          accentColor: pl.accentColor,
          tag: 'MIX',
          onTap: () => appState.openPlaylist(pl.id),
          onPlay: () => _playPlaylist(pl),
        ),
      for (final alb in appState.albums.take(4))
        _QuickAccessItem(
          title: alb.title,
          coverUrl: alb.coverUrl,
          accentColor: alb.accentColor,
          tag: alb.quality.badgeLabel,
          onTap: () => appState.openAlbum(alb.id),
          onPlay: () => _playAlbum(alb),
        ),
      for (final pl in appState.editorialPlaylists
          .where((p) => !p.isMix)
          .take(2))
        _QuickAccessItem(
          title: pl.title,
          coverUrl: pl.coverUrl,
          accentColor: pl.accentColor,
          tag: pl.qualityBadge?.badgeLabel ?? 'MAX',
          onTap: () => appState.openPlaylist(pl.id),
          onPlay: () => _playPlaylist(pl),
        ),
    ];

    final visibleCount = cols == 3 ? 6 : (cols == 4 ? 8 : 6);
    final visible = items.take(visibleCount).toList();

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        for (final item in visible)
          _QuickAccessPill(
            item: item,
            width: tileWidth,
          ),
      ],
    );
  }

  Widget _buildFeaturedHeroBanner({
    required double innerW,
    required ZaynifyAlbum featuredAlbum,
    required ZaynifyVideo featuredVideo,
  }) {
    final isWide = innerW >= 680;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ZaynifyColors.cyan.withValues(alpha: 0.28),
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ZaynifyColors.cyan.withValues(alpha: 0.20),
            const Color(0xFF0A141A),
            ZaynifyColors.pureBlack,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: ZaynifyColors.cyan.withValues(alpha: 0.10),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(isWide ? 26 : 18),
        child: isWide
            ? Row(
                children: [
                  Expanded(
                    child: _buildHeroTextColumn(
                      featuredAlbum: featuredAlbum,
                      featuredVideo: featuredVideo,
                      compact: false,
                    ),
                  ),
                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: () => appState.openAlbum(featuredAlbum.id),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.55),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ZaynifyArtwork(
                        imageUrl: featuredAlbum.coverUrl,
                        width: innerW >= 960 ? 190 : 160,
                        height: innerW >= 960 ? 190 : 160,
                        borderRadius: 12,
                        accentColor: featuredAlbum.accentColor,
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ZaynifyArtwork(
                        imageUrl: featuredAlbum.coverUrl,
                        width: 68,
                        height: 68,
                        borderRadius: 10,
                        accentColor: featuredAlbum.accentColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: const [
                            Text(
                              'FEATURED MASTER RELEASE',
                              style: TextStyle(
                                color: ZaynifyColors.cyan,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                            ZaynifyQualityBadge(
                              tier: AudioQualityTier.max,
                              compact: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildHeroTextColumn(
                    featuredAlbum: featuredAlbum,
                    featuredVideo: featuredVideo,
                    compact: true,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildHeroTextColumn({
    required ZaynifyAlbum featuredAlbum,
    required ZaynifyVideo featuredVideo,
    required bool compact,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact) ...[
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: const [
              Text(
                'FEATURED MASTER RELEASE',
                style: TextStyle(
                  color: ZaynifyColors.cyan,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
              ZaynifyQualityBadge(tier: AudioQualityTier.max),
            ],
          ),
          const SizedBox(height: 12),
        ],
        GestureDetector(
          onTap: () => appState.openAlbum(featuredAlbum.id),
          child: Text(
            '${featuredAlbum.title} — ${featuredAlbum.artistName}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: ZaynifyColors.textPrimary,
              fontSize: compact ? 21 : 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              height: 1.15,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          featuredAlbum.editorialNote.isNotEmpty
              ? featuredAlbum.editorialNote
              : 'Stream in uncompressed MAX HiRes FLAC (24-bit / 192 kHz) or experience the 4K Live Arena Film.',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: ZaynifyColors.textSecondary,
            fontSize: 13.5,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: () => _playAlbum(featuredAlbum),
              style: FilledButton.styleFrom(
                backgroundColor: ZaynifyColors.textPrimary,
                foregroundColor: ZaynifyColors.pureBlack,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 20),
              label: const Text(
                'Play Master',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => player.playVideo(
                featuredVideo,
                openFullscreen: true,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: ZaynifyColors.cyan,
                backgroundColor: Colors.black.withValues(alpha: 0.35),
                side: BorderSide(
                  color: ZaynifyColors.cyan.withValues(alpha: 0.6),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              icon: const Icon(Icons.videocam_rounded, size: 18),
              label: const Text(
                'Watch Live Film',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickAccessItem {
  final String title;
  final String coverUrl;
  final Color accentColor;
  final String tag;
  final VoidCallback onTap;
  final VoidCallback onPlay;

  const _QuickAccessItem({
    required this.title,
    required this.coverUrl,
    required this.accentColor,
    required this.tag,
    required this.onTap,
    required this.onPlay,
  });
}

class _QuickAccessPill extends StatefulWidget {
  final _QuickAccessItem item;
  final double width;

  const _QuickAccessPill({
    required this.item,
    required this.width,
  });

  @override
  State<_QuickAccessPill> createState() => _QuickAccessPillState();
}

class _QuickAccessPillState extends State<_QuickAccessPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final compact = widget.width < 175;
    final artSize = compact ? 44.0 : 54.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.item.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: widget.width,
          height: artSize,
          decoration: BoxDecoration(
            color: _hovered
                ? ZaynifyColors.surfaceHover
                : ZaynifyColors.surfaceElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hovered
                  ? widget.item.accentColor.withValues(alpha: 0.45)
                  : ZaynifyColors.borderSubtle,
            ),
          ),
          child: Row(
            children: [
              ZaynifyArtwork(
                imageUrl: widget.item.coverUrl,
                width: artSize,
                height: artSize,
                borderRadius: 7,
                accentColor: widget.item.accentColor,
              ),
              SizedBox(width: compact ? 8 : 10),
              Expanded(
                child: Text(
                  widget.item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ZaynifyColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
              if (!compact && _hovered) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: widget.item.onPlay,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: ZaynifyColors.cyan,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: ZaynifyColors.pureBlack,
                      size: 18,
                    ),
                  ),
                ),
              ],
              SizedBox(width: compact ? 6 : 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? badge;
  final VoidCallback? onViewAll;

  const _SectionHeader({
    required this.title,
    this.subtitle,
    this.badge,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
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
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: 8),
                    badge!,
                  ],
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ZaynifyColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (onViewAll != null) ...[
          const SizedBox(width: 8),
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
              foregroundColor: ZaynifyColors.textSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'View All',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: ZaynifyColors.cyan,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
