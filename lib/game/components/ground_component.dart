import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../dino_game.dart';
import '../utils/constants.dart';

class GroundComponent extends PositionComponent with HasGameRef<DinoGame> {
  static const double _tileW = 800.0;

  GroundComponent() : super(anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Two tiles for seamless scrolling
    add(_GroundTile(position: Vector2(0, 0)));
    add(_GroundTile(position: Vector2(_tileW, 0)));
  }

  @override
  void update(double dt) {
    super.update(dt);
    for (final child in children.whereType<_GroundTile>()) {
      child.position.x -= gameRef.gameSpeed * dt;
      if (child.position.x <= -_tileW) {
        child.position.x += _tileW * 2;
      }
    }
  }
}

class _GroundTile extends PositionComponent {
  _GroundTile({required Vector2 position})
      : super(
          position: position,
          size: Vector2(GroundComponent._tileW, GameConfig.groundHeight),
        );

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = const Color(0xFF8B7355);
    canvas.drawRect(size.toRect(), paint);

    // Top border line
    final linePaint = Paint()
      ..color = const Color(0xFF6B5335)
      ..strokeWidth = 2.0;
    canvas.drawLine(Offset(0, 0), Offset(size.x, 0), linePaint);

    // Pebble details
    final pebblePaint = Paint()..color = const Color(0xFF7A6248);
    for (double x = 40; x < size.x; x += 80) {
      canvas.drawOval(
        Rect.fromLTWH(x, 6, 12, 5),
        pebblePaint,
      );
    }
  }
}
