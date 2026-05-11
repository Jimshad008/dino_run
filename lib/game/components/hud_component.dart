import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../dino_game.dart';
import '../utils/high_score.dart';

class HudComponent extends PositionComponent with HasGameRef<DinoGame> {
  late TextComponent _scoreText;
  late TextComponent _hiScoreText;
  late TextComponent _speedText;

  HudComponent() : super(priority: 10);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _hiScoreText = TextComponent(
      text: 'HI ${HighScoreManager.highScore.toString().padLeft(5, '0')}',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFAAAAAA),
          fontSize: 18,
          fontFamily: 'monospace',
          fontWeight: FontWeight.bold,
        ),
      ),
      anchor: Anchor.topRight,
    );

    _scoreText = TextComponent(
      text: '00000',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFF555555),
          fontSize: 22,
          fontFamily: 'monospace',
          fontWeight: FontWeight.bold,
        ),
      ),
      anchor: Anchor.topRight,
    );

    _speedText = TextComponent(
      text: '',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFF888888),
          fontSize: 14,
          fontFamily: 'monospace',
        ),
      ),
      anchor: Anchor.topLeft,
    );

    add(_hiScoreText);
    add(_scoreText);
    add(_speedText);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final sw = gameRef.size.x;
    _scoreText.position = Vector2(sw - 16, 16);
    _hiScoreText.position = Vector2(sw - 16 - _scoreText.width - 16, 16);
    _speedText.position = Vector2(16, 16);

    final score = gameRef.score;
    _scoreText.text = score.toString().padLeft(5, '0');
    _hiScoreText.text = 'HI ${HighScoreManager.highScore.toString().padLeft(5, '0')}';
    _speedText.text = 'SPD ${gameRef.gameSpeed.toInt()}';
  }
}
