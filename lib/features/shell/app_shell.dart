import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/theme/zaynify_colors.dart';
import '../../core/widgets/zaynify_badges.dart';
import '../../data/state/zaynify_app_state.dart';
import '../album_playlist/album_playlist_screen.dart';
import '../artist/artist_screen.dart';
import '../auth/auth_onboarding_screen.dart';
import '../collection/collection_screen.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../player/desktop_player_bar.dart';
import '../player/fullscreen_now_playing.dart';
import '../player/mobile_mini_player.dart';
import '../player/player_controller.dart';
import '../player/video_surface_view.dart';
import '../settings/settings_screen.dart';
import '../side_panels/side_panel_drawer.dart';
import '../videos/videos_screen.dart';

/// Adaptive Zaynify shell: bottom-nav (compact), rail (medium), sidebar (expanded).
class ZaynifyAppShell extends StatefulWidget {
  final ZaynifyAppState appState;
  final ZaynifyPlayerController player;

  const ZaynifyAppShell({
    super.key,
    required this.appState,
    required this.player,
  });

  @override
  State<ZaynifyAppShell> createState() => _ZaynifyAppShellState();
}

class _ZaynifyAppShellState extends State<ZaynifyAppShell> {
  final FocusNode _focus = FocusNode(debugLabel: 'zaynify-shell');

