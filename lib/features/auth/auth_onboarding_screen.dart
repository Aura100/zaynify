import 'dart:ui';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/zaynify_artwork.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/models/zaynify_models.dart';
import '../../data/state/zaynify_app_state.dart';

/// Full-screen Zaynify Sign In / Create Account glassmorphic modal overlay.
/// Rendered when `appState.showAuthScreen` is true.
class ZaynifyAuthOverlay extends StatefulWidget {
  final ZaynifyAppState appState;

  const ZaynifyAuthOverlay({
    super.key,
    required this.appState,
  });

  @override
  State<ZaynifyAuthOverlay> createState() => _ZaynifyAuthOverlayState();
}

class _ZaynifyAuthOverlayState extends State<ZaynifyAuthOverlay> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    final error = await widget.appState.signIn(
      email: _emailController.text,
      password: _passwordController.text,
      displayName: _isSignUp ? _nameController.text : null,
      isSignUp: _isSignUp,
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _errorMessage = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        if (!widget.appState.showAuthScreen) {
          return const SizedBox.shrink();
        }
        final isFirebaseLive = widget.appState.isFirebaseConnected;

        return Material(
          color: Colors.transparent,
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                onTap: widget.appState.closeAuthOverlays,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    color: ZaynifyColors.pureBlack.withValues(alpha: 0.84),
                  ),
                ),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: ZaynifyColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: ZaynifyColors.border,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.65),
                              blurRadius: 32,
                              offset: const Offset(0, 16),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top Row: Zaynify Emblem + Close
                            Row(
                              children: [
                                const Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: ZaynifyLogoMark(size: 24),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Close',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: widget.appState.closeAuthOverlays,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: ZaynifyColors.textSecondary,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Firebase Status Indicator Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isFirebaseLive
                                    ? ZaynifyColors.success
                                        .withValues(alpha: 0.12)
                                    : ZaynifyColors.cyan.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isFirebaseLive
                                      ? ZaynifyColors.success
                                          .withValues(alpha: 0.4)
                                      : ZaynifyColors.cyan
                                          .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isFirebaseLive
                                        ? Icons.cloud_done_rounded
                                        : Icons.bolt_rounded,
                                    size: 15,
                                    color: isFirebaseLive
                                        ? ZaynifyColors.success
                                        : ZaynifyColors.cyan,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      isFirebaseLive
                                          ? 'Firebase Auth Connected • Cloud Library Sync'
                                          : 'Local Instant Account Mode • Offline-Ready Sync',
                                      style: TextStyle(
                                        color: isFirebaseLive
                                            ? ZaynifyColors.success
                                            : ZaynifyColors.cyan,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Sign In / Create Account Toggle
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: ZaynifyColors.background,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(color: ZaynifyColors.border),
                              ),
                              child: Row(
                                children: [
                                  _AuthModeButton(
                                    label: 'Sign In',
                                    selected: !_isSignUp,
                                    onTap: () => setState(() {
                                      _isSignUp = false;
                                      _errorMessage = null;
                                    }),
                                  ),
                                  _AuthModeButton(
                                    label: 'Create Account',
                                    selected: _isSignUp,
                                    onTap: () => setState(() {
                                      _isSignUp = true;
                                      _errorMessage = null;
                                    }),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            if (_isSignUp) ...[
                              _AuthFieldLabel('DISPLAY NAME'),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _nameController,
                                textInputAction: TextInputAction.next,
                                style: const TextStyle(
                                  color: ZaynifyColors.textPrimary,
                                  fontSize: 14,
                                ),
                                decoration: _inputDecoration(
                                  hint: 'Audiophile Listener',
                                  icon: Icons.person_outline_rounded,
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],

                            _AuthFieldLabel('EMAIL ADDRESS'),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              style: const TextStyle(
                                color: ZaynifyColors.textPrimary,
                                fontSize: 14,
                              ),
                              decoration: _inputDecoration(
                                hint: 'you@zaynify.app',
                                icon: Icons.alternate_email_rounded,
                              ),
                            ),
                            const SizedBox(height: 14),

                            _AuthFieldLabel('PASSWORD'),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _handleSubmit(),
                              style: const TextStyle(
                                color: ZaynifyColors.textPrimary,
                                fontSize: 14,
                              ),
                              decoration: _inputDecoration(
                                hint: 'Minimum 6 characters',
                                icon: Icons.lock_outline_rounded,
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 18,
                                    color: ZaynifyColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),

                            if (_errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: ZaynifyColors.danger
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: ZaynifyColors.danger
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    color: ZaynifyColors.danger,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: _submitting ? null : _handleSubmit,
                              style: FilledButton.styleFrom(
                                backgroundColor: ZaynifyColors.cyan,
                                foregroundColor: ZaynifyColors.pureBlack,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                              child: _submitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: ZaynifyColors.pureBlack,
                                      ),
                                    )
                                  : Text(
                                      _isSignUp
                                          ? 'Create Zaynify Account'
                                          : 'Sign In to Zaynify',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: widget.appState.closeAuthOverlays,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: ZaynifyColors.textPrimary,
                                side:
                                    const BorderSide(color: ZaynifyColors.border),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                              child: const Text(
                                'Continue as Guest in HiRes Demo Mode',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: ZaynifyColors.textTertiary,
        fontSize: 13.5,
      ),
      prefixIcon: Icon(icon, size: 18, color: ZaynifyColors.textSecondary),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: ZaynifyColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: ZaynifyColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: ZaynifyColors.cyan),
      ),
    );
  }
}

class _AuthModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AuthModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
            decoration: BoxDecoration(
              color: selected ? ZaynifyColors.surfaceActive : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected
                    ? ZaynifyColors.textPrimary
                    : ZaynifyColors.textSecondary,
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthFieldLabel extends StatelessWidget {
  final String text;

  const _AuthFieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: ZaynifyColors.textTertiary,
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.0,
      ),
    );
  }
}

