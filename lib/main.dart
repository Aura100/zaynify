import 'package:material_ui/material_ui.dart';
import 'core/theme/zaynify_theme.dart';
import 'data/state/zaynify_app_state.dart';
import 'features/player/player_controller.dart';
import 'features/shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZaynifyApp());
}

class ZaynifyApp extends StatefulWidget {
  const ZaynifyApp({super.key});

  @override
  State<ZaynifyApp> createState() => _ZaynifyAppState();
}

class _ZaynifyAppState extends State<ZaynifyApp> {
  final ZaynifyAppState _app = ZaynifyAppState();
  late final ZaynifyPlayerController _player = ZaynifyPlayerController()
    ..onTrackStarted = _app.recordRecentTrack;

  @override
  void initState() {
    super.initState();
    _app.initialize();
  }

  @override
  void dispose() {
    _player.dispose();
    _app.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZAYNIFY',
      debugShowCheckedModeBanner: false,
      theme: ZaynifyTheme.dark,
      darkTheme: ZaynifyTheme.dark,
      themeMode: ThemeMode.dark,
      home: ZaynifyAppShell(appState: _app, player: _player),
    );
  }
}
