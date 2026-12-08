import 'package:material_ui/material_ui.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../data/models/zaynify_models.dart';
import '../../data/state/zaynify_app_state.dart';
import '../player/player_controller.dart';
import '../widgets/media_cards.dart';
import '../widgets/track_row.dart';

/// Full-bleed widescreen Zaynify Artist Profile screen with Verified Artist hero,
/// Follow & Artist Radio controls, Top Tracks, Releases, Music Videos, Bio,
/// and Fans Also Like shelf.
class ZaynifyArtistScreen extends StatelessWidget {
  final String artistId;
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const ZaynifyArtistScreen({
    super.key,
    required this.artistId,
    required this.appState,
    required this.player,
  });

  List<ZaynifyTrack> _buildArtistTopTracks(ZaynifyArtist artist) {
    final primary = appState.tracksForArtist(artist.id);
    final featured = appState.tracks.where(
      (t) =>
          t.artistId != artist.id &&
          t.featuredArtists.any(
            (f) => f.toLowerCase() == artist.name.toLowerCase(),
          ),
    );
    final combined = <ZaynifyTrack>[...primary, ...featured]
      ..sort((a, b) => b.playCount.compareTo(a.playCount));
    return combined;
  }

  List<ZaynifyTrack> _buildArtistRadioQueue(ZaynifyArtist artist) {
    final own = appState.tracksForArtist(artist.id);
    final others = appState.tracks
        .where((t) => t.artistId != artist.id)
        .toList()
      ..shuffle();
    return [...own, ...others.take(6)];
  }

