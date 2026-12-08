import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaynify/data/state/zaynify_app_state.dart';
import 'package:zaynify/features/player/player_controller.dart';
import 'package:zaynify/features/shell/app_shell.dart';
import 'package:zaynify/core/theme/zaynify_theme.dart';

void main() {
  for (final s in const [Size(390, 844), Size(834, 1194), Size(1440, 900)]) {
    testWidgets('shell renders without overflow at $s', (tester) async {
      tester.view.physicalSize = s;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final app = ZaynifyAppState();
      final player = ZaynifyPlayerController(disableNativePlugins: true);
      await tester.pumpWidget(MaterialApp(
        theme: ZaynifyTheme.dark,
        home: ZaynifyAppShell(appState: app, player: player),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      app.openExplore();
      await tester.pump(const Duration(milliseconds: 300));
      app.openVideos();
      await tester.pump(const Duration(milliseconds: 300));
      app.openCollection();
      await tester.pump(const Duration(milliseconds: 300));
      app.openSettings();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  }
}
