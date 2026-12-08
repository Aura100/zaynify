import 'package:material_ui/material_ui.dart';
import '../../core/responsive/breakpoints.dart';
import '../../core/theme/tidal_colors.dart';
import '../../core/widgets/tidal_badges.dart';
import '../../data/state/tidal_app_state.dart';
import 'player_controller.dart';

/// Opens TIDAL's signature **Audio Signal Path & Quality** modal sheet/dialog.
Future<void> showTidalSignalPathModal(
  BuildContext context, {
  required TidalPlayerController player,
  required TidalAppState appState,
}) {
  final isCompact = TidalBreakpoints.isCompact(context);
  if (isCompact) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.76),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.paddingOf(ctx).top + 36,
        ),
        child: _SignalPathModalSurface(
          player: player,
          appState: appState,
          isBottomSheet: true,
        ),
      ),
    );
  }

  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.74),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 740),
        child: _SignalPathModalSurface(
          player: player,
          appState: appState,
          isBottomSheet: false,
        ),
      ),
    ),
  );
}

class _SignalPathModalSurface extends StatelessWidget {
  final TidalPlayerController player;
  final TidalAppState appState;
  final bool isBottomSheet;

  const _SignalPathModalSurface({
    required this.player,
    required this.appState,
    required this.isBottomSheet,
  });

  static const List<String> _outputDevices = [
    'System Reference Output (24-bit / 192 kHz)',
    'USB-C HiRes Reference DAC',
    'Studio Monitors (Balanced XLR)',
    'Wireless Spatial Headphones',
  ];

