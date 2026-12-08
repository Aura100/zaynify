import 'package:material_ui/material_ui.dart';
import 'core/theme/tidal_theme.dart';
import 'data/state/tidal_app_state.dart';
import 'features/player/player_controller.dart';
import 'features/shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TidalApp());
}

class TidalApp extends StatefulWidget {
  const TidalApp({super.key});

  @override
  State<TidalApp> createState() => _TidalAppState();
}

class _TidalAppState extends State<TidalApp> {
  final TidalAppState _app = TidalAppState();
  late final TidalPlayerController _player = TidalPlayerController()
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
      title: 'TIDAL',
      debugShowCheckedModeBanner: false,
      theme: TidalTheme.dark,
      darkTheme: TidalTheme.dark,
      themeMode: ThemeMode.dark,
      home: TidalAppShell(appState: _app, player: _player),
    );
  }
}
