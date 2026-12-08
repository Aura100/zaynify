import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaynify/core/theme/zaynify_theme.dart';
import 'package:zaynify/data/state/zaynify_app_state.dart';
import 'package:zaynify/features/player/player_controller.dart';
import 'package:zaynify/features/shell/app_shell.dart';

void main() {
  for (final s in const [
    Size(320, 700),
    Size(390, 844),
    Size(834, 1194),
    Size(1440, 900),
  ]) {
    testWidgets('shell renders all tabs without overflow at $s', (tester) async {
      tester.view.physicalSize = s;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final app = ZaynifyAppState();
      final player = ZaynifyPlayerController(disableNativePlugins: true);
      addTearDown(() {
        player.dispose();
        app.dispose();
      });

      await tester.pumpWidget(MaterialApp(
        theme: ZaynifyTheme.dark,
        home: ZaynifyAppShell(appState: app, player: player),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      app.openExplore();
      await tester.pump(const Duration(milliseconds: 250));
      app.openVideos();
      await tester.pump(const Duration(milliseconds: 250));
      app.openCollection();
      await tester.pump(const Duration(milliseconds: 250));
      app.openSettings();
      await tester.pump(const Duration(milliseconds: 250));
      app.openArtist('artist_kael');
      await tester.pump(const Duration(milliseconds: 250));
      app.openAlbum('album_obsidian');
      await tester.pump(const Duration(milliseconds: 250));
      app.openPlaylist('pl_daily_discovery');
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('player controls, audio/video switch, side panels, and shortcuts work', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final app = ZaynifyAppState();
    final player = ZaynifyPlayerController(disableNativePlugins: true);
    addTearDown(() {
      player.dispose();
      app.dispose();
    });

    await tester.pumpWidget(MaterialApp(
      theme: ZaynifyTheme.dark,
      home: ZaynifyAppShell(appState: app, player: player),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    // Space toggles Play/Pause
    expect(player.isPlaying, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump(const Duration(milliseconds: 100));
    expect(player.isPlaying, isTrue);

    // ArrowRight / ArrowLeft seek +-10s
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 50));
    expect(player.position.inSeconds, 10);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump(const Duration(milliseconds: 50));
    expect(player.position.inSeconds, 0);

    // ArrowUp / ArrowDown / KeyM volume & mute
    final initialVol = player.volume;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump(const Duration(milliseconds: 50));
    expect(player.volume, lessThan(initialVol));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
    await tester.pump(const Duration(milliseconds: 50));
    expect(player.isMuted, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
    await tester.pump(const Duration(milliseconds: 50));
    expect(player.isMuted, isFalse);

    // KeyL / KeyQ toggle side panels
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pump(const Duration(milliseconds: 200));
    expect(app.isSidePanelOpen, isTrue);
    expect(app.sidePanelTab, ZaynifySidePanelTab.lyrics);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyQ);
    await tester.pump(const Duration(milliseconds: 200));
    expect(app.isSidePanelOpen, isTrue);
    expect(app.sidePanelTab, ZaynifySidePanelTab.queue);

    // Audio <-> Video switch on track with video
    expect(player.canSwitchToVideo, isTrue);
    await player.setPlaybackMode(ZaynifyPlaybackMode.video);
    await tester.pump(const Duration(milliseconds: 100));
    expect(player.mode, ZaynifyPlaybackMode.video);
    await player.setPlaybackMode(ZaynifyPlaybackMode.audio);
    await tester.pump(const Duration(milliseconds: 100));
    expect(player.mode, ZaynifyPlaybackMode.audio);

    // Fullscreen Now Playing opens and renders cleanly
    player.openFullscreen();
    await tester.pump(const Duration(milliseconds: 300));
    expect(player.isFullscreenOpen, isTrue);
    expect(tester.takeException(), isNull);
    player.closeFullscreen();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });
}
