import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/models/zaynify_models.dart';

/// Responsive hover-animated Zaynify square Album Card with floating Play button
/// and HiRes/Spatial quality badge.
class ZaynifyAlbumCard extends StatefulWidget {
  final ZaynifyAlbum album;
  final VoidCallback onTap;
  final VoidCallback onPlay;
  final double width;
  final VoidCallback? onArtistTap;

  const ZaynifyAlbumCard({
    super.key,
    required this.album,
    required this.onTap,
    required this.onPlay,
    this.width = 176,
    this.onArtistTap,
  });

  @override
  State<ZaynifyAlbumCard> createState() => _ZaynifyAlbumCardState();
}

class _ZaynifyAlbumCardState extends State<ZaynifyAlbumCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : widget.width;
        final coverSize = constraints.maxHeight.isFinite
            ? math
                .min(effectiveWidth, constraints.maxHeight - 54)
                .clamp(48.0, effectiveWidth)
            : effectiveWidth;

        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: widget.onTap,
            child: SizedBox(
              width: effectiveWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: effectiveWidth,
                    height: coverSize,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: _hovered
                                    ? widget.album.accentColor
                                        .withValues(alpha: 0.24)
                                    : Colors.black.withValues(alpha: 0.35),
                                blurRadius: _hovered ? 18 : 10,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ZaynifyArtwork(
                            imageUrl: widget.album.coverUrl,
                            width: effectiveWidth,
                            height: coverSize,
                            borderRadius: 8,
                            accentColor: widget.album.accentColor,
                          ),
                        ),
                        // Dark hover scrim
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 160),
                          opacity: _hovered ? 1.0 : 0.0,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.08),
                                  Colors.black.withValues(alpha: 0.55),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Top-left Quality Badge
                        Positioned(
                          top: 8,
                          left: 8,
                          child: ZaynifyQualityBadge(
                            tier: widget.album.quality,
                            compact: true,
                          ),
                        ),
                        // Floating Hover Play Button
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: AnimatedSlide(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            offset: _hovered
                                ? Offset.zero
                                : const Offset(0, 0.22),
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 160),
                              opacity: _hovered ? 1.0 : 0.0,
                              child: GestureDetector(
                                onTap: widget.onPlay,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: ZaynifyColors.textPrimary,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.45),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow_rounded,
                                    color: ZaynifyColors.pureBlack,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.album.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _hovered
                                ? ZaynifyColors.cyan
                                : ZaynifyColors.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (widget.album.explicit) ...[
                        const SizedBox(width: 5),
                        const ZaynifyExplicitBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  GestureDetector(
                    onTap: widget.onArtistTap ?? widget.onTap,
                    child: Text(
                      '${widget.album.artistName} • ${widget.album.releaseYear}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ZaynifyColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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

/// Responsive hover-animated Zaynify square Playlist / Mix Card with subtle
/// accent bottom glow bar, `MIX` or `MAX` corner tag, title, and 2-line
/// ellipsized subtitle.
class ZaynifyPlaylistCard extends StatefulWidget {
  final ZaynifyPlaylist playlist;
  final VoidCallback onTap;
  final VoidCallback onPlay;
  final double width;

  const ZaynifyPlaylistCard({
    super.key,
    required this.playlist,
    required this.onTap,
    required this.onPlay,
    this.width = 176,
  });

  @override
  State<ZaynifyPlaylistCard> createState() => _ZaynifyPlaylistCardState();
}

class _ZaynifyPlaylistCardState extends State<ZaynifyPlaylistCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final pl = widget.playlist;
    final tagLabel = pl.isMix
        ? 'MIX'
        : (pl.qualityBadge?.badgeLabel ?? (pl.isEditorial ? 'MAX' : 'CUSTOM'));
    final tagColor = pl.isMix
        ? pl.accentColor
        : (pl.qualityBadge?.accentColor ?? ZaynifyColors.gold);
    final subtitleText =
        pl.subtitle.trim().isNotEmpty ? pl.subtitle : pl.description;

    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : widget.width;
        final coverSize = constraints.maxHeight.isFinite
            ? math
                .min(effectiveWidth, constraints.maxHeight - 66)
                .clamp(48.0, effectiveWidth)
            : effectiveWidth;

        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: widget.onTap,
            child: SizedBox(
              width: effectiveWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: effectiveWidth,
                    height: coverSize,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ZaynifyArtwork(
                          imageUrl: pl.coverUrl,
                          width: effectiveWidth,
                          height: coverSize,
                          borderRadius: 8,
                          accentColor: pl.accentColor,
                          fallbackIcon: Icons.queue_music_rounded,
                        ),
                        // Subtle bottom gradient & accent bottom glow bar
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(8),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  height: 36,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        pl.accentColor.withValues(alpha: 0.30),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  height: 3.5,
                                  decoration: BoxDecoration(
                                    color: pl.accentColor,
                                    boxShadow: [
                                      BoxShadow(
                                        color: pl.accentColor
                                            .withValues(alpha: 0.7),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Corner Tag (`MIX` or `MAX` / tier)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6.5,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.76),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: tagColor.withValues(alpha: 0.65),
                                width: 0.9,
                              ),
                            ),
                            child: Text(
                              tagLabel,
                              style: TextStyle(
                                color: tagColor,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                        // Hover Play Button
                        Positioned(
                          right: 10,
                          bottom: 12,
                          child: AnimatedSlide(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            offset: _hovered
                                ? Offset.zero
                                : const Offset(0, 0.22),
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 160),
                              opacity: _hovered ? 1.0 : 0.0,
                              child: GestureDetector(
                                onTap: widget.onPlay,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: ZaynifyColors.cyan,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.45),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow_rounded,
                                    color: ZaynifyColors.pureBlack,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    pl.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _hovered
                          ? ZaynifyColors.cyan
                          : ZaynifyColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitleText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ZaynifyColors.textSecondary,
                      fontSize: 12,
                      height: 1.28,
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

/// Circular Zaynify Artist Card with verified cyan badge and monthly listeners.
class ZaynifyArtistCircleCard extends StatefulWidget {
  final ZaynifyArtist artist;
  final VoidCallback onTap;
  final double width;

  const ZaynifyArtistCircleCard({
    super.key,
    required this.artist,
    required this.onTap,
    this.width = 150,
  });

  @override
  State<ZaynifyArtistCircleCard> createState() => _ZaynifyArtistCircleCardState();
}

class _ZaynifyArtistCircleCardState extends State<ZaynifyArtistCircleCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final artist = widget.artist;
    final image = artist.heroImageUrl.isNotEmpty
        ? artist.heroImageUrl
        : artist.avatarUrl;

    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : widget.width;
        final avatarSize = constraints.maxHeight.isFinite
            ? math
                .min(effectiveWidth, constraints.maxHeight - 54)
                .clamp(48.0, effectiveWidth)
            : effectiveWidth;

        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: widget.onTap,
            child: SizedBox(
              width: effectiveWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: avatarSize,
                    height: avatarSize,
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _hovered
                            ? ZaynifyColors.cyan
                            : ZaynifyColors.border.withValues(alpha: 0.7),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _hovered
                              ? artist.accentColor.withValues(alpha: 0.25)
                              : Colors.black.withValues(alpha: 0.35),
                          blurRadius: _hovered ? 18 : 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ZaynifyArtwork(
                      imageUrl: image,
                      width: avatarSize,
                      height: avatarSize,
                      circular: true,
                      accentColor: artist.accentColor,
                      fallbackIcon: Icons.person_rounded,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          artist.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _hovered
                                ? ZaynifyColors.cyan
                                : ZaynifyColors.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (artist.verified) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: ZaynifyColors.cyan,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${ZaynifyFormatters.compactNumber(artist.monthlyListeners)} listeners',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: ZaynifyColors.textSecondary,
                      fontSize: 11.5,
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

/// Widescreen 16:9 Zaynify Music Video / Live Original card with resolution badge,
/// duration pill, hover glass play button, title, and clickable artist subtitle.
class ZaynifyVideoCard extends StatefulWidget {
  final ZaynifyVideo video;
  final VoidCallback onTap;
  final double? width;
  final VoidCallback? onArtistTap;

  const ZaynifyVideoCard({
    super.key,
    required this.video,
    required this.onTap,
    this.width,
    this.onArtistTap,
  });

  @override
  State<ZaynifyVideoCard> createState() => _ZaynifyVideoCardState();
}

class _ZaynifyVideoCardState extends State<ZaynifyVideoCard> {
  bool _hovered = false;
  bool _artistHovered = false;

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final is4k = video.resolutionLabel.contains('4K');

    Widget buildBody(double resolvedWidth) {
      final thumbHeight = resolvedWidth * 9 / 16;
      return SizedBox(
        width: resolvedWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: resolvedWidth,
              height: thumbHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _hovered
                            ? ZaynifyColors.cyan.withValues(alpha: 0.55)
                            : ZaynifyColors.borderSubtle,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _hovered
                              ? video.accentColor.withValues(alpha: 0.22)
                              : Colors.black.withValues(alpha: 0.35),
                          blurRadius: _hovered ? 18 : 10,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ZaynifyArtwork(
                      imageUrl: video.thumbnailUrl,
                      width: resolvedWidth,
                      height: thumbHeight,
                      borderRadius: 10,
                      accentColor: video.accentColor,
                      fallbackIcon: Icons.movie_creation_outlined,
                    ),
                  ),
                  // Dark gradient bottom scrim
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.14),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.72),
                        ],
                      ),
                    ),
                  ),
                  // Center glass Play button on hover
                  Center(
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 180),
                      scale: _hovered ? 1.0 : 0.86,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 160),
                        opacity: _hovered ? 1.0 : 0.78,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: _hovered
                                ? ZaynifyColors.cyan
                                : ZaynifyColors.glassOverlay,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.32),
                            ),
                          ),
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: _hovered
                                ? ZaynifyColors.pureBlack
                                : ZaynifyColors.textPrimary,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Top-left resolution pill (`4K MASTER` / `1080P HD`)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: (is4k ? ZaynifyColors.gold : ZaynifyColors.cyan)
                              .withValues(alpha: 0.55),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        video.resolutionLabel,
                        style: TextStyle(
                          color: is4k ? ZaynifyColors.gold : ZaynifyColors.cyan,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.65,
                        ),
                      ),
                    ),
                  ),
                  // Bottom-right duration pill
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6.5,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        ZaynifyFormatters.duration(video.duration),
                        style: const TextStyle(
                          color: ZaynifyColors.textPrimary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Text(
              video.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _hovered ? ZaynifyColors.cyan : ZaynifyColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                Flexible(
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _artistHovered = true),
                    onExit: (_) => setState(() => _artistHovered = false),
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: widget.onArtistTap ?? widget.onTap,
                      child: Text(
                        video.artistName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _artistHovered
                              ? ZaynifyColors.textPrimary
                              : ZaynifyColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          decoration: _artistHovered
                              ? TextDecoration.underline
                              : TextDecoration.none,
                          decorationColor: ZaynifyColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                if (resolvedWidth >= 185) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '• ${video.category}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ZaynifyColors.textTertiary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final resolved = widget.width != null
                ? (constraints.maxWidth.isFinite
                    ? math.min(widget.width!, constraints.maxWidth)
                    : widget.width!)
                : (constraints.maxWidth.isFinite ? constraints.maxWidth : 280.0);
            return buildBody(resolved);
          },
        ),
      ),
    );
  }
}