  void _playAlbum(ZaynifyAlbum album) {
    final list = appState.tracksForAlbum(album.id);
    if (list.isEmpty) return;
    appState.recordRecentTrack(list.first.id);
    player.playTrack(list.first, contextQueue: list);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, player]),
      builder: (context, _) {
        final artist =
            appState.getArtistById(artistId) ?? appState.artists.first;
        final isFollowing = appState.isArtistFavorite(artist.id);
        final topTracks = _buildArtistTopTracks(artist);
        final releases = appState.albumsForArtist(artist.id);
        final artistVideos = appState.videosForArtist(artist.id);
        final fansAlsoLike =
            appState.artists.where((a) => a.id != artist.id).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final hPad = ZaynifyBreakpoints.horizontalPadding(maxW);
            final innerW = (maxW - hPad * 2).clamp(240.0, 2560.0);
            final isCompact = innerW < 560;

            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 124),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Full-bleed Widescreen Hero Banner
                  Stack(
                    children: [
                      Positioned.fill(
                        child: ZaynifyArtwork(
                          imageUrl: artist.heroImageUrl,
                          borderRadius: 0,
                          accentColor: artist.accentColor,
                          fallbackIcon: Icons.person_rounded,
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.0, 0.42, 0.85, 1.0],
                              colors: [
                                Colors.black.withValues(alpha: 0.38),
                                Colors.black.withValues(alpha: 0.58),
                                ZaynifyColors.pureBlack.withValues(alpha: 0.94),
                                ZaynifyColors.pureBlack,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          hPad,
                          isCompact ? 96 : 156,
                          hPad,
                          24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // VERIFIED ARTIST Cyan Badge
                            if (artist.verified)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color:
                                        ZaynifyColors.cyan.withValues(alpha: 0.5),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      size: 14,
                                      color: ZaynifyColors.cyan,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'VERIFIED ARTIST',
                                      style: TextStyle(
                                        color: ZaynifyColors.cyan,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 12),

                            // Large Bold Artist Name
                            Text(
                              artist.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ZaynifyColors.textPrimary,
                                fontSize: isCompact ? 32 : 48,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1.1,
                                height: 1.08,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Monthly Listeners + Genre Tags
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${ZaynifyFormatters.compactNumber(artist.monthlyListeners)} monthly listeners',
                                  style: const TextStyle(
                                    color: ZaynifyColors.textSecondary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                for (final g in artist.genres)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white
                                          .withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.14),
                                      ),
                                    ),
                                    child: Text(
                                      g,
                                      style: const TextStyle(
                                        color: ZaynifyColors.textPrimary,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 22),

                            // Action Bar: Play, Shuffle, Follow / Following, Artist Radio
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                FilledButton.icon(
                                  onPressed: () {
                                    if (topTracks.isEmpty) return;
                                    if (player.shuffleEnabled) {
                                      player.toggleShuffle();
                                    }
                                    appState
                                        .recordRecentTrack(topTracks.first.id);
                                    player.playTrack(
                                      topTracks.first,
                                      contextQueue: topTracks,
                                    );
                                  },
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
                                  icon: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 21,
                                  ),
                                  label: const Text(
                                    'Play',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    if (topTracks.isEmpty) return;
                                    final shuffled =
                                        List<ZaynifyTrack>.from(topTracks)
                                          ..shuffle();
                                    if (!player.shuffleEnabled) {
                                      player.toggleShuffle();
                                    }
                                    appState
                                        .recordRecentTrack(shuffled.first.id);
                                    player.playTrack(
                                      shuffled.first,
                                      contextQueue: shuffled,
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: ZaynifyColors.textPrimary,
                                    backgroundColor:
                                        Colors.black.withValues(alpha: 0.35),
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
                                  icon: const Icon(
                                    Icons.shuffle_rounded,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Shuffle',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      appState.toggleArtistFavorite(artist.id),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: isFollowing
                                        ? ZaynifyColors.cyan
                                        : ZaynifyColors.textPrimary,
                                    backgroundColor: isFollowing
                                        ? ZaynifyColors.cyanSurface
                                        : Colors.black.withValues(alpha: 0.35),
                                    side: BorderSide(
                                      color: isFollowing
                                          ? ZaynifyColors.cyan
                                              .withValues(alpha: 0.65)
                                          : ZaynifyColors.border,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  icon: Icon(
                                    isFollowing
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    isFollowing ? 'Following' : 'Follow',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    final radioQueue =
                                        _buildArtistRadioQueue(artist);
                                    if (radioQueue.isEmpty) return;
                                    appState
                                        .recordRecentTrack(radioQueue.first.id);
                                    player.playTrack(
                                      radioQueue.first,
                                      contextQueue: radioQueue,
                                    );
                                    ScaffoldMessenger.maybeOf(context)
                                        ?.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Started ${artist.name} Artist Radio',
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: ZaynifyColors.textPrimary,
                                    backgroundColor:
                                        Colors.black.withValues(alpha: 0.35),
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
                                  icon: const Icon(
                                    Icons.sensors_rounded,
                                    size: 18,
                                    color: ZaynifyColors.cyan,
                                  ),
                                  label: const Text(
                                    'Artist Radio',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Top Tracks
                        const Text(
                          'Top Tracks',
                          style: TextStyle(
                            color: ZaynifyColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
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
                              for (int i = 0; i < topTracks.length; i++)
                                ZaynifyTrackRow(
                                  track: topTracks[i],
                                  contextQueue: topTracks,
                                  appState: appState,
                                  player: player,
                                  displayIndex: i + 1,
                                ),
                            ],
                          ),
                        ),

                        // 2. Releases
                        if (releases.isNotEmpty) ...[
                          const SizedBox(height: 34),
                          const Text(
                            'Releases',
                            style: TextStyle(
                              color: ZaynifyColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int i = 0; i < releases.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 16),
                                  ZaynifyAlbumCard(
                                    album: releases[i],
                                    width: innerW < 400 ? 156 : 184,
                                    onTap: () =>
                                        appState.openAlbum(releases[i].id),
                                    onPlay: () => _playAlbum(releases[i]),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],

                        // 3. Music Videos
                        if (artistVideos.isNotEmpty) ...[
                          const SizedBox(height: 34),
                          const Text(
                            'Music Videos',
                            style: TextStyle(
                              color: ZaynifyColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int i = 0;
                                    i < artistVideos.length;
                                    i++) ...[
                                  if (i > 0) const SizedBox(width: 16),
                                  ZaynifyVideoCard(
                                    video: artistVideos[i],
                                    width: innerW < 400 ? 248 : 296,
                                    onTap: () => player.playVideo(
                                      artistVideos[i],
                                      openFullscreen: true,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],

                        // 4. Editorial Bio Card
                        const SizedBox(height: 34),
                        Text(
                          'About ${artist.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ZaynifyColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color:
                                  artist.accentColor.withValues(alpha: 0.25),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                artist.accentColor.withValues(alpha: 0.12),
                                ZaynifyColors.surface,
                              ],
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ZaynifyArtwork(
                                    imageUrl: artist.avatarUrl,
                                    width: 44,
                                    height: 44,
                                    circular: true,
                                    accentColor: artist.accentColor,
                                    fallbackIcon: Icons.person_rounded,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Zaynify EDITORIAL BIOGRAPHY',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: ZaynifyColors.cyan,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${ZaynifyFormatters.compactNumber(artist.monthlyListeners)} Monthly Listeners',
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
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                artist.bio,
                                style: const TextStyle(
                                  color: ZaynifyColors.textPrimary,
                                  fontSize: 14,
                                  height: 1.55,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 5. Fans Also Like
                        if (fansAlsoLike.isNotEmpty) ...[
                          const SizedBox(height: 34),
                          const Text(
                            'Fans Also Like',
                            style: TextStyle(
                              color: ZaynifyColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int i = 0;
                                    i < fansAlsoLike.length;
                                    i++) ...[
                                  if (i > 0) const SizedBox(width: 18),
                                  ZaynifyArtistCircleCard(
                                    artist: fansAlsoLike[i],
                                    width: innerW < 400 ? 132 : 150,
                                    onTap: () => appState
                                        .openArtist(fansAlsoLike[i].id),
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
