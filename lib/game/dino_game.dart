import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'components/dino_component.dart';
import 'components/ground_component.dart';
import 'components/hud_component.dart';
import 'managers/obstacle_manager.dart';
import 'utils/constants.dart';
import 'utils/high_score.dart';

enum GameState { menu, playing, paused, gameOver }

class DinoGame extends FlameGame
    with TapDetector, KeyboardEvents, HasCollisionDetection {
  // ── public state ──────────────────────────────────────────────
  GameState gameState = GameState.menu;
  double gameSpeed = GameConfig.initialSpeed;
  int score = 0;
  int _lastMilestone = 0;

  bool get isPlaying => gameState == GameState.playing;

  /// Y position of the ground surface (bottom of dino stands here)
  double get groundY =>
      size.y * GameConfig.groundFraction;

  // ── components ────────────────────────────────────────────────
  late final DinoComponent _dino;
  late final GroundComponent _ground;
  late final ObstacleManager _obstacleManager;
  late final HudComponent _hud;

  // ── lifecycle ─────────────────────────────────────────────────
  @override
  Color backgroundColor() => const Color(0xFFF7F3EC);

  @override
  Future<void> onLoad() async {
    await HighScoreManager.load();

    _ground = GroundComponent()
      ..position = Vector2(0, groundY);
    _dino = DinoComponent()
      ..position = Vector2(size.x * 0.12, groundY);
    _obstacleManager = ObstacleManager();
    _hud = HudComponent();

    await addAll([_ground, _dino, _obstacleManager, _hud]);

    overlays.add(GameConfig.mainMenuOverlay);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isPlaying) return;

    // Increase speed
    if (gameSpeed < GameConfig.maxSpeed) {
      gameSpeed += GameConfig.speedAcceleration * dt;
    }

    // Update score
    score += (gameSpeed * GameConfig.scoreRate * dt).toInt();
    HighScoreManager.updateInMemory(score);

    // Milestone flash (every 100 points)
    if (score - _lastMilestone >= GameConfig.milestoneInterval) {
      _lastMilestone = score;
      _flashScore();
    }
  }

  void _flashScore() {
    // Simple visual feedback – handled in HUD via color
  }

  // ── public API ────────────────────────────────────────────────
  void startGame() {
    overlays.remove(GameConfig.mainMenuOverlay);
    overlays.remove(GameConfig.gameOverOverlay);
    _resetState();
    gameState = GameState.playing;
  }

  void _resetState() {
    score = 0;
    _lastMilestone = 0;
    gameSpeed = GameConfig.initialSpeed;
    _dino.reset();
    _dino.position = Vector2(size.x * 0.12, groundY);
    _obstacleManager.reset();
  }

  void onDinoHit() {
    if (gameState != GameState.playing) return;
    gameState = GameState.gameOver;
    HighScoreManager.saveIfBetter(score);
    Future.delayed(const Duration(milliseconds: 400), () {
      overlays.add(GameConfig.gameOverOverlay);
    });
  }

  void pauseGame() {
    if (gameState != GameState.playing) return;
    gameState = GameState.paused;
    pauseEngine();
    overlays.add(GameConfig.pauseOverlay);
  }

  void resumeGame() {
    overlays.remove(GameConfig.pauseOverlay);
    gameState = GameState.playing;
    resumeEngine();
  }

  // ── input ─────────────────────────────────────────────────────
  @override
  void onTap() {
    switch (gameState) {
      case GameState.menu:
        startGame();
      case GameState.playing:
        _dino.jump();
      case GameState.paused:
        resumeGame();
      case GameState.gameOver:
        break; // handled by overlay button
    }
  }

  @override
  KeyEventResult onKeyEvent(
      KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (event is KeyDownEvent) {
      if (keysPressed.contains(LogicalKeyboardKey.space) ||
          keysPressed.contains(LogicalKeyboardKey.arrowUp)) {
        if (gameState == GameState.menu) {
          startGame();
        } else {
          _dino.jump();
        }
      }
      if (keysPressed.contains(LogicalKeyboardKey.arrowDown)) {
        _dino.startDuck();
      }
      if (keysPressed.contains(LogicalKeyboardKey.escape) ||
          keysPressed.contains(LogicalKeyboardKey.keyP)) {
        if (gameState == GameState.playing) pauseGame();
        else if (gameState == GameState.paused) resumeGame();
      }
    }
    if (event is KeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        _dino.stopDuck();
      }
    }
    return KeyEventResult.handled;
  }
}
