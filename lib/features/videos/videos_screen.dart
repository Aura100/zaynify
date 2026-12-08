import 'package:material_ui/material_ui.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../data/models/zaynify_models.dart';
import '../../data/state/zaynify_app_state.dart';
import '../player/player_controller.dart';
import '../widgets/media_cards.dart';

/// Dedicated Zaynify Videos & Live Originals hub featuring a 4K Cinema Spotlight
/// banner (Watch Now, Picture-in-Picture, Save Video), category filter pills,
/// responsive multi-column 16:9 grid, and Favorite Videos strip.
class ZaynifyVideosScreen extends StatefulWidget {
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const ZaynifyVideosScreen({
    super.key,
    required this.appState,
    required this.player,
  });

  @override
  State<ZaynifyVideosScreen> createState() => _ZaynifyVideosScreenState();
}

class _ZaynifyVideosScreenState extends State<ZaynifyVideosScreen> {
  static const List<String> _categories = [
    'All',
    'Music Video',
    'Live Session',
    'Zaynify Original',
  ];

  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.appState, widget.player]),
      builder: (context, _) {
        final allVideos = widget.appState.videos;
        final featuredVideo = allVideos.firstWhere(
          (v) => v.resolutionLabel.contains('4K'),
          orElse: () => allVideos.first,
        );
        final isFeaturedSaved =
            widget.appState.isVideoFavorite(featuredVideo.id);

        final filteredVideos = _selectedCategory == 'All'
            ? allVideos
            : allVideos
                .where((v) => v.category == _selectedCategory)
                .toList();

        final favoriteVideos = widget.appState.favoriteVideos;

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final hPad = ZaynifyBreakpoints.horizontalPadding(maxW);
            final innerW = (maxW - hPad * 2).clamp(240.0, 2560.0);

            final rawCols = ZaynifyBreakpoints.gridColumnsForWidth(
              innerW,
              minTileWidth: 280,
            );
            final cols = innerW < 460 ? 1 : rawCols;
            const spacing = 16.0;
            final cardWidth = (innerW - spacing * (cols - 1)) / cols;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 124),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Videos & Live Originals',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ZaynifyColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '4K Masters, Live Arena Concerts & Spatial Concert Films',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ZaynifyColors.textSecondary,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Widescreen Cinema Spotlight Banner
                  _buildCinemaSpotlightBanner(
                    innerW: innerW,
                    video: featuredVideo,
                    isSaved: isFeaturedSaved,
                  ),
                  const SizedBox(height: 28),

                  // Category Filter Pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (int i = 0; i < _categories.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          _VideoCategoryPill(
                            label: _categories[i],
                            selected: _selectedCategory == _categories[i],
                            onTap: () => setState(
                              () => _selectedCategory = _categories[i],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Responsive Multi-Column 16:9 Grid
                  Wrap(
                    spacing: spacing,
                    runSpacing: 22,
                    children: [
                      for (final video in filteredVideos)
                        ZaynifyVideoCard(
                          video: video,
                          width: cardWidth,
                          onTap: () => widget.player.playVideo(
                            video,
                            openFullscreen: true,
                          ),
                          onArtistTap: () =>
                              widget.appState.openArtist(video.artistId),
                        ),
                    ],
                  ),

                  // Favorite Videos Strip
                  if (favoriteVideos.isNotEmpty) ...[
                    const SizedBox(height: 36),
                    Row(
                      children: [
                        const Icon(
                          Icons.favorite_rounded,
                          color: ZaynifyColors.cyan,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Your Saved Videos',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ZaynifyColors.textPrimary,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                        Text(
                          '${favoriteVideos.length} saved',
                          style: const TextStyle(
                            color: ZaynifyColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (int i = 0; i < favoriteVideos.length; i++) ...[
                            if (i > 0) const SizedBox(width: 16),
                            ZaynifyVideoCard(
                              video: favoriteVideos[i],
                              width: innerW < 400 ? 248 : 284,
                              onTap: () => widget.player.playVideo(
                                favoriteVideos[i],
                                openFullscreen: true,
                              ),
                              onArtistTap: () => widget.appState.openArtist(
                                favoriteVideos[i].artistId,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCinemaSpotlightBanner({
    required double innerW,
    required ZaynifyVideo video,
    required bool isSaved,
  }) {
    final compact = innerW < 580;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: video.accentColor.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: video.accentColor.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          children: [
            Positioned.fill(
              child: ZaynifyArtwork(
                imageUrl: video.thumbnailUrl,
                borderRadius: 0,
                accentColor: video.accentColor,
                fallbackIcon: Icons.movie_creation_outlined,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Colors.black.withValues(alpha: 0.28),
                      Colors.black.withValues(alpha: 0.72),
                      ZaynifyColors.pureBlack.withValues(alpha: 0.94),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 18 : 28,
                compact ? 56 : 86,
                compact ? 18 : 28,
                compact ? 20 : 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: ZaynifyColors.goldSurface,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: ZaynifyColors.gold.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Text(
                          video.resolutionLabel,
                          style: const TextStyle(
                            color: ZaynifyColors.gold,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: ZaynifyColors.border),
                        ),
                        child: Text(
                          'CINEMA SPOTLIGHT • ${video.category.toUpperCase()}',
                          style: const TextStyle(
                            color: ZaynifyColors.cyan,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Text(
                      video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ZaynifyColors.textPrimary,
                        fontSize: compact ? 22 : 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.7,
                        height: 1.14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            widget.appState.openArtist(video.artistId),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Text(
                            video.artistName,
                            style: const TextStyle(
                              color: ZaynifyColors.cyan,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '• ${video.releaseYear} • ${ZaynifyFormatters.duration(video.duration)} • ${ZaynifyFormatters.compactNumber(video.viewsCount)} views',
                        style: const TextStyle(
                          color: ZaynifyColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  if (video.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Text(
                        video.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ZaynifyColors.textSecondary,
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () => widget.player.playVideo(
                          video,
                          openFullscreen: true,
                        ),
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
                        icon: const Icon(Icons.play_arrow_rounded, size: 21),
                        label: const Text(
                          'Watch Now',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => widget.player.playVideo(
                          video,
                          openFullscreen: false,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ZaynifyColors.textPrimary,
                          backgroundColor:
                              Colors.black.withValues(alpha: 0.45),
                          side: const BorderSide(color: ZaynifyColors.border),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: const Icon(
                          Icons.picture_in_picture_alt_rounded,
                          size: 18,
                          color: ZaynifyColors.cyan,
                        ),
                        label: const Text(
                          'Picture-in-Picture',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            widget.appState.toggleVideoFavorite(video.id),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isSaved
                              ? ZaynifyColors.cyan
                              : ZaynifyColors.textPrimary,
                          backgroundColor: isSaved
                              ? ZaynifyColors.cyanSurface
                              : Colors.black.withValues(alpha: 0.45),
                          side: BorderSide(
                            color: isSaved
                                ? ZaynifyColors.cyan.withValues(alpha: 0.6)
                                : ZaynifyColors.border,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: Icon(
                          isSaved
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 18,
                        ),
                        label: Text(
                          isSaved ? 'Saved' : 'Save Video',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }
}

class _VideoCategoryPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _VideoCategoryPill({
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
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? ZaynifyColors.cyan : ZaynifyColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? ZaynifyColors.cyan : ZaynifyColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color:
                  selected ? ZaynifyColors.pureBlack : ZaynifyColors.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
