import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/dino_game.dart';
import 'overlays/main_menu_overlay.dart';
import 'overlays/game_over_overlay.dart';
import 'overlays/pause_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const DinoRunApp());
}

class DinoRunApp extends StatelessWidget {
  const DinoRunApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dino Run',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50)),
        useMaterial3: true,
      ),
      home: const _GameScreen(),
    );
  }
}

class _GameScreen extends StatefulWidget {
  const _GameScreen();

  @override
  State<_GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<_GameScreen> {
  late final DinoGame _game;

  @override
  void initState() {
    super.initState();
    _game = DinoGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _game.onTap,
        child: GameWidget<DinoGame>(
          game: _game,
          overlayBuilderMap: {
            'MainMenu': (ctx, game) =>
                MainMenuOverlay(game: game),
            'GameOver': (ctx, game) =>
                GameOverOverlay(game: game),
            'Pause': (ctx, game) =>
                PauseOverlay(game: game),
          },
        ),
      ),
    );
  }
}