  static const List<AudioQualityTier> _selectableTiers = [
    AudioQualityTier.max,
    AudioQualityTier.high,
    AudioQualityTier.low,
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([player, appState]),
      builder: (context, _) {
        final track = player.currentTrack;
        final effectiveTier = player.effectiveQuality;
        final accent = effectiveTier.accentColor;
        final sourceSpec = track?.signalPathSpec ?? effectiveTier.specSummary;
        final streamSpec = switch (effectiveTier) {
          AudioQualityTier.max =>
            'HiRes FLAC Pass-Through • ${track?.signalPathSpec ?? effectiveTier.specSummary}',
          AudioQualityTier.high =>
            'Lossless 16-bit / 44.1 kHz FLAC • 1,411 kbps',
          AudioQualityTier.dolbyAtmos =>
            'Dolby Atmos Spatial Object Bed • EAC3-JOC',
          AudioQualityTier.low =>
            'Adaptive AAC Compression • 320 kbps',
        };

        return Container(
          decoration: BoxDecoration(
            color: TidalColors.surface,
            borderRadius: isBottomSheet
                ? const BorderRadius.vertical(top: Radius.circular(22))
                : BorderRadius.circular(18),
            border: Border.all(
              color: accent.withValues(alpha: 0.28),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.65),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
              BoxShadow(
                color: accent.withValues(alpha: 0.08),
                blurRadius: 28,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isBottomSheet)
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 2),
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: TidalColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 14, 14),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: effectiveTier.surfaceColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Icon(
                        Icons.graphic_eq_rounded,
                        color: accent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Flexible(
                                child: Text(
                                  'AUDIO SIGNAL PATH',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: TidalColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TidalQualityBadge(tier: effectiveTier),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            sourceSpec,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: accent.withValues(alpha: 0.92),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: TidalColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: TidalColors.border),
              // Scrollable body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 3-Node Visual Signal Chain
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: TidalColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: TidalColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SignalChainNode(
                              icon: Icons.album_rounded,
                              title: 'SOURCE: Master Studio File',
                              subtitle: track != null
                                  ? '${track.title} • ${track.signalPathSpec}'
                                  : effectiveTier.specSummary,
                              badgeText: (track?.quality ?? effectiveTier)
                                  .badgeLabel,
                              accentColor:
                                  (track?.quality ?? effectiveTier).accentColor,
                            ),
                            _GlowingSignalConnector(accentColor: accent),
                            _SignalChainNode(
                              icon: Icons.memory_rounded,
                              title: 'TIDAL ENGINE: Bit-Perfect Stream',
                              subtitle: streamSpec,
                              badgeText: effectiveTier == AudioQualityTier.low
                                  ? 'LOSSY'
                                  : 'LOSSLESS',
                              accentColor: accent,
                            ),
                            _GlowingSignalConnector(accentColor: accent),
                            _SignalChainNode(
                              icon: _iconForDevice(player.activeOutputDevice),
                              title: 'OUTPUT: ${player.activeOutputDevice}',
                              subtitle: player.isMuted
                                  ? 'Muted • Exclusive Audio Route Ready'
                                  : 'Active Hardware Route • Volume ${(player.volume * 100).round()}%',
                              badgeText: 'ACTIVE',
                              accentColor: TidalColors.cyan,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Interactive Streaming Quality Tier Selector
                      const Text(
                        'STREAMING QUALITY TIER',
                        style: TextStyle(
                          color: TidalColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ..._selectableTiers.map((tier) {
                        final isSelected = player.selectedQuality == tier;
                        final tierAccent = tier.accentColor;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: () {
                                player.setSelectedQuality(tier);
                                appState.updateSettings(wifiQuality: tier);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? tier.surfaceColor
                                      : TidalColors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(
                                    color: isSelected
                                        ? tierAccent.withValues(alpha: 0.65)
                                        : TidalColors.border,
                                    width: isSelected ? 1.2 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    TidalQualityBadge(tier: tier),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tier.specSummary,
                                            style: const TextStyle(
                                              color: TidalColors.textPrimary,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            tier.bitrateDetail,
                                            style: const TextStyle(
                                              color: TidalColors.textSecondary,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      isSelected
                                          ? Icons.radio_button_checked_rounded
                                          : Icons.radio_button_off_rounded,
                                      size: 19,
                                      color: isSelected
                                          ? tierAccent
                                          : TidalColors.textTertiary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 14),
                      // Interactive Output Device Selector
                      const Text(
                        'AUDIO OUTPUT DEVICE',
                        style: TextStyle(
                          color: TidalColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ..._outputDevices.map((device) {
                        final isActive = player.activeOutputDevice == device;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => player.setOutputDevice(device),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? TidalColors.cyanSurface
                                      : TidalColors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isActive
                                        ? TidalColors.cyan
                                            .withValues(alpha: 0.55)
                                        : TidalColors.border,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _iconForDevice(device),
                                      size: 18,
                                      color: isActive
                                          ? TidalColors.cyan
                                          : TidalColors.textSecondary,
                                    ),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Text(
                                        device,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: isActive
                                              ? TidalColors.textPrimary
                                              : TidalColors.textSecondary,
                                          fontSize: 12.5,
                                          fontWeight: isActive
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    if (isActive)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 17,
                                        color: TidalColors.cyan,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static IconData _iconForDevice(String device) {
    final lower = device.toLowerCase();
    if (lower.contains('dac') || lower.contains('usb')) {
      return Icons.usb_rounded;
    }
    if (lower.contains('headphones') || lower.contains('wireless')) {
      return Icons.headphones_rounded;
    }
    if (lower.contains('monitors') || lower.contains('studio')) {
      return Icons.speaker_group_rounded;
    }
    return Icons.speaker_rounded;
  }
}

class _SignalChainNode extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String badgeText;
  final Color accentColor;

  const _SignalChainNode({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accentColor.withValues(alpha: 0.14),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.55),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.25),
                blurRadius: 10,
              ),
            ],
          ),
          child: Icon(icon, size: 16, color: accentColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: TidalColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: TidalColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.4),
              width: 0.8,
            ),
          ),
          child: Text(
            badgeText,
            style: TextStyle(
              color: accentColor,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}

class _GlowingSignalConnector extends StatelessWidget {
  final Color accentColor;

  const _GlowingSignalConnector({required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 3, bottom: 3),
      child: Row(
        children: [
          Container(
            width: 2.5,
            height: 22,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  accentColor,
                  TidalColors.cyan,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.55),
                  blurRadius: 8,
                  spreadRadius: 0.5,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor,
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.7),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'Bit-exact digital link',
            style: TextStyle(
              color: TidalColors.textTertiary.withValues(alpha: 0.9),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