  ZaynifyAppState get app => widget.appState;
  ZaynifyPlayerController get player => widget.player;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  bool _typing() {
    final f = FocusManager.instance.primaryFocus;
    return f?.context?.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _typing()) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.space) {
      player.togglePlayPause();
    } else if (k == LogicalKeyboardKey.arrowRight) {
      player.seekRelative(const Duration(seconds: 10));
    } else if (k == LogicalKeyboardKey.arrowLeft) {
      player.seekRelative(const Duration(seconds: -10));
    } else if (k == LogicalKeyboardKey.arrowUp) {
      player.setVolume(player.volume + 0.05);
    } else if (k == LogicalKeyboardKey.arrowDown) {
      player.setVolume(player.volume - 0.05);
    } else if (k == LogicalKeyboardKey.keyM) {
      player.toggleMute();
    } else if (k == LogicalKeyboardKey.keyL) {
      app.toggleSidePanel(ZaynifySidePanelTab.lyrics);
    } else if (k == LogicalKeyboardKey.keyQ) {
      app.toggleSidePanel(ZaynifySidePanelTab.queue);
    } else if (k == LogicalKeyboardKey.keyK &&
        (HardwareKeyboard.instance.isControlPressed ||
            HardwareKeyboard.instance.isMetaPressed)) {
      app.openExplore();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _page(ZaynifyRoute r) {
    final id = r.entityId ?? '';
    return KeyedSubtree(
      key: ValueKey('${r.section.name}:$id:${r.collectionTabIndex}'),
      child: switch (r.section) {
        ZaynifySection.home => ZaynifyHomeScreen(appState: app, player: player),
        ZaynifySection.explore => ZaynifyExploreScreen(
          appState: app,
          player: player,
        ),
        ZaynifySection.genreDetail => ZaynifyGenreDetailScreen(
          genreId: id,
          appState: app,
          player: player,
        ),
        ZaynifySection.videos => ZaynifyVideosScreen(appState: app, player: player),
        ZaynifySection.collection => ZaynifyCollectionScreen(
          appState: app,
          player: player,
          initialTabIndex: r.collectionTabIndex,
        ),
        ZaynifySection.artistDetail => ZaynifyArtistScreen(
          artistId: id,
          appState: app,
          player: player,
        ),
        ZaynifySection.albumDetail => ZaynifyAlbumScreen(
          albumId: id,
          appState: app,
          player: player,
        ),
        ZaynifySection.playlistDetail => ZaynifyPlaylistScreen(
          playlistId: id,
          appState: app,
          player: player,
        ),
        ZaynifySection.settings => ZaynifySettingsScreen(
          appState: app,
          player: player,
        ),
      },
    );
  }

  static const _tabs = [
    (Icons.home_rounded, 'Home'),
    (Icons.explore_rounded, 'Explore'),
    (Icons.videocam_rounded, 'Videos'),
    (Icons.library_music_rounded, 'Collection'),
  ];

  void _selectTab(int i) {
    switch (i) {
      case 0:
        app.openHome();
      case 1:
        app.openExplore();
      case 2:
        app.openVideos();
      default:
        app.openCollection();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: ListenableBuilder(
        listenable: Listenable.merge([app, player]),
        builder: (context, _) {
          final width = MediaQuery.sizeOf(context).width;
          final size = ZaynifyBreakpoints.ofWidth(width);
          final compact = size == ZaynifyScreenSize.compact;
          final expanded = size == ZaynifyScreenSize.expanded;
          final dockPanel = ZaynifyBreakpoints.canDockSidePanel(context);

          final content = Column(
            children: [
              if (!compact) _TopBar(app: app),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: _page(app.currentRoute),
                ),
              ),
            ],
          );

          final body = Row(
            children: [
              if (expanded) _Sidebar(app: app),
              if (size == ZaynifyScreenSize.medium)
                NavigationRail(
                  backgroundColor: ZaynifyColors.pureBlack,
                  selectedIndex: app.primaryTabIndex,
                  onDestinationSelected: _selectTab,
                  labelType: NavigationRailLabelType.all,
                  indicatorColor: ZaynifyColors.cyanSurface,
                  selectedIconTheme: const IconThemeData(
                    color: ZaynifyColors.cyan,
                  ),
                  unselectedIconTheme: const IconThemeData(
                    color: ZaynifyColors.textSecondary,
                  ),
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: ZaynifyLogoMark(size: 18, showWordmark: false),
                  ),
                  destinations: [
                    for (final t in _tabs)
                      NavigationRailDestination(
                        icon: Icon(t.$1),
                        label: Text(t.$2),
                      ),
                  ],
                ),
              Expanded(child: content),
              if (dockPanel && app.isSidePanelOpen)
                SizedBox(
                  width: 360,
                  child: ZaynifySidePanel(appState: app, player: player),
                ),
            ],
          );

          return Scaffold(
            backgroundColor: ZaynifyColors.pureBlack,
            body: Stack(
              children: [
                Column(
                  children: [
                    Expanded(child: SafeArea(bottom: false, child: body)),
                    if (compact)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: ZaynifyMobileMiniPlayer(
                          player: player,
                          appState: app,
                        ),
                      )
                    else
                      ZaynifyDesktopPlayerBar(player: player, appState: app),
                    if (compact)
                      NavigationBar(
                        backgroundColor: ZaynifyColors.pureBlack,
                        indicatorColor: ZaynifyColors.cyanSurface,
                        selectedIndex: app.primaryTabIndex,
                        onDestinationSelected: _selectTab,
                        destinations: [
                          for (final t in _tabs)
                            NavigationDestination(
                              icon: Icon(
                                t.$1,
                                color: ZaynifyColors.textSecondary,
                              ),
                              selectedIcon: Icon(t.$1, color: ZaynifyColors.cyan),
                              label: t.$2,
                            ),
                        ],
                      ),
                  ],
                ),
                if (!dockPanel && app.isSidePanelOpen) ...[
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: app.closeSidePanel,
                      child: Container(color: Colors.black54),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    bottom: compact ? 80 : 88,
                    width: width < 420 ? width : 360,
                    child: SafeArea(
                      bottom: false,
                      child: ZaynifySidePanel(
                        appState: app,
                        player: player,
                        onClose: app.closeSidePanel,
                      ),
                    ),
                  ),
                ],
                Positioned(
                  right: 16,
                  bottom: compact ? 150 : 104,
                  child: ZaynifyMiniVideoPipOverlay(
                    player: player,
                    appState: app,
                  ),
                ),
                if (player.isFullscreenOpen)
                  Positioned.fill(
                    child: ZaynifyFullscreenNowPlaying(
                      player: player,
                      appState: app,
                    ),
                  ),
                if (app.showAuthScreen)
                  Positioned.fill(child: ZaynifyAuthOverlay(appState: app)),
                if (app.showArtistOnboarding)
                  Positioned.fill(
                    child: ZaynifyArtistOnboardingOverlay(appState: app),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final ZaynifyAppState app;
  const _Sidebar({required this.app});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, bool active, VoidCallback tap) =>
        ListTile(
          dense: true,
          leading: Icon(
            icon,
            color: active ? ZaynifyColors.cyan : ZaynifyColors.textSecondary,
          ),
          title: Text(
            label,
            style: TextStyle(
              color: active
                  ? ZaynifyColors.textPrimary
                  : ZaynifyColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: tap,
        );
    final tab = app.primaryTabIndex;
    return Material(
      color: ZaynifyColors.pureBlack,
      child: SizedBox(
        width: 240,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 20),
              child: ZaynifyLogoMark(size: 22),
            ),
            item(Icons.home_rounded, 'Home', tab == 0, app.openHome),
            item(Icons.explore_rounded, 'Explore', tab == 1, app.openExplore),
            item(Icons.videocam_rounded, 'Videos', tab == 2, app.openVideos),
            item(
              Icons.library_music_rounded,
              'My Collection',
              tab == 3,
              app.openCollection,
            ),
            item(
              Icons.settings_rounded,
              'Settings',
              app.currentRoute.section == ZaynifySection.settings,
              app.openSettings,
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 22, 16, 6),
              child: Text(
                'PLAYLISTS',
                style: TextStyle(
                  color: ZaynifyColors.textTertiary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ),
            for (final p in app.savedPlaylists)
              ListTile(
                dense: true,
                title: Text(
                  p.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: ZaynifyColors.textSecondary),
                ),
                onTap: () => app.openPlaylist(p.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final ZaynifyAppState app;
  const _TopBar({required this.app});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: app.canGoBack ? app.goBack : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            onPressed: app.canGoForward ? app.goForward : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: app.openExplore,
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: ZaynifyColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: ZaynifyColors.textSecondary,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Search artists, tracks, albums…',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ZaynifyColors.textSecondary,
                              fontSize: 13,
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
          TextButton.icon(
            onPressed: app.profile.isGuest
                ? () => app.openAuthModal()
                : app.openSettings,
            icon: const Icon(Icons.account_circle_rounded, size: 20),
            label: Text(
              app.profile.isGuest ? 'Sign in' : app.profile.displayName,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
