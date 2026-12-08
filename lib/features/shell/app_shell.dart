import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/theme/tidal_colors.dart';
import '../../core/widgets/tidal_badges.dart';
import '../../data/state/tidal_app_state.dart';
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

/// Adaptive TIDAL shell: bottom-nav (compact), rail (medium), sidebar (expanded).
class TidalAppShell extends StatefulWidget {
  final TidalAppState appState;
  final TidalPlayerController player;

  const TidalAppShell({
    super.key,
    required this.appState,
    required this.player,
  });

  @override
  State<TidalAppShell> createState() => _TidalAppShellState();
}

class _TidalAppShellState extends State<TidalAppShell> {
  final FocusNode _focus = FocusNode(debugLabel: 'tidal-shell');

  TidalAppState get app => widget.appState;
  TidalPlayerController get player => widget.player;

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
      app.toggleSidePanel(TidalSidePanelTab.lyrics);
    } else if (k == LogicalKeyboardKey.keyQ) {
      app.toggleSidePanel(TidalSidePanelTab.queue);
    } else if (k == LogicalKeyboardKey.keyK &&
        (HardwareKeyboard.instance.isControlPressed ||
            HardwareKeyboard.instance.isMetaPressed)) {
      app.openExplore();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _page(TidalRoute r) {
    final id = r.entityId ?? '';
    return KeyedSubtree(
      key: ValueKey('${r.section.name}:$id:${r.collectionTabIndex}'),
      child: switch (r.section) {
        TidalSection.home => TidalHomeScreen(appState: app, player: player),
        TidalSection.explore => TidalExploreScreen(
          appState: app,
          player: player,
        ),
        TidalSection.genreDetail => TidalGenreDetailScreen(
          genreId: id,
          appState: app,
          player: player,
        ),
        TidalSection.videos => TidalVideosScreen(appState: app, player: player),
        TidalSection.collection => TidalCollectionScreen(
          appState: app,
          player: player,
          initialTabIndex: r.collectionTabIndex,
        ),
        TidalSection.artistDetail => TidalArtistScreen(
          artistId: id,
          appState: app,
          player: player,
        ),
        TidalSection.albumDetail => TidalAlbumScreen(
          albumId: id,
          appState: app,
          player: player,
        ),
        TidalSection.playlistDetail => TidalPlaylistScreen(
          playlistId: id,
          appState: app,
          player: player,
        ),
        TidalSection.settings => TidalSettingsScreen(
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
          final size = TidalBreakpoints.ofWidth(width);
          final compact = size == TidalScreenSize.compact;
          final expanded = size == TidalScreenSize.expanded;
          final dockPanel = TidalBreakpoints.canDockSidePanel(context);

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
              if (size == TidalScreenSize.medium)
                NavigationRail(
                  backgroundColor: TidalColors.pureBlack,
                  selectedIndex: app.primaryTabIndex,
                  onDestinationSelected: _selectTab,
                  labelType: NavigationRailLabelType.all,
                  indicatorColor: TidalColors.cyanSurface,
                  selectedIconTheme: const IconThemeData(
                    color: TidalColors.cyan,
                  ),
                  unselectedIconTheme: const IconThemeData(
                    color: TidalColors.textSecondary,
                  ),
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: TidalLogoMark(size: 18, showWordmark: false),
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
                  child: TidalSidePanel(appState: app, player: player),
                ),
            ],
          );

          return Scaffold(
            backgroundColor: TidalColors.pureBlack,
            endDrawer: !dockPanel
                ? Drawer(
                    width: width < 420 ? width : 380,
                    backgroundColor: TidalColors.surface,
                    child: TidalSidePanel(
                      appState: app,
                      player: player,
                      onClose: () => Navigator.of(context).maybePop(),
                    ),
                  )
                : null,
            body: Stack(
              children: [
                Column(
                  children: [
                    Expanded(child: SafeArea(bottom: false, child: body)),
                    if (compact)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: TidalMobileMiniPlayer(
                          player: player,
                          appState: app,
                        ),
                      )
                    else
                      TidalDesktopPlayerBar(player: player, appState: app),
                    if (compact)
                      NavigationBar(
                        backgroundColor: TidalColors.pureBlack,
                        indicatorColor: TidalColors.cyanSurface,
                        selectedIndex: app.primaryTabIndex,
                        onDestinationSelected: _selectTab,
                        destinations: [
                          for (final t in _tabs)
                            NavigationDestination(
                              icon: Icon(
                                t.$1,
                                color: TidalColors.textSecondary,
                              ),
                              selectedIcon: Icon(t.$1, color: TidalColors.cyan),
                              label: t.$2,
                            ),
                        ],
                      ),
                  ],
                ),
                Positioned(
                  right: 16,
                  bottom: compact ? 150 : 104,
                  child: TidalMiniVideoPipOverlay(
                    player: player,
                    appState: app,
                  ),
                ),
                if (player.isFullscreenOpen)
                  Positioned.fill(
                    child: TidalFullscreenNowPlaying(
                      player: player,
                      appState: app,
                    ),
                  ),
                if (app.showAuthScreen)
                  Positioned.fill(child: TidalAuthOverlay(appState: app)),
                if (app.showArtistOnboarding)
                  Positioned.fill(
                    child: TidalArtistOnboardingOverlay(appState: app),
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
  final TidalAppState app;
  const _Sidebar({required this.app});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, bool active, VoidCallback tap) =>
        ListTile(
          dense: true,
          leading: Icon(
            icon,
            color: active ? TidalColors.cyan : TidalColors.textSecondary,
          ),
          title: Text(
            label,
            style: TextStyle(
              color: active
                  ? TidalColors.textPrimary
                  : TidalColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: tap,
        );
    final tab = app.primaryTabIndex;
    return Material(
      color: TidalColors.pureBlack,
      child: SizedBox(
        width: 240,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 20),
              child: TidalLogoMark(size: 22),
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
              app.currentRoute.section == TidalSection.settings,
              app.openSettings,
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 22, 16, 6),
              child: Text(
                'PLAYLISTS',
                style: TextStyle(
                  color: TidalColors.textTertiary,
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
                  style: const TextStyle(color: TidalColors.textSecondary),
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
  final TidalAppState app;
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
                      color: TidalColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: TidalColors.textSecondary,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Search artists, tracks, albums…',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: TidalColors.textSecondary,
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
