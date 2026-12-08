import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tidal/data/state/tidal_app_state.dart';
import 'package:tidal/features/player/player_controller.dart';
import 'package:tidal/features/shell/app_shell.dart';
import 'package:tidal/core/theme/tidal_theme.dart';

void main() {
  for (final s in const [Size(390, 844), Size(834, 1194), Size(1440, 900)]) {
    testWidgets('shell renders without overflow at $s', (tester) async {
      tester.view.physicalSize = s;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final app = TidalAppState();
      final player = TidalPlayerController(disableNativePlugins: true);
      await tester.pumpWidget(MaterialApp(
        theme: TidalTheme.dark,
        home: TidalAppShell(appState: app, player: player),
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
