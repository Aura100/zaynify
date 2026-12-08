import 'package:material_ui/material_ui.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/state/zaynify_app_state.dart';
import '../player/player_controller.dart';

/// Complete Zaynify Settings & Audio Preferences screen covering Account & Cloud
/// Sync, HiRes FLAC Wi-Fi/Cellular streaming tiers, Playback switches, and
/// Cross-Platform Keyboard Shortcuts.
class ZaynifySettingsScreen extends StatelessWidget {
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const ZaynifySettingsScreen({
    super.key,
    required this.appState,
    required this.player,
  });

  static const List<({AudioQualityTier tier, String title, String spec})>
      _streamingTiers = [
    (
      tier: AudioQualityTier.max,
      title: 'MAX • HiRes FLAC',
      spec: 'Up to 24-bit, 192 kHz • Master studio quality (up to 9,216 kbps)',
    ),
    (
      tier: AudioQualityTier.high,
      title: 'HIGH • Lossless FLAC',
      spec: '16-bit, 44.1 kHz • CD-grade bit-perfect audio (up to 1,411 kbps)',
    ),
    (
      tier: AudioQualityTier.low,
      title: 'LOW • Compressed AAC',
      spec: '96 / 320 kbps AAC • Reduced bandwidth for metered connections',
    ),
  ];

  static const List<String> _outputDevices = [
    'System Reference Output (24-bit / 192 kHz)',
    'Exclusive USB DAC Mode (Bit-Perfect Master)',
    'Dolby Atmos Spatial Renderer',
  ];