/// Zaynify's signature **"Select Artists You Like"** personalization screen.
/// Shown when `appState.showArtistOnboarding` is true.
class ZaynifyArtistOnboardingOverlay extends StatefulWidget {
  final ZaynifyAppState appState;

  const ZaynifyArtistOnboardingOverlay({
    super.key,
    required this.appState,
  });

  @override
  State<ZaynifyArtistOnboardingOverlay> createState() =>
      _ZaynifyArtistOnboardingOverlayState();
}

class _ZaynifyArtistOnboardingOverlayState
    extends State<ZaynifyArtistOnboardingOverlay> {
  late Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = {
      ...widget.appState.profile.likedArtistIds,
      ...widget.appState.favoriteArtistIds,
    };
  }

  void _toggleArtist(String id) {
    setState(() {
      if (!_selectedIds.remove(id)) {
        _selectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        if (!widget.appState.showArtistOnboarding) {
          return const SizedBox.shrink();
        }
        final artists = widget.appState.artists;

        return Material(
          color: Colors.transparent,
          child: Stack(
            fit: StackFit.expand,
            children: [
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  color: ZaynifyColors.pureBlack.withValues(alpha: 0.88),
                ),
              ),
              SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 820,
                        maxHeight: 680,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: ZaynifyColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: ZaynifyColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Header
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(22, 20, 16, 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Expanded(
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: ZaynifyLogoMark(size: 20),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Close',
                                        visualDensity: VisualDensity.compact,
                                        onPressed:
                                            widget.appState.closeAuthOverlays,
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          color: ZaynifyColors.textSecondary,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Select Artists You Like',
                                    style: TextStyle(
                                      color: ZaynifyColors.textPrimary,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Tap artists to calibrate your Daily Discovery, HiRes FLAC Masters, and Dolby Atmos mixes.',
                                    style: TextStyle(
                                      color: ZaynifyColors.textSecondary,
                                      fontSize: 13,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(
                              height: 1,
                              color: ZaynifyColors.borderSubtle,
                            ),

                            // Circular Artist Grid
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final cols =
                                      ZaynifyBreakpoints.gridColumnsForWidth(
                                    constraints.maxWidth - 36,
                                    minTileWidth: 150,
                                  ).clamp(2, 4);

                                  return GridView.builder(
                                    padding: const EdgeInsets.all(18),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: cols,
                                      crossAxisSpacing: 16,
                                      mainAxisSpacing: 18,
                                      childAspectRatio: 0.78,
                                    ),
                                    itemCount: artists.length,
                                    itemBuilder: (context, index) {
                                      final artist = artists[index];
                                      final selected =
                                          _selectedIds.contains(artist.id);
                                      return _OnboardingArtistTile(
                                        artist: artist,
                                        selected: selected,
                                        onTap: () => _toggleArtist(artist.id),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),

                            const Divider(
                              height: 1,
                              color: ZaynifyColors.borderSubtle,
                            ),

                            // Action Footer
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 12,
                                runSpacing: 10,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ZaynifyColors.surfaceElevated,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: _selectedIds.isNotEmpty
                                            ? ZaynifyColors.cyan
                                                .withValues(alpha: 0.45)
                                            : ZaynifyColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      '${_selectedIds.length} artist${_selectedIds.length == 1 ? '' : 's'} selected',
                                      style: TextStyle(
                                        color: _selectedIds.isNotEmpty
                                            ? ZaynifyColors.cyan
                                            : ZaynifyColors.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    children: [
                                      TextButton(
                                        onPressed:
                                            widget.appState.closeAuthOverlays,
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              ZaynifyColors.textSecondary,
                                        ),
                                        child: const Text(
                                          'Skip',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      FilledButton.icon(
                                        onPressed: () => widget.appState
                                            .completeArtistOnboarding(
                                          _selectedIds,
                                        ),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: ZaynifyColors.cyan,
                                          foregroundColor:
                                              ZaynifyColors.pureBlack,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.headphones_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Start Listening',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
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
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OnboardingArtistTile extends StatelessWidget {
  final ZaynifyArtist artist;
  final bool selected;
  final VoidCallback onTap;

  const _OnboardingArtistTile({
    required this.artist,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? ZaynifyColors.cyan
                              : ZaynifyColors.border,
                          width: selected ? 2.5 : 1,
                        ),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color:
                                      ZaynifyColors.cyan.withValues(alpha: 0.38),
                                  blurRadius: 16,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                      ),
                      child: ZaynifyArtwork(
                        imageUrl: artist.heroImageUrl,
                        circular: true,
                        accentColor: artist.accentColor,
                        fallbackIcon: Icons.person_rounded,
                      ),
                    ),
                    if (selected)
                      Positioned(
                        right: 4,
                        bottom: 4,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ZaynifyColors.cyan,
                            border: Border.all(
                              color: ZaynifyColors.pureBlack,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    ZaynifyColors.cyan.withValues(alpha: 0.55),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: ZaynifyColors.pureBlack,
                            size: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              artist.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color:
                    selected ? ZaynifyColors.cyan : ZaynifyColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              artist.genres.isNotEmpty
                  ? artist.genres.first
                  : '${ZaynifyFormatters.compactNumber(artist.monthlyListeners)} listeners',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ZaynifyColors.textTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
