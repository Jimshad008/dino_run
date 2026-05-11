import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../dino_game.dart';
import 'dino_component.dart';

enum BirdHeight { low, mid, high }

class BirdComponent extends PositionComponent
    with HasGameRef<DinoGame>, CollisionCallbacks {
  final BirdHeight birdHeight;
  double _wingTimer = 0;
  bool _wingsUp = true;

  BirdComponent({required Vector2 position, required this.birdHeight})
      : super(
          position: position,
          size: Vector2(64, 36),
          anchor: Anchor.bottomLeft,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox(
      size: Vector2(size.x * 0.7, size.y * 0.5),
      position: Vector2(size.x * 0.15, size.y * 0.25),
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= gameRef.gameSpeed * dt * 1.25;
    _wingTimer += dt;
    if (_wingTimer >= 0.18) {
      _wingTimer = 0;
      _wingsUp = !_wingsUp;
    }
    if (position.x < -120) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final body = Paint()..color = const Color(0xFFB5651D);
    final wing = Paint()..color = const Color(0xFF8B4513);
    final eye = Paint()..color = const Color(0xFFFFFFFF);
    final pupil = Paint()..color = const Color(0xFF222222);

    // Body
    canvas.drawOval(Rect.fromLTWH(18, 12, 30, 16), body);

    // Beak
    canvas.drawPath(
      Path()
        ..moveTo(48, 18)
        ..lineTo(60, 20)
        ..lineTo(48, 23)
        ..close(),
      Paint()..color = const Color(0xFFFFD700),
    );

    // Wings
    if (_wingsUp) {
      // Wings up
      canvas.drawPath(
        Path()
          ..moveTo(24, 16)
          ..lineTo(4, 2)
          ..lineTo(44, 14)
          ..close(),
        wing,
      );
    } else {
      // Wings down
      canvas.drawPath(
        Path()
          ..moveTo(24, 22)
          ..lineTo(4, 34)
          ..lineTo(44, 24)
          ..close(),
        wing,
      );
    }

    // Eye
    canvas.drawCircle(const Offset(38, 16), 4, eye);
    canvas.drawCircle(const Offset(39, 16), 2, pupil);

    // Tail
    canvas.drawPath(
      Path()
        ..moveTo(18, 18)
        ..lineTo(4, 14)
        ..lineTo(4, 22)
        ..close(),
      wing,
    );
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other.parent is DinoComponent) {
      (other.parent as DinoComponent).die();
    }
  }
}
