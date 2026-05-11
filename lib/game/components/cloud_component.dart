import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../dino_game.dart';

class CloudComponent extends PositionComponent with HasGameRef<DinoGame> {
  final double speedFactor;

  CloudComponent({required Vector2 position, this.speedFactor = 0.25})
      : super(
          position: position,
          size: Vector2(100, 40),
          anchor: Anchor.topLeft,
        );

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= gameRef.gameSpeed * speedFactor * dt;
    if (position.x < -120) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = const Color(0xCCFFFFFF);
    canvas.drawOval(Rect.fromLTWH(0, 14, 100, 26), paint);
    canvas.drawOval(Rect.fromLTWH(15, 6, 50, 28), paint);
    canvas.drawOval(Rect.fromLTWH(45, 10, 40, 22), paint);
  }
}