  static const List<({String keys, String action})> _keyboardShortcuts = [
    (keys: 'Space', action: 'Play / Pause'),
    (keys: '← / →', action: 'Seek ±10s'),
    (keys: '↑ / ↓', action: 'Volume Up / Down'),
    (keys: 'M', action: 'Mute / Unmute'),
    (keys: 'L', action: 'Toggle Time-Synced Lyrics'),
    (keys: 'Q', action: 'Toggle Play Queue'),
    (keys: 'Ctrl/Cmd + K', action: 'Focus Global Search'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, player]),
      builder: (context, _) {
        final profile = appState.profile;
        final isFirebaseLive = appState.isFirebaseConnected;

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final hPad = ZaynifyBreakpoints.horizontalPadding(width);

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 110),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Page Header
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Settings',
                                style: TextStyle(
                                  color: ZaynifyColors.textPrimary,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Account, Cloud Sync, HiRes Audio Quality & Playback Preferences',
                                style: TextStyle(
                                  color: ZaynifyColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          ZaynifyQualityBadge(tier: player.effectiveQuality),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 1. Account & Cloud Sync Card
                      const _SectionTitle('ACCOUNT & CLOUD SYNC'),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: ZaynifyColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: ZaynifyColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        ZaynifyColors.cyan.withValues(alpha: 0.4),
                                        ZaynifyColors.surfaceActive,
                                      ],
                                    ),
                                    border: Border.all(
                                      color: ZaynifyColors.cyan
                                          .withValues(alpha: 0.45),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    profile.displayName.trim().isNotEmpty
                                        ? profile.displayName
                                            .trim()[0]
                                            .toUpperCase()
                                        : 'T',
                                    style: const TextStyle(
                                      color: ZaynifyColors.textPrimary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            profile.displayName,
                                            style: const TextStyle(
                                              color: ZaynifyColors.textPrimary,
                                              fontSize: 16.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: profile.isGuest
                                                  ? ZaynifyColors.surfaceActive
                                                  : ZaynifyColors.goldSurface,
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              border: Border.all(
                                                color: profile.isGuest
                                                    ? ZaynifyColors.border
                                                    : ZaynifyColors.gold
                                                        .withValues(alpha: 0.5),
                                              ),
                                            ),
                                            child: Text(
                                              profile.isGuest
                                                  ? 'GUEST'
                                                  : 'HIRES MEMBER',
                                              style: TextStyle(
                                                color: profile.isGuest
                                                    ? ZaynifyColors.textSecondary
                                                    : ZaynifyColors.gold,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 0.7,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        profile.email,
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: ZaynifyColors.background,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: isFirebaseLive
                                      ? ZaynifyColors.success
                                          .withValues(alpha: 0.4)
                                      : ZaynifyColors.borderSubtle,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isFirebaseLive
                                        ? Icons.cloud_done_rounded
                                        : Icons.cloud_queue_rounded,
                                    size: 17,
                                    color: isFirebaseLive
                                        ? ZaynifyColors.success
                                        : ZaynifyColors.cyan,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      isFirebaseLive
                                          ? 'Firebase Cloud Status: Connected'
                                          : 'Firebase Cloud Status: Local Mode — Ready for --dart-define Firebase Keys',
                                      style: TextStyle(
                                        color: isFirebaseLive
                                            ? ZaynifyColors.success
                                            : ZaynifyColors.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                FilledButton.icon(
                                  onPressed: () => appState.openAuthModal(),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: ZaynifyColors.cyan,
                                    foregroundColor: ZaynifyColors.pureBlack,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.login_rounded,
                                    size: 17,
                                  ),
                                  label: Text(
                                    profile.isGuest
                                        ? 'Sign In / Create Account'
                                        : 'Switch Account',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      appState.openAuthModal(onboarding: true),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: ZaynifyColors.textPrimary,
                                    side: const BorderSide(
                                      color: ZaynifyColors.border,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.tune_rounded,
                                    size: 17,
                                    color: ZaynifyColors.cyan,
                                  ),
                                  label: const Text(
                                    'Personalize Favorite Artists',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (!profile.isGuest)
                                  OutlinedButton.icon(
                                    onPressed: appState.signOutToGuest,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: ZaynifyColors.danger,
                                      side: BorderSide(
                                        color: ZaynifyColors.danger
                                            .withValues(alpha: 0.45),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.logout_rounded,
                                      size: 17,
                                    ),
                                    label: const Text(
                                      'Sign Out',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),

                      // 2. Streaming & HiRes Audio Quality
                      const _SectionTitle('STREAMING & HIRES AUDIO QUALITY'),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: ZaynifyColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: ZaynifyColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Wi-Fi & Desktop Streaming Quality',
                              style: TextStyle(
                                color: ZaynifyColors.textPrimary,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Controls active HiRes FLAC master decoding for Wi-Fi and Ethernet sessions.',
                              style: TextStyle(
                                color: ZaynifyColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final item in _streamingTiers)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 9),
                                child: _QualityOptionCard(
                                  tier: item.tier,
                                  title: item.title,
                                  subtitle: item.spec,
                                  selected: profile.wifiQuality == item.tier,
                                  onSelect: () {
                                    appState.updateSettings(
                                      wifiQuality: item.tier,
                                    );
                                    player.setSelectedQuality(item.tier);
                                  },
                                ),
                              ),
                            const Divider(
                              height: 24,
                              color: ZaynifyColors.borderSubtle,
                            ),
                            const Text(
                              'Cellular Streaming Quality',
                              style: TextStyle(
                                color: ZaynifyColors.textPrimary,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Preferred bitrate tier while streaming on mobile data networks.',
                              style: TextStyle(
                                color: ZaynifyColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final item in _streamingTiers)
                                  _CellularTierPill(
                                    tier: item.tier,
                                    selected:
                                        profile.cellularQuality == item.tier,
                                    onTap: () => appState.updateSettings(
                                      cellularQuality: item.tier,
                                    ),
                                  ),
                              ],
                            ),
                            const Divider(
                              height: 24,
                              color: ZaynifyColors.borderSubtle,
                            ),
                            const Text(
                              'Audio Output Device',
                              style: TextStyle(
                                color: ZaynifyColors.textPrimary,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final device in _outputDevices)
                                  _OutputDeviceChip(
                                    label: device,
                                    selected:
                                        player.activeOutputDevice == device,
                                    onTap: () => player.setOutputDevice(device),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),

                      // 3. Playback Controls
                      const _SectionTitle('PLAYBACK CONTROLS'),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: ZaynifyColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: ZaynifyColors.border),
                        ),
                        child: Column(
                          children: [
                            _PlaybackSwitchRow(
                              icon: Icons.equalizer_rounded,
                              title: 'Loudness Normalization',
                              subtitle:
                                  'Maintain consistent playback volume across albums while preserving dynamic range.',
                              value: profile.normalizeVolume,
                              onChanged: (v) => appState.updateSettings(
                                normalizeVolume: v,
                              ),
                            ),
                            const Divider(
                              height: 1,
                              color: ZaynifyColors.borderSubtle,
                            ),
                            _PlaybackSwitchRow(
                              icon: Icons.auto_awesome_rounded,
                              title: 'Autoplay Similar Tracks',
                              subtitle:
                                  'Automatically queue matching HiRes tracks when your album or playlist finishes.',
                              value: profile.autoplay,
                              onChanged: (v) =>
                                  appState.updateSettings(autoplay: v),
                            ),
                            const Divider(
                              height: 1,
                              color: ZaynifyColors.borderSubtle,
                            ),
                            _PlaybackSwitchRow(
                              icon: Icons.explicit_rounded,
                              title: 'Explicit Content',
                              subtitle:
                                  'Allow playback of unedited tracks and music videos tagged with Explicit [E].',
                              value: profile.explicitContentAllowed,
                              onChanged: (v) => appState.updateSettings(
                                explicitContentAllowed: v,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),

                      // 4. Cross-Platform & Keyboard Shortcuts Reference
                      const _SectionTitle(
                        'CROSS-PLATFORM & KEYBOARD SHORTCUTS',
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: ZaynifyColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: ZaynifyColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.devices_rounded,
                                  size: 18,
                                  color: ZaynifyColors.cyan,
                                ),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Supported Targets',
                                    style: TextStyle(
                                      color: ZaynifyColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: ZaynifyColors.background,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: ZaynifyColors.borderSubtle,
                                ),
                              ),
                              child: const Text(
                                'Android • iOS • macOS • Windows • Linux • Web',
                                style: TextStyle(
                                  color: ZaynifyColors.cyan,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Desktop & Web Keyboard Shortcuts',
                              style: TextStyle(
                                color: ZaynifyColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (int i = 0;
                                i < _keyboardShortcuts.length;
                                i++) ...[
                              _ShortcutReferenceRow(
                                keys: _keyboardShortcuts[i].keys,
                                action: _keyboardShortcuts[i].action,
                              ),
                              if (i < _keyboardShortcuts.length - 1)
                                const Divider(
                                  height: 12,
                                  color: ZaynifyColors.borderSubtle,
                                ),
                            ],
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
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: ZaynifyColors.textTertiary,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _QualityOptionCard extends StatelessWidget {
  final AudioQualityTier tier;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onSelect;

  const _QualityOptionCard({
    required this.tier,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final accent = tier.accentColor;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onSelect,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.10)
                : ZaynifyColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.55)
                  : ZaynifyColors.borderSubtle,
              width: selected ? 1.2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 20,
                color: selected ? accent : ZaynifyColors.textTertiary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: ZaynifyColors.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        ZaynifyQualityBadge(tier: tier, compact: true),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: ZaynifyColors.textSecondary,
                        fontSize: 12,
                        height: 1.3,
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
  }
}

class _CellularTierPill extends StatelessWidget {
  final AudioQualityTier tier;
  final bool selected;
  final VoidCallback onTap;

  const _CellularTierPill({
    required this.tier,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = tier.accentColor;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.14)
                : ZaynifyColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.6)
                  : ZaynifyColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZaynifyQualityBadge(tier: tier, compact: true),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  tier.specSummary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected
                        ? ZaynifyColors.textPrimary
                        : ZaynifyColors.textSecondary,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

class _OutputDeviceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OutputDeviceChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? ZaynifyColors.cyan.withValues(alpha: 0.12)
                : ZaynifyColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? ZaynifyColors.cyan.withValues(alpha: 0.55)
                  : ZaynifyColors.borderSubtle,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.speaker_rounded,
                size: 14,
                color:
                    selected ? ZaynifyColors.cyan : ZaynifyColors.textTertiary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected
                        ? ZaynifyColors.cyan
                        : ZaynifyColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

class _PlaybackSwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PlaybackSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Icon(icon, color: ZaynifyColors.cyan, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: ZaynifyColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: ZaynifyColors.textSecondary,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch.adaptive(
              value: value,
              activeTrackColor: ZaynifyColors.cyan.withValues(alpha: 0.45),
              activeThumbColor: ZaynifyColors.cyan,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutReferenceRow extends StatelessWidget {
  final String keys;
  final String action;

  const _ShortcutReferenceRow({
    required this.keys,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            action,
            style: const TextStyle(
              color: ZaynifyColors.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: ZaynifyColors.background,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: ZaynifyColors.border),
          ),
          child: Text(
            keys,
            style: const TextStyle(
              color: ZaynifyColors.textPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